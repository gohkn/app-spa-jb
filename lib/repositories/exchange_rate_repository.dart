import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/exchange_rate.dart';

abstract class ExchangeRateRepository {
  Future<ExchangeRateSnapshot> fetchLatestRate();
}

/// Fetches live indicative SGD <-> MYR exchange rates via HTTPS without API keys.
///
/// Primary source: Frankfurter (ECB/central-bank reference rates).
/// Backup source: Open ExchangeRate-API.
class LiveExchangeRateRepository implements ExchangeRateRepository {
  LiveExchangeRateRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static final Uri frankfurterEndpoint = Uri.https(
    'api.frankfurter.dev',
    '/v1/latest',
    {'base': 'SGD', 'symbols': 'MYR'},
  );

  static final Uri openErEndpoint = Uri.https(
    'open.er-api.com',
    '/v6/latest/SGD',
  );

  static bool isReasonableRate(double? rate) {
    return rate != null && rate.isFinite && rate > 0.5 && rate < 25.0;
  }

  @override
  Future<ExchangeRateSnapshot> fetchLatestRate() async {
    final primary = await _tryFrankfurter();
    if (primary != null) return primary;

    final secondary = await _tryOpenErApi();
    if (secondary != null) return secondary;

    return const ExchangeRateSnapshot(
      sgdToMyr: ExchangeRateSnapshot.defaultSgdToMyr,
      sourceLabel: 'Offline Indicative Rate',
      isLive: false,
    );
  }

  Future<ExchangeRateSnapshot?> _tryFrankfurter() async {
    try {
      final response = await _client
          .get(frankfurterEndpoint)
          .timeout(const Duration(seconds: 7));
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final rates = decoded['rates'];
      if (rates is! Map<String, dynamic>) return null;
      final rawMyr = (rates['MYR'] as num?)?.toDouble();
      if (!isReasonableRate(rawMyr)) return null;

      final rawDate = decoded['date'] as String?;
      return ExchangeRateSnapshot(
        sgdToMyr: rawMyr!,
        rateDate: (rawDate != null && rawDate.isNotEmpty) ? rawDate : null,
        fetchedAt: DateTime.now().toUtc(),
        sourceLabel: 'Frankfurter Central Bank Feed',
        isLive: true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<ExchangeRateSnapshot?> _tryOpenErApi() async {
    try {
      final response = await _client
          .get(openErEndpoint)
          .timeout(const Duration(seconds: 7));
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final rates = decoded['rates'];
      if (rates is! Map<String, dynamic>) return null;
      final rawMyr = (rates['MYR'] as num?)?.toDouble();
      if (!isReasonableRate(rawMyr)) return null;

      final unixSec = (decoded['time_last_update_unix'] as num?)?.toInt();
      final dateStr = unixSec != null
          ? DateTime.fromMillisecondsSinceEpoch(
              unixSec * 1000,
              isUtc: true,
            ).toIso8601String().split('T').first
          : null;

      return ExchangeRateSnapshot(
        sgdToMyr: rawMyr!,
        rateDate: dateStr,
        fetchedAt: DateTime.now().toUtc(),
        sourceLabel: 'Open ExchangeRate Feed',
        isLive: true,
      );
    } catch (_) {
      return null;
    }
  }
}
