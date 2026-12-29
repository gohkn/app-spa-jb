import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/spa.dart';
import 'spa_repository.dart';

/// Fetches live Johor Bahru spa listings and official place photos using
/// Google Places API (New).
///
/// Falls back cleanly to [fallbackRepository] if the API key is missing,
/// offline, or returns an error.
class GooglePlacesSpaRepository implements SpaRepository {
  GooglePlacesSpaRepository({
    required this.apiKey,
    http.Client? client,
    this.fallbackRepository = const LocalSpaRepository(),
  }) : _client = client ?? http.Client();

  final String apiKey;
  final http.Client _client;
  final SpaRepository fallbackRepository;

  static const String _searchTextEndpoint =
      'https://places.googleapis.com/v1/places:searchText';

  static const String _fieldMask =
      'places.id,'
      'places.displayName,'
      'places.formattedAddress,'
      'places.location,'
      'places.rating,'
      'places.userRatingCount,'
      'places.priceLevel,'
      'places.regularOpeningHours,'
      'places.nationalPhoneNumber,'
      'places.googleMapsUri,'
      'places.primaryTypeDisplayName,'
      'places.editorialSummary,'
      'places.photos';

  static const List<({String area, String query})> _jbDistrictQueries = [
    (area: 'Mount Austin', query: 'spa massage in Mount Austin Johor Bahru'),
    (area: 'JB City Centre', query: 'spa massage near JB Sentral Johor Bahru'),
    (
      area: 'Southkey & Pelangi',
      query: 'spa massage in Taman Pelangi Southkey Johor Bahru',
    ),
    (area: 'Bukit Indah', query: 'spa massage in Bukit Indah Iskandar Puteri'),
    (area: 'Eco Botanic', query: 'spa wellness in Eco Botanic Iskandar Puteri'),
  ];

  @override
  Future<List<Spa>> fetchSpas() async {
    if (apiKey.trim().isEmpty) {
      return fallbackRepository.fetchSpas();
    }

    try {
      final byId = <String, Spa>{};

      final responses = await Future.wait(
        _jbDistrictQueries.map((entry) => _searchDistrict(entry)),
      );

      for (final districtSpas in responses) {
        for (final spa in districtSpas) {
          byId.putIfAbsent(spa.id, () => spa);
        }
      }

      if (byId.isEmpty) {
        return await fallbackRepository.fetchSpas();
      }
      return byId.values.toList(growable: false);
    } catch (_) {
      return fallbackRepository.fetchSpas();
    }
  }

  Future<List<Spa>> _searchDistrict(({String area, String query}) entry) async {
    final response = await _client.post(
      Uri.parse(_searchTextEndpoint),
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': apiKey,
        'X-Goog-FieldMask': _fieldMask,
      },
      body: jsonEncode({
        'textQuery': entry.query,
        'pageSize': 6,
        'languageCode': 'en',
        'locationBias': {
          'circle': {
            'center': {'latitude': 1.4940, 'longitude': 103.7350},
            'radius': 22000.0,
          },
        },
      }),
    );

    if (response.statusCode != 200) {
      return const [];
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final places = decoded['places'] as List<dynamic>? ?? const [];
    return places
        .whereType<Map<String, dynamic>>()
        .map((place) => _mapPlaceToSpa(place, defaultArea: entry.area))
        .where((spa) => spa != null)
        .cast<Spa>()
        .toList(growable: false);
  }

  @override
  Future<String?> resolvePhotoUrl(
    String photoResourceName, {
    int maxWidthPx = 900,
  }) async {
    if (apiKey.trim().isEmpty || photoResourceName.trim().isEmpty) {
      return null;
    }

    // Validate photo resource format ("places/{id}/photos/{ref}")
    if (!photoResourceName.startsWith('places/') ||
        !photoResourceName.contains('/photos/')) {
      return null;
    }

    final clampedWidth = maxWidthPx.clamp(100, 1600);
    final uri = Uri.https(
      'places.googleapis.com',
      '/v1/$photoResourceName/media',
      {'maxWidthPx': '$clampedWidth', 'skipHttpRedirect': 'true'},
    );

    try {
      final response = await _client.get(
        uri,
        headers: {'X-Goog-Api-Key': apiKey},
      );
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return Spa.sanitizeHttpsUrl(decoded['photoUri'] as String?);
    } catch (_) {
      return null;
    }
  }

