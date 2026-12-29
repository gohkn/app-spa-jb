import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/spa.dart';

/// Abstraction for loading Johor Bahru spa listings.
///
/// Swap [LocalSpaRepository] for a REST API or Google Places implementation
/// without changing UI or controller code.
abstract class SpaRepository {
  Future<List<Spa>> fetchSpas();
}

class LocalSpaRepository implements SpaRepository {
  const LocalSpaRepository({
    this.assetPath = 'assets/data/jb_spas.json',
    this._bundle,
  });

  final String assetPath;
  final AssetBundle? _bundle;

  @override
  Future<List<Spa>> fetchSpas() async {
    final sourceBundle = _bundle ?? rootBundle;
    final rawJson = await sourceBundle.loadString(assetPath);
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((entry) => Spa.fromJson(entry as Map<String, dynamic>))
        .toList(growable: false);
  }
}
