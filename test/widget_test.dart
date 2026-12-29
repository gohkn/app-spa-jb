import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jb_spa_finder/app.dart';
import 'package:jb_spa_finder/models/crossing_status.dart';
import 'package:jb_spa_finder/models/spa.dart';
import 'package:jb_spa_finder/repositories/crossing_repository.dart';
import 'package:jb_spa_finder/repositories/google_places_spa_repository.dart';
import 'package:jb_spa_finder/repositories/spa_repository.dart';
import 'package:jb_spa_finder/screens/spa_detail_screen.dart';
import 'package:jb_spa_finder/state/crossing_status_controller.dart';
import 'package:jb_spa_finder/state/spa_directory_controller.dart';

class _InMemorySpaRepository implements SpaRepository {
  const _InMemorySpaRepository(this._spas);

  final List<Spa> _spas;

  @override
  Future<List<Spa>> fetchSpas() async => _spas;

  @override
  Future<String?> resolvePhotoUrl(
    String photoResourceName, {
    int maxWidthPx = 900,
  }) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Spa> loadedAssetSpas;

  setUpAll(() async {
    loadedAssetSpas = await const LocalSpaRepository().fetchSpas();
  });

  group('Spa model & LocalSpaRepository', () {
    test('loads starter Johor Bahru spas from bundled JSON asset', () {
      expect(loadedAssetSpas.length, 12);
      expect(loadedAssetSpas.any((s) => s.area == 'Mount Austin'), isTrue);
      expect(loadedAssetSpas.any((s) => s.area == 'Bukit Indah'), isTrue);
      expect(loadedAssetSpas.every((s) => s.services.isNotEmpty), isTrue);
    });

    test('handles overnight opening hours accurately', () {
      const lateNightSpa = Spa(
        id: 'test-late',
        name: 'Late Lounge',
        area: 'Southkey & Pelangi',
        neighborhood: 'Taman Pelangi',
        address: 'Jalan Serampang',
        latitude: 1.4832,
        longitude: 103.7641,
        rating: 4.6,
        reviewCount: 100,
        priceTier: '\$',
        minPriceRm: 68,
        maxPriceRm: 185,
        openTime: '11:00',
        closeTime: '02:00',
        category: 'Reflexology & Lounge',
        highlights: ['Open Until 2 AM'],
        description: 'Late night spa',
        phone: '+60 7-555 0105',
        whatsapp: '60125550105',
        accentHex: '#1B4D3E',
        services: [],
      );

      expect(lateNightSpa.isOpenAt(DateTime(2026, 12, 28, 14, 0)), isTrue);
      expect(lateNightSpa.isOpenAt(DateTime(2026, 12, 28, 0, 45)), isTrue);
      expect(lateNightSpa.isOpenAt(DateTime(2026, 12, 28, 9, 30)), isFalse);
    });

    test('clamps invalid coordinates, ratings, prices, and hex colors', () {
      final sanitized = Spa.fromJson({
        'id': 'bad-1',
        'name': 'Test Spa',
        'area': 'Mount Austin',
        'neighborhood': 'Austin',
        'address': 'JB',
        'latitude': 999.0,
        'longitude': -500.0,
        'rating': 8.2,
        'reviewCount': -15,
        'priceTier': '\$',
        'minPriceRm': -50,
        'maxPriceRm': -10,
        'openTime': '10:00',
        'closeTime': '22:00',
        'category': 'Thai & Herbal',
        'highlights': ['Free Parking'],
        'description': 'Test description',
        'phone': '+60 7-555 0100',
        'whatsapp': '60125550100',
        'accentHex': 'not-a-color',
        'services': [
          {
            'name': 'Sample Massage',
            'durationMinutes': -30,
            'priceRm': -12,
            'description': 'Desc',
          },
        ],
      });

      expect(sanitized.latitude, 90.0);
      expect(sanitized.longitude, -180.0);
      expect(sanitized.rating, 5.0);
      expect(sanitized.reviewCount, 0);
      expect(sanitized.minPriceRm, 0);
      expect(sanitized.maxPriceRm, 0);
      expect(sanitized.accentHex, '#17493B');
      expect(sanitized.services.first.durationMinutes, 0);
      expect(sanitized.services.first.priceRm, 0);
    });
  });