  Spa? _mapPlaceToSpa(
    Map<String, dynamic> place, {
    required String defaultArea,
  }) {
    final id = place['id'] as String?;
    final displayName =
        (place['displayName'] as Map<String, dynamic>?)?['text'] as String?;
    final location = place['location'] as Map<String, dynamic>?;
    if (id == null || displayName == null || location == null) {
      return null;
    }

    final lat = (location['latitude'] as num?)?.toDouble();
    final lng = (location['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;

    final address =
        place['formattedAddress'] as String? ?? '$defaultArea, Johor Bahru';
    final area = _inferJbArea(address, fallback: defaultArea);

    final photos = (place['photos'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final photoNames = photos
        .map((p) => p['name'] as String?)
        .whereType<String>()
        .take(4)
        .toList(growable: false);

    String? attribution;
    if (photos.isNotEmpty) {
      final attributions =
          photos.first['authorAttributions'] as List<dynamic>? ?? const [];
      if (attributions.isNotEmpty &&
          attributions.first is Map<String, dynamic>) {
        attribution =
            (attributions.first as Map<String, dynamic>)['displayName']
                as String?;
      }
    }

    final opening = place['regularOpeningHours'] as Map<String, dynamic>?;
    final liveOpenNow = opening?['openNow'] as bool?;

    final priceInfo = _mapPriceLevel(place['priceLevel'] as String?);
    final category =
        (place['primaryTypeDisplayName'] as Map<String, dynamic>?)?['text']
            as String? ??
        'Spa & Wellness';
    final editorial =
        (place['editorialSummary'] as Map<String, dynamic>?)?['text']
            as String?;

    final rawPhone = place['nationalPhoneNumber'] as String? ?? '';
    final whatsappDigits = _toMalaysiaWhatsappDigits(rawPhone);

    return Spa(
      id: id,
      name: displayName,
      area: area,
      neighborhood: _extractNeighborhood(address, area),
      address: address,
      latitude: lat.clamp(-90.0, 90.0),
      longitude: lng.clamp(-180.0, 180.0),
      rating: ((place['rating'] as num?)?.toDouble() ?? 4.5).clamp(0.0, 5.0),
      reviewCount: ((place['userRatingCount'] as num?)?.toInt() ?? 0) < 0
          ? 0
          : (place['userRatingCount'] as num?)?.toInt() ?? 0,
      priceTier: priceInfo.tier,
      minPriceRm: priceInfo.minRm,
      maxPriceRm: priceInfo.maxRm,
      openTime: '',
      closeTime: '',
      category: category,
      highlights: [
        'Google Verified',
        if (liveOpenNow == true) 'Open Now',
        if (photoNames.isNotEmpty) 'Photos Available',
      ],
      description:
          editorial ??
          'Listed on Google Maps in $area, Johor Bahru. View live directions, contact details, and photos.',
      phone: rawPhone,
      whatsapp: whatsappDigits,
      accentHex: '#17493B',
      services: const [
        SpaServiceItem(
          name: 'Standard Spa Session (Inquire for Menu)',
          durationMinutes: 60,
          priceRm: 120,
          description: 'Live treatment pricing varies by outlet; tap WhatsApp or Call to confirm rates.',
        ),
      ],
      photoResourceName: photoNames.isNotEmpty ? photoNames.first : null,
      photoResourceNames: photoNames,
      photoAttribution: attribution,
      googleMapsUri: Spa.sanitizeHttpsUrl(place['googleMapsUri'] as String?),
      liveOpenNow: liveOpenNow,
      isFromGooglePlaces: true,
    );
  }

  static String _inferJbArea(String address, {required String fallback}) {
    final lower = address.toLowerCase();
    if (lower.contains('austin')) return 'Mount Austin';
    if (lower.contains('southkey') || lower.contains('pelangi')) {
      return 'Southkey & Pelangi';
    }
    if (lower.contains('bukit indah') || lower.contains('nusa bestari')) {
      return 'Bukit Indah';
    }
    if (lower.contains('eko botani') || lower.contains('eco botanic')) {
      return 'Eco Botanic';
    }
    if (lower.contains('sutera') || lower.contains('skudai')) {
      return 'Skudai & Sutera';
    }
    if (lower.contains('molek')) return 'Taman Molek';
    if (lower.contains('wong ah fook') ||
        lower.contains('trus') ||
        lower.contains('danga') ||
        lower.contains('bandar johor bahru')) {
      return 'JB City Centre';
    }
    return fallback;
  }

  static String _extractNeighborhood(String address, String area) {
    final firstPart = address.split(',').first.trim();
    if (firstPart.isEmpty) return area;
    return firstPart;
  }

  static ({String tier, int minRm, int maxRm}) _mapPriceLevel(String? level) {
    switch (level) {
      case 'PRICE_LEVEL_INEXPENSIVE':
        return (tier: '\$', minRm: 60, maxRm: 160);
      case 'PRICE_LEVEL_EXPENSIVE':
      case 'PRICE_LEVEL_VERY_EXPENSIVE':
        return (tier: '\$\$\$', minRm: 160, maxRm: 420);
      case 'PRICE_LEVEL_MODERATE':
      default:
        return (tier: '\$\$', minRm: 95, maxRm: 260);
    }
  }

  static String _toMalaysiaWhatsappDigits(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('0')) return '6$digits';
    return digits;
  }
}
