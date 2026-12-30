import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class SpaServiceItem {
  const SpaServiceItem({
    required this.name,
    required this.durationMinutes,
    required this.priceRm,
    required this.description,
  });

  final String name;
  final int durationMinutes;
  final int priceRm;
  final String description;

  factory SpaServiceItem.fromJson(Map<String, dynamic> json) {
    final duration = (json['durationMinutes'] as num).toInt();
    final price = (json['priceRm'] as num).toInt();
    return SpaServiceItem(
      name: json['name'] as String,
      durationMinutes: duration < 0 ? 0 : duration,
      priceRm: price < 0 ? 0 : price,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'durationMinutes': durationMinutes,
      'priceRm': priceRm,
      'description': description,
    };
  }
}

class Spa {
  const Spa({
    required this.id,
    required this.name,
    required this.area,
    required this.neighborhood,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewCount,
    required this.priceTier,
    required this.minPriceRm,
    required this.maxPriceRm,
    required this.openTime,
    required this.closeTime,
    required this.category,
    required this.highlights,
    required this.description,
    required this.phone,
    required this.whatsapp,
    required this.accentHex,
    required this.services,
    this.imageUrl,
    this.assetImage,
    this.assetImages = const [],
    this.photoResourceName,
    this.photoResourceNames = const [],
    this.photoAttribution,
    this.googleMapsUri,
    this.websiteUrl,
    this.liveOpenNow,
    this.isFromGooglePlaces = false,
    this.shuttleInfo,
    this.parkingInfo,
    this.nearbyPairings = const [],
    this.payPerVisit = true,
  });

  final String id;
  final String name;
  final String area;
  final String neighborhood;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final String priceTier;
  final int minPriceRm;
  final int maxPriceRm;
  final String openTime;
  final String closeTime;
  final String category;
  final List<String> highlights;
  final String description;
  final String phone;
  final String whatsapp;
  final String accentHex;
  final List<SpaServiceItem> services;
  final String? imageUrl;
  final String? assetImage;
  final List<String> assetImages;
  final String? photoResourceName;
  final List<String> photoResourceNames;
  final String? photoAttribution;
  final String? googleMapsUri;
  final String? websiteUrl;
  final bool? liveOpenNow;
  final bool isFromGooglePlaces;
  final String? shuttleInfo;
  final String? parkingInfo;
  final List<String> nearbyPairings;
  final bool payPerVisit;

  bool get hasPhone => phone.replaceAll(RegExp(r'[^0-9+]'), '').isNotEmpty;
  bool get hasWhatsApp => whatsapp.replaceAll(RegExp(r'[^0-9]'), '').isNotEmpty;
  bool get hasWebsite => sanitizeHttpsUrl(websiteUrl) != null;

  static final RegExp _hexColorPattern = RegExp(r'^#?[0-9A-Fa-f]{6}$');
  static final RegExp _safeAssetPattern = RegExp(
    r'^assets/images/[A-Za-z0-9._/-]+\.(png|jpg|jpeg|webp)$',
    caseSensitive: false,
  );

