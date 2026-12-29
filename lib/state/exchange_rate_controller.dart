import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/exchange_rate.dart';
import '../repositories/exchange_rate_repository.dart';

class ExchangeRateController extends ChangeNotifier {
  ExchangeRateController({required this._repository, this._preferences}) {
    _loadCachedRate();
  }

  static const String _rateStorageKey = 'jb_spalah_fx_sgd_to_myr_v1';
  static const String _dateStorageKey = 'jb_spalah_fx_date_v1';
  static const String _sourceStorageKey = 'jb_spalah_fx_source_v1';
  static const String _fetchedMsStorageKey = 'jb_spalah_fx_fetched_ms_v1';

  final ExchangeRateRepository _repository;
  final SharedPreferences? _preferences;

  ExchangeRateSnapshot _snapshot = const ExchangeRateSnapshot(
    sgdToMyr: ExchangeRateSnapshot.defaultSgdToMyr,
  );
  bool _isLoading = false;
  bool _hasLoadedOnce = false;
  bool _hasCachedRate = false;

  ExchangeRateSnapshot get snapshot => _snapshot;
  bool get isLoading => _isLoading;
  bool get hasLoadedOnce => _hasLoadedOnce;

  void _loadCachedRate() {
    final prefs = _preferences;
    if (prefs == null) return;
    final storedRate = prefs.getDouble(_rateStorageKey);
    if (!LiveExchangeRateRepository.isReasonableRate(storedRate)) return;

    final fetchedMs = prefs.getInt(_fetchedMsStorageKey);
    final source = prefs.getString(_sourceStorageKey);
    _hasCachedRate = true;
    _snapshot = ExchangeRateSnapshot(
      sgdToMyr: storedRate!,
      rateDate: prefs.getString(_dateStorageKey),
      fetchedAt: fetchedMs != null
          ? DateTime.fromMillisecondsSinceEpoch(fetchedMs, isUtc: true)
          : null,
      sourceLabel: (source != null && source.isNotEmpty)
          ? '$source (Cached)'
          : 'Cached Reference Rate',
      isLive: false,
    );
  }

  Future<void> ensureLoaded() async {
    if (_hasLoadedOnce || _isLoading) return;
    await refresh();
  }

  Future<void> refresh() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      final latest = await _repository.fetchLatestRate();
      _hasLoadedOnce = true;

      if (latest.isLive || !_hasCachedRate) {
        _snapshot = latest;
      }

      if (latest.isLive) {
        _hasCachedRate = true;
        final prefs = _preferences;
        if (prefs != null) {
          await prefs.setDouble(_rateStorageKey, latest.sgdToMyr);
          if (latest.rateDate != null) {
            await prefs.setString(_dateStorageKey, latest.rateDate!);
          }
          await prefs.setString(_sourceStorageKey, latest.sourceLabel);
          if (latest.fetchedAt != null) {
            await prefs.setInt(
              _fetchedMsStorageKey,
              latest.fetchedAt!.millisecondsSinceEpoch,
            );
          }
        }
      }
    } catch (_) {
      _hasLoadedOnce = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