  group('SpaDirectoryController & UI flows', () {
    Future<SpaDirectoryController> createController({
      List<String> initialFavorites = const [],
      DateTime? fixedTime,
    }) async {
      SharedPreferences.setMockInitialValues({
        if (initialFavorites.isNotEmpty)
          'jb_spa_favorite_ids': initialFavorites,
      });
      final prefs = await SharedPreferences.getInstance();
      final controller = SpaDirectoryController(
        repository: _InMemorySpaRepository(loadedAssetSpas),
        preferences: prefs,
        clock: () => fixedTime ?? DateTime(2026, 12, 28, 15, 0),
      );
      await controller.loadSpas();
      return controller;
    }

    void usePhoneViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('filters by Johor Bahru area and search query', (tester) async {
      usePhoneViewport(tester);
      final controller = await createController();

      await tester.pumpWidget(JbSpaApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('JB SPALAH'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('12 spas found'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('12 spas found'), findsOneWidget);

      // Scroll back up to tap Mount Austin area chip
      await tester.scrollUntilVisible(
        find.text('Mount Austin').first,
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Mount Austin').first);
      await tester.pumpAndSettle();

      expect(find.text('2 spas found'), findsOneWidget);
      expect(find.text('Austin Botanical Thai Sanctuary'), findsOneWidget);
      expect(find.text('Laman Lavender Muslimah Spa'), findsOneWidget);

      // Search within filtered area
      await tester.scrollUntilVisible(
        find.byType(TextField),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(find.byType(TextField), 'Muslimah');
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('1 spa found'), findsOneWidget);
      expect(find.text('Laman Lavender Muslimah Spa'), findsOneWidget);

      // Reset filters
      await tester.scrollUntilVisible(
        find.text('Reset filters'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('12 spas found'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('12 spas found'), findsOneWidget);
    });

    testWidgets('toggles and persists saved favorites across Saved tab', (
      tester,
    ) async {
      usePhoneViewport(tester);
      final controller = await createController();

      await tester.pumpWidget(JbSpaApp(controller: controller));
      await tester.pumpAndSettle();

      // Switch to Saved tab while empty
      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('No saved spas yet'), findsOneWidget);

      // Jump back to Explore via CTA button
      await tester.tap(find.text('Browse JB Spas'));
      await tester.pumpAndSettle();

      // Scroll to first full SpaCard heart icon and save it
      final favButton = find.byIcon(Icons.favorite_border_rounded).first;
      await tester.scrollUntilVisible(
        favButton,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(favButton);
      await tester.pumpAndSettle();

      expect(controller.favoriteCount, 1);

      // Switch to Saved tab and verify saved spa appears
      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      expect(find.text('1 saved'), findsOneWidget);
      expect(
        find.text('1 spa shortlisted across 1 area in Johor Bahru'),
        findsOneWidget,
      );

      // Verify persistence in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('jb_spa_favorite_ids'), isNotEmpty);
    });

    testWidgets('opens spa detail screen and calculates MYR visit estimate', (
      tester,
    ) async {
      usePhoneViewport(tester);
      final controller = await createController();

      await tester.pumpWidget(JbSpaApp(controller: controller));
      await tester.pumpAndSettle();

      // Filter to Mount Austin for deterministic top card
      await tester.tap(find.text('Mount Austin').first);
      await tester.pumpAndSettle();

      final detailsButton = find.text('Details').first;
      await tester.scrollUntilVisible(
        detailsButton,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(detailsButton);
      await tester.pumpAndSettle();

      expect(find.text('About this sanctuary'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Traditional Royal Thai Massage'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(find.text('Treatment Menu'), findsOneWidget);
      final serviceItem = find.text('Traditional Royal Thai Massage');
      expect(serviceItem, findsOneWidget);

      // Select treatment to verify MYR estimator bar
      await tester.tap(serviceItem);
      await tester.pumpAndSettle();

      expect(find.text('1 selected • 90 min'), findsOneWidget);
      expect(find.text('Est. RM 128'), findsOneWidget);
    });
  });

  group('GooglePlacesSpaRepository', () {
    test(
      'parses Places API (New) listings, photos, and attributions',
      () async {
        final client = MockClient((request) async {
          expect(
            request.url.toString(),
            'https://places.googleapis.com/v1/places:searchText',
          );
          expect(request.headers['X-Goog-Api-Key'], 'test-places-key');
          expect(request.headers['X-Goog-FieldMask'], isNotEmpty);

          return http.Response(
            jsonEncode({
              'places': [
                {
                  'id': 'place_jb_1',
                  'displayName': {'text': 'Austin Botanical Spa'},
                  'formattedAddress': '12 Jalan Austin Heights 8/4, Taman Mount Austin, 81100 Johor Bahru',
                  'location': {'latitude': 1.5632, 'longitude': 103.7768},
                  'rating': 4.9,
                  'userRatingCount': 312,
                  'priceLevel': 'PRICE_LEVEL_MODERATE',
                  'regularOpeningHours': {'openNow': true},
                  'nationalPhoneNumber': '07-350 1234',
                  'googleMapsUri': 'https://maps.google.com/?cid=12345',
                  'primaryTypeDisplayName': {'text': 'Day Spa'},
                  'editorialSummary': {
                    'text': 'Calm botanical retreat in Mount Austin.',
                  },
                  'photos': [
                    {
                      'name': 'places/place_jb_1/photos/ref_abc',
                      'authorAttributions': [
                        {'displayName': 'Aisyah Rahman'},
                      ],
                    },
                  ],
                },
              ],
            }),
            200,
          );
        });

        final repo = GooglePlacesSpaRepository(
          apiKey: 'test-places-key',
          client: client,
        );
        final spas = await repo.fetchSpas();

        expect(spas, hasLength(1));
        final spa = spas.first;
        expect(spa.name, 'Austin Botanical Spa');
        expect(spa.area, 'Mount Austin');
        expect(spa.isFromGooglePlaces, isTrue);
        expect(spa.liveOpenNow, isTrue);
        expect(spa.isOpenAt(), isTrue);
        expect(spa.photoResourceName, 'places/place_jb_1/photos/ref_abc');
        expect(spa.photoAttribution, 'Aisyah Rahman');
        expect(spa.googleMapsUri, 'https://maps.google.com/?cid=12345');
      },
    );

    test('resolvePhotoUrl uses header auth and validates HTTPS URLs', () async {
      final client = MockClient((request) async {
        expect(request.headers['X-Goog-Api-Key'], 'test-places-key');
        expect(request.url.queryParameters['skipHttpRedirect'], 'true');
        expect(request.url.queryParameters.containsKey('key'), isFalse);

        if (request.url.path.contains('insecure_ref')) {
          return http.Response(
            jsonEncode({'photoUri': 'http://example.com/photo.jpg'}),
            200,
          );
        }

        return http.Response(
          jsonEncode({
            'photoUri':
                'https://lh3.googleusercontent.com/p/sample-spa-photo=s900',
          }),
          200,
        );
      });

      final repo = GooglePlacesSpaRepository(
        apiKey: 'test-places-key',
        client: client,
      );

      final resolved = await repo.resolvePhotoUrl(
        'places/place_jb_1/photos/ref_abc',
      );
      expect(
        resolved,
        'https://lh3.googleusercontent.com/p/sample-spa-photo=s900',
      );

      final rejectedInsecure = await repo.resolvePhotoUrl(
        'places/place_jb_1/photos/insecure_ref',
      );
      expect(rejectedInsecure, isNull);

      final rejectedInvalidResource = await repo.resolvePhotoUrl('../invalid');
      expect(rejectedInvalidResource, isNull);
    });

    test(
      'falls back cleanly when API key is empty or request fails with 403',
      () async {
        final seedClient = MockClient(
          (_) async => http.Response(
            jsonEncode({
              'places': [
                {
                  'id': 'seed_1',
                  'displayName': {'text': 'Seed Sanctuary'},
                  'formattedAddress': 'Johor Bahru',
                  'location': {'latitude': 1.49, 'longitude': 103.74},
                },
              ],
            }),
            200,
          ),
        );
        final fallbackList = await GooglePlacesSpaRepository(
          apiKey: 'seed-key',
          client: seedClient,
        ).fetchSpas();
        final fallbackRepo = _StaticSpaRepository(fallbackList);

        final emptyKeyResult = await GooglePlacesSpaRepository(
          apiKey: '',
          fallbackRepository: fallbackRepo,
        ).fetchSpas();
        expect(emptyKeyResult.single.id, 'seed_1');

        final errorClient = MockClient(
          (_) async => http.Response('{"error": "forbidden"}', 403),
        );
        final forbiddenResult = await GooglePlacesSpaRepository(
          apiKey: 'bad-key',
          client: errorClient,
          fallbackRepository: fallbackRepo,
        ).fetchSpas();
        expect(forbiddenResult.single.id, 'seed_1');
      },
    );
  });

  group('Custom photo support', () {
    test('validates bundled asset image paths safely', () {
      expect(
        Spa.sanitizeAssetImagePath('assets/images/mount-austin.jpg'),
        'assets/images/mount-austin.jpg',
      );
      expect(Spa.sanitizeAssetImagePath('../secret.jpg'), isNull);
      expect(Spa.sanitizeAssetImagePath('assets/images/../x.png'), isNull);
      expect(Spa.sanitizeAssetImagePath('assets/data/jb_spas.json'), isNull);
      expect(Spa.sanitizeAssetImagePath('assets/images/bad.svg'), isNull);
    });

    test('persists custom photo bytes and HTTPS URLs cleanly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = SpaDirectoryController(
        repository: _InMemorySpaRepository(loadedAssetSpas),
        preferences: prefs,
      );
      await controller.loadSpas();

      final pngBytes = Uint8List.fromList(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
        ),
      );
      final savedBytes = await controller.setCustomPhotoBytes(
        loadedAssetSpas.first.id,
        pngBytes,
      );
      expect(savedBytes, isTrue);
      expect(controller.hasCustomPhoto(loadedAssetSpas.first.id), isTrue);

      final reloadedController = SpaDirectoryController(
        repository: _InMemorySpaRepository(loadedAssetSpas),
        preferences: prefs,
      );
      expect(
        reloadedController.customPhotoBytesFor(loadedAssetSpas.first.id),
        pngBytes,
      );

      final rejectedHttp = await reloadedController.setCustomPhotoUrl(
        loadedAssetSpas.first.id,
        'http://insecure.example.com/spa.jpg',
      );
      expect(rejectedHttp, isFalse);

      final savedUrl = await reloadedController.setCustomPhotoUrl(
        loadedAssetSpas.first.id,
        'https://cdn.example.com/spa-custom.jpg',
      );
      expect(savedUrl, isTrue);
      expect(
        reloadedController.resolvedPhotoUrlFor(loadedAssetSpas.first),
        'https://cdn.example.com/spa-custom.jpg',
      );
      expect(
        reloadedController.customPhotoBytesFor(loadedAssetSpas.first.id),
        isNull,
      );

      await reloadedController.clearCustomPhoto(loadedAssetSpas.first.id);
      expect(
        reloadedController.hasCustomPhoto(loadedAssetSpas.first.id),
        isFalse,
      );
    });

    testWidgets('adds a custom gallery photo on SpaDetailScreen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = SpaDirectoryController(
        repository: _InMemorySpaRepository(loadedAssetSpas),
        preferences: prefs,
      );
      await controller.loadSpas();

      final samplePng = Uint8List.fromList(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
        ),
      );
      final spa = loadedAssetSpas.first;

      await tester.pumpWidget(
        MaterialApp(
          home: SpaDetailScreen(
            spa: spa,
            controller: controller,
            pickCustomPhotoBytes: () async => samplePng,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Add Custom Photo'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Custom Photo'));
      await tester.pumpAndSettle();

      expect(find.text('Choose from Gallery'), findsOneWidget);
      await tester.tap(find.text('Choose from Gallery'));
      await tester.pumpAndSettle();

      expect(controller.customPhotoBytesFor(spa.id), samplePng);
      expect(find.text('Custom'), findsOneWidget);
      expect(find.text('Edit Photo'), findsOneWidget);
    });
  });

  group('Causeway & Tuas checkpoint status', () {
    test('parses LTA traffic-images cameras and falls back cleanly', () async {
      final client = MockClient((request) async {
        expect(
          request.url.toString(),
          'https://api.data.gov.sg/v1/transport/traffic-images',
        );
        return http.Response(
          jsonEncode({
            'items': [
              {
                'timestamp': '2026-12-29T12:47:43+08:00',
                'cameras': [
                  {
                    'camera_id': '2701',
                    'timestamp': '2026-12-29T12:46:03+08:00',
                    'image': 'https://images.data.gov.sg/api/traffic-images/2701.jpg',
                  },
                  {
                    'camera_id': '4703',
                    'timestamp': '2026-12-29T12:46:03+08:00',
                    'image': 'https://images.data.gov.sg/api/traffic-images/4703.jpg',
                  },
                ],
              },
            ],
          }),
          200,
        );
      });

      final repo = LtaCrossingRepository(client: client);
      final snapshot = await repo.fetchCheckpointCameras();

      expect(snapshot.isFromLiveFeed, isTrue);
      expect(snapshot.liveCountFor(CheckpointSide.causeway), 1);
      expect(snapshot.liveCountFor(CheckpointSide.tuas), 1);
      expect(
        snapshot.camerasFor(CheckpointSide.causeway).first.imageUrl,
        'https://images.data.gov.sg/api/traffic-images/2701.jpg',
      );

      final offlineRepo = LtaCrossingRepository(
        client: MockClient((_) async => http.Response('error', 503)),
      );
      final offline = await offlineRepo.fetchCheckpointCameras();
      expect(offline.isFromLiveFeed, isFalse);
      expect(offline.notice, contains('HTTP 503'));
    });

    testWidgets(
      'navigates to Crossing tab, switches to Tuas, and filters Explore area',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final spaController = SpaDirectoryController(
          repository: _InMemorySpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await spaController.loadSpas();

        final crossingController = CrossingStatusController(
          repository: _FakeCrossingRepository(),
        );

        await tester.pumpWidget(
          JbSpaApp(
            controller: spaController,
            crossingController: crossingController,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Causeway & Tuas Live Cams'), findsOneWidget);
        await tester.tap(find.text('Crossing'));
        await tester.pumpAndSettle();

        expect(find.text('Causeway & Tuas Status'), findsOneWidget);
        expect(find.text('Tuas 2nd Link'), findsOneWidget);

        await tester.tap(find.text('Tuas 2nd Link'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Bukit Indah'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bukit Indah'));
        await tester.pumpAndSettle();

        expect(spaController.currentTabIndex, 0);
        expect(spaController.selectedArea, 'Bukit Indah');
      },
    );
  });
}

class _FakeCrossingRepository implements CrossingRepository {
  @override
  Future<CrossingSnapshot> fetchCheckpointCameras() async {
    return CrossingSnapshot(
      cameras: LtaCrossingRepository.defaultCameraCatalog,
      fetchedAt: DateTime.utc(2026, 12, 29, 4, 45),
      isFromLiveFeed: false,
      notice: 'Test preview snapshot',
    );
  }
}

class _StaticSpaRepository implements SpaRepository {
  const _StaticSpaRepository(this.spas);

  final List<Spa> spas;

  @override
  Future<List<Spa>> fetchSpas() async => spas;

  @override
  Future<String?> resolvePhotoUrl(
    String photoResourceName, {
    int maxWidthPx = 900,
  }) async => null;
}