  static String? sanitizeHttpsUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = Uri.tryParse(raw.trim());
    if (parsed == null || parsed.scheme != 'https' || parsed.host.isEmpty) {
      return null;
    }
    return parsed.toString();
  }

  static String? sanitizeAssetImagePath(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.contains('..') || trimmed.contains('\\')) {
      return null;
    }
    if (!_safeAssetPattern.hasMatch(trimmed)) return null;
    return trimmed;
  }

  List<String> get allBundledAssetImages {
    final result = <String>[];
    final primary = sanitizeAssetImagePath(assetImage);
    if (primary != null) result.add(primary);
    for (final item in assetImages) {
      final cleaned = sanitizeAssetImagePath(item);
      if (cleaned != null && !result.contains(cleaned)) {
        result.add(cleaned);
      }
    }
    return List.unmodifiable(result);
  }

  /// True for west JB / Iskandar Puteri districts closer to Tuas Second Link.
  bool get prefersTuasCrossing {
    final lower = area.toLowerCase();
    return lower.contains('bukit indah') ||
        lower.contains('eco botanic') ||
        lower.contains('skudai') ||
        longitude < 103.69;
  }

  String get recommendedCrossingLabel =>
      prefersTuasCrossing ? 'Via Tuas 2nd Link' : 'Via Woodlands Causeway';

  String get shortCrossingLabel =>
      prefersTuasCrossing ? 'Via Tuas' : 'Via Causeway';

  Color get accentColor {
    if (!_hexColorPattern.hasMatch(accentHex)) {
      return const Color(0xFF0B7A68);
    }
    final cleaned = accentHex.replaceFirst('#', '');
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return const Color(0xFF0B7A68);
    return Color(0xFF000000 | value);
  }

  String get priceRangeLabel {
    if (minPriceRm <= 0 && maxPriceRm <= 0) {
      return priceTier;
    }
    return 'RM $minPriceRm – RM $maxPriceRm';
  }

  String get hoursLabel {
    if (openTime.isEmpty || closeTime.isEmpty) {
      return liveOpenNow == true ? 'Open now' : 'See hours on Maps';
    }
    return '$openTime – ${_displayCloseTime(closeTime)}';
  }

  static String _displayCloseTime(String close) {
    if (close == '00:00') return '12:00 AM';
    return close;
  }

  /// True when the spa stays open late (closes at/after 23:00 or past midnight up to 06:00).
  bool get isOpenLate {
    final openMinutes = _parseMinutes(openTime);
    final closeMinutes = _parseMinutes(closeTime);
    if (openMinutes == null || closeMinutes == null) {
      return false;
    }
    if (closeMinutes <= openMinutes || closeMinutes <= 6 * 60) {
      return true;
    }
    return closeMinutes >= 23 * 60;
  }

  bool _hasHighlightMatching(List<String> keywords) {
    final blob = [
      ...highlights,
      neighborhood,
      description,
    ].join(' ').toLowerCase();
    for (final k in keywords) {
      if (blob.contains(k)) return true;
    }
    return false;
  }

  bool get isWalkableFromCiq =>
      _hasHighlightMatching(['walkable from ciq', 'city square', 'ciq']);

  bool get hasMallOrEasyParking => _hasHighlightMatching([
    'mall',
    'aeon',
    'southkey',
    'sutera',
    'easy parking',
    'hotel',
  ]);

  bool get isIndoorOrMall =>
      isWalkableFromCiq ||
      hasMallOrEasyParking ||
      _hasHighlightMatching(['indoor', 'ksl', 'paradigm', 'city square']);

  bool get hasCouplesSuite =>
      _hasHighlightMatching(['couples', 'couple', 'private room']);

  String get accessSummary {
    if (isWalkableFromCiq) return 'Walkable from CIQ';
    if (hasMallOrEasyParking) return 'Mall / Easy parking';
    return 'Grab / Street parking';
  }

  /// Checks whether the spa is open at [now] (defaults to local time).
  /// Prefers [liveOpenNow] when provided by Google Places, otherwise falls back
  /// to local schedule comparison including overnight hours (e.g., 11:00–02:00).
  bool isOpenAt([DateTime? now]) {
    if (now == null && liveOpenNow != null) {
      return liveOpenNow!;
    }
    final current = now ?? DateTime.now();
    final openMinutes = _parseMinutes(openTime);
    final closeMinutes = _parseMinutes(closeTime);
    if (openMinutes == null || closeMinutes == null) {
      return liveOpenNow ?? true;
    }

    final nowMinutes = current.hour * 60 + current.minute;
    if (closeMinutes <= openMinutes) {
      return nowMinutes >= openMinutes || nowMinutes < closeMinutes;
    }
    return nowMinutes >= openMinutes && nowMinutes < closeMinutes;
  }

  /// True when a treatment of [durationMinutes] started at [now] finishes
  /// before closing time (with a 15-minute buffer for check-in/payment).
  bool fitsBeforeClose(int durationMinutes, [DateTime? now]) {
    if (durationMinutes <= 0) return true;
    final openMinutes = _parseMinutes(openTime);
    final closeMinutes = _parseMinutes(closeTime);
    if (openMinutes == null || closeMinutes == null) return true;
    final current = now ?? DateTime.now();
    final nowMinutes = current.hour * 60 + current.minute;
    final endMinutes = nowMinutes + durationMinutes + 15;

    if (closeMinutes <= openMinutes) {
      // Overnight venue: e.g. 11:00 -> 05:00 (24*60 + 300)
      final adjustedClose = closeMinutes + 24 * 60;
      final adjustedNow = nowMinutes < openMinutes
          ? nowMinutes + 24 * 60
          : nowMinutes;
      final adjustedEnd = adjustedNow + durationMinutes + 15;
      return adjustedNow >= openMinutes && adjustedEnd <= adjustedClose;
    }
    return nowMinutes >= openMinutes && endMinutes <= closeMinutes;
  }

  /// Straight-line distance in km from JB Sentral CIQ (or Tuas 2nd Link for west JB).
  double distanceKmFromCheckpoint() {
    final refLat = prefersTuasCrossing ? 1.3490 : 1.4628;
    final refLng = prefersTuasCrossing ? 103.6350 : 103.7647;
    const earthRadiusKm = 6371.0;
    final dLat = (latitude - refLat) * math.pi / 180.0;
    final dLng = (longitude - refLng) * math.pi / 180.0;
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(refLat * math.pi / 180.0) *
            math.cos(latitude * math.pi / 180.0) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  String get checkpointDistanceLabel {
    final km = distanceKmFromCheckpoint();
    final point = prefersTuasCrossing ? 'Tuas' : 'CIQ';
    return '~${km.toStringAsFixed(1)} km from $point';
  }

  static int? _parseMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }

  bool matchesSearch(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (name.toLowerCase().contains(q)) return true;
    if (area.toLowerCase().contains(q)) return true;
    if (neighborhood.toLowerCase().contains(q)) return true;
    if (category.toLowerCase().contains(q)) return true;
    if (description.toLowerCase().contains(q)) return true;
    if (highlights.any((h) => h.toLowerCase().contains(q))) return true;
    if (services.any((s) => s.name.toLowerCase().contains(q))) return true;
    return false;
  }

  factory Spa.fromJson(Map<String, dynamic> json) {
    final rawServices = (json['services'] as List<dynamic>? ?? [])
        .map((e) => SpaServiceItem.fromJson(e as Map<String, dynamic>))
        .toList();

    final rawLat = (json['latitude'] as num).toDouble();
    final rawLng = (json['longitude'] as num).toDouble();
    final rawRating = (json['rating'] as num).toDouble();
    final rawReviews = (json['reviewCount'] as num).toInt();
    final rawMinPrice = (json['minPriceRm'] as num).toInt();
    final rawMaxPrice = (json['maxPriceRm'] as num).toInt();
    final minPrice = rawMinPrice < 0 ? 0 : rawMinPrice;
    final maxPrice = rawMaxPrice < minPrice ? minPrice : rawMaxPrice;
    final rawHex = json['accentHex'] as String? ?? '#0B7A68';

    return Spa(
      id: json['id'] as String,
      name: json['name'] as String,
      area: json['area'] as String,
      neighborhood: json['neighborhood'] as String,
      address: json['address'] as String,
      latitude: rawLat.clamp(-90.0, 90.0),
      longitude: rawLng.clamp(-180.0, 180.0),
      rating: rawRating.clamp(0.0, 5.0),
      reviewCount: rawReviews < 0 ? 0 : rawReviews,
      priceTier: json['priceTier'] as String,
      minPriceRm: minPrice,
      maxPriceRm: maxPrice,
      openTime: json['openTime'] as String,
      closeTime: json['closeTime'] as String,
      category: json['category'] as String,
      highlights: (json['highlights'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      description: json['description'] as String,
      phone: json['phone'] as String,
      whatsapp: json['whatsapp'] as String,
      accentHex: _hexColorPattern.hasMatch(rawHex) ? rawHex : '#0B7A68',
      services: rawServices,
      imageUrl: sanitizeHttpsUrl(json['imageUrl'] as String?),
      assetImage: sanitizeAssetImagePath(json['assetImage'] as String?),
      assetImages: (json['assetImages'] as List<dynamic>? ?? [])
          .whereType<String>()
          .map(sanitizeAssetImagePath)
          .whereType<String>()
          .toList(growable: false),
      photoAttribution: json['photoAttribution'] as String?,
      googleMapsUri: sanitizeHttpsUrl(json['googleMapsUri'] as String?),
      websiteUrl: sanitizeHttpsUrl(json['websiteUrl'] as String?),
      shuttleInfo: (json['shuttleInfo'] as String?)?.trim().isEmpty == true
          ? null
          : (json['shuttleInfo'] as String?)?.trim(),
      parkingInfo: (json['parkingInfo'] as String?)?.trim().isEmpty == true
          ? null
          : (json['parkingInfo'] as String?)?.trim(),
      nearbyPairings: (json['nearbyPairings'] as List<dynamic>? ?? [])
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
      payPerVisit: json['payPerVisit'] as bool? ?? true,
    );
  }
}
