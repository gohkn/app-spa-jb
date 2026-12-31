import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jb_spa_finder/app.dart';
import 'package:jb_spa_finder/data/sg_jb_holidays.dart';
import 'package:jb_spa_finder/models/crossing_status.dart';
import 'package:jb_spa_finder/models/exchange_rate.dart';
import 'package:jb_spa_finder/models/spa.dart';
import 'package:jb_spa_finder/repositories/crossing_repository.dart';
import 'package:jb_spa_finder/repositories/exchange_rate_repository.dart';
import 'package:jb_spa_finder/repositories/google_places_spa_repository.dart';
import 'package:jb_spa_finder/repositories/spa_repository.dart';
import 'package:jb_spa_finder/screens/crossing_screen.dart';
import 'package:jb_spa_finder/screens/favorites_screen.dart';
import 'package:jb_spa_finder/screens/spa_detail_screen.dart';
import 'package:jb_spa_finder/state/crossing_status_controller.dart';
import 'package:jb_spa_finder/state/exchange_rate_controller.dart';
import 'package:jb_spa_finder/state/spa_directory_controller.dart';
import 'package:jb_spa_finder/theme/app_theme.dart';
import 'package:jb_spa_finder/utils/external_links.dart';
import 'package:jb_spa_finder/widgets/spa_ad_banner.dart';
import 'package:jb_spa_finder/widgets/spa_card.dart';
import 'package:jb_spa_finder/utils/shortlist.dart';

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

class _FakeExchangeRateRepository implements ExchangeRateRepository {
  const _FakeExchangeRateRepository({
    this.rate = 3.2030,
    this.isLive = true,
    this.rateDate = '2026-12-28',
  });

  final double rate;
  final bool isLive;
  final String rateDate;

  @override
  Future<ExchangeRateSnapshot> fetchLatestRate() async {
    return ExchangeRateSnapshot(
      sgdToMyr: rate,
      rateDate: rateDate,
      fetchedAt: DateTime.utc(2026, 12, 29, 12, 0),
      sourceLabel: isLive ? 'Test Live Feed' : 'Offline Indicative Rate',
      isLive: isLive,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Spa> loadedAssetSpas;

  setUpAll(() async {
    loadedAssetSpas = await const LocalSpaRepository().fetchSpas();
  });

  group('Spa model & LocalSpaRepository', () {
    test('loads verified Johor Bahru spas without placeholder 555 phones', () {
      expect(loadedAssetSpas.length, 18);
      expect(loadedAssetSpas.any((s) => s.area == 'Mount Austin'), isTrue);
      expect(loadedAssetSpas.any((s) => s.area == 'Bukit Indah'), isTrue);
      expect(loadedAssetSpas.every((s) => s.services.isNotEmpty), isTrue);
      expect(loadedAssetSpas.every((s) => !s.phone.contains('555 01')), isTrue);
      expect(
        loadedAssetSpas.every((s) => !s.whatsapp.contains('55501')),
        isTrue,
      );
    });

    test('handles overnight opening hours accurately', () {
      const lateNightSpa = Spa(
        id: 'test-late',
        name: 'Late Lounge',
        area: 'Southkey & Pelangi',
        neighborhood: 'Taman Pelangi',
        address: 'Jalan Abiad',
        latitude: 1.4826,
        longitude: 103.7683,
        rating: 4.5,
        reviewCount: 100,
        priceTier: '\$',
        minPriceRm: 66,
        maxPriceRm: 198,
        openTime: '11:00',
        closeTime: '05:00',
        category: 'Reflexology & Lounge',
        highlights: ['Open Until 5 AM'],
        description: 'Late night spa',
        phone: '+60 7-333 3333',
        whatsapp: '',
        accentHex: '#C95E38',
        services: [],
      );

      expect(lateNightSpa.isOpenAt(DateTime(2026, 12, 28, 14, 0)), isTrue);
      expect(lateNightSpa.isOpenAt(DateTime(2026, 12, 28, 3, 45)), isTrue);
      expect(lateNightSpa.isOpenAt(DateTime(2026, 12, 28, 9, 30)), isFalse);
      expect(lateNightSpa.hasPhone, isTrue);
      expect(lateNightSpa.hasWhatsApp, isFalse);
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
        'phone': '+60 7-222 8266',
        'whatsapp': '',
        'websiteUrl': 'http://insecure.example.com',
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
      expect(sanitized.accentHex, '#0B7A68');
      expect(sanitized.websiteUrl, isNull);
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

    Future<ExchangeRateController> createExchangeController() async {
      final prefs = await SharedPreferences.getInstance();
      final controller = ExchangeRateController(
        repository: const _FakeExchangeRateRepository(rate: 3.2030),
        preferences: prefs,
      );
      await controller.refresh();
      return controller;
    }

    void usePhoneViewport(
      WidgetTester tester, {
      Size size = const Size(412, 915),
    }) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('filters by Johor Bahru area and search query', (tester) async {
      usePhoneViewport(tester);
      final controller = await createController();
      final fxController = await createExchangeController();

      await tester.pumpWidget(
        JbSpaApp(controller: controller, exchangeController: fxController),
      );
      await tester.pumpAndSettle();

      expect(find.text('JB SPALAH'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('18 spas found'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('18 spas found'), findsOneWidget);

      // Scroll back up to tap Mount Austin area chip
      await tester.scrollUntilVisible(
        find.text('Mount Austin').first,
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Mount Austin').first);
      await tester.pumpAndSettle();

      expect(find.text('3 spas found'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('38°C Onsen Spa JB Mount Austin'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('38°C Onsen Spa JB Mount Austin'), findsOneWidget);
      expect(find.text('Family Thai Spa (Desa Tebrau)'), findsOneWidget);

      // Search within filtered area
      await tester.scrollUntilVisible(
        find.byType(TextField),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(find.byType(TextField), 'Onsen');
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('1 spa found'), findsOneWidget);
      expect(find.text('38°C Onsen Spa JB Mount Austin'), findsOneWidget);

      // Reset filters
      await tester.scrollUntilVisible(
        find.text('Reset filters'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('18 spas found'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('18 spas found'), findsOneWidget);
    });

    testWidgets('toggles and persists saved favorites across Saved tab', (
      tester,
    ) async {
      usePhoneViewport(tester);
      final controller = await createController();
      final fxController = await createExchangeController();

      await tester.pumpWidget(
        JbSpaApp(controller: controller, exchangeController: fxController),
      );
      await tester.pumpAndSettle();

      // Switch to Saved tab while empty
      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('No saved spas yet'), findsOneWidget);

      // Jump back to Explore via CTA button
      await tester.tap(find.text('Browse JB Spas'));
      await tester.pumpAndSettle();

      // Scroll full first SpaCard cleanly into view and save it
      await tester.scrollUntilVisible(
        find.text('Details'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final favButton = find.byIcon(Icons.favorite_border_rounded).first;
      await tester.ensureVisible(favButton);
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

    testWidgets('opens spa detail screen and calculates MYR and SGD estimate', (
      tester,
    ) async {
      usePhoneViewport(tester);
      final controller = await createController();
      final fxController = await createExchangeController();

      await tester.pumpWidget(
        JbSpaApp(controller: controller, exchangeController: fxController),
      );
      await tester.pumpAndSettle();

      // Search for 38°C Onsen Spa for deterministic treatment item testing
      await tester.enterText(find.byType(TextField), 'Onsen');
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Details'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Details').first);
      await tester.pumpAndSettle();

      expect(find.text('About this sanctuary'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Treatment Menu'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(find.text('Treatment Menu'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Private Mineral Onsen Soak'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      final serviceItem = find.text('Private Mineral Onsen Soak');
      expect(serviceItem, findsOneWidget);

      // Select treatment to verify MYR + live SGD estimator bar
      await tester.tap(serviceItem);
      await tester.pumpAndSettle();

      expect(find.text('1 selected • 45 min'), findsOneWidget);
      expect(find.text('Est. RM 128'), findsOneWidget);
      expect(find.textContaining('≈ S\$ 39.96'), findsOneWidget);
    });

    testWidgets('opens in-app Privacy & Data Info sheet cleanly', (
      tester,
    ) async {
      usePhoneViewport(tester);
      final controller = await createController();
      final fxController = await createExchangeController();

      await tester.pumpWidget(
        JbSpaApp(controller: controller, exchangeController: fxController),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.info_outline_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Privacy & On-Device Storage'), findsOneWidget);
      expect(find.text('Live Public Data & Disclaimers'), findsOneWidget);
      expect(find.text('Read Full Privacy Policy Online'), findsOneWidget);
    });

    testWidgets('renders cleanly on narrow phone width with 1.25x font scale', (
      tester,
    ) async {
      usePhoneViewport(tester, size: const Size(340, 740));
      final controller = await createController();
      final fxController = await createExchangeController();

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
          child: JbSpaApp(
            controller: controller,
            exchangeController: fxController,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('MYR <-> SGD Exchange Rate & Converter', () {
    test('fetches Frankfurter primary feed, falls back to Open ER, and handles errors', () async {
      final frankfurterClient = MockClient((request) async {
        expect(request.url.host, 'api.frankfurter.dev');
        return http.Response(
          jsonEncode({
            'amount': 1.0,
            'base': 'SGD',
            'date': '2026-12-28',
            'rates': {'MYR': 3.2150},
          }),
          200,
        );
      });

      final primarySnap = await LiveExchangeRateRepository(
        client: frankfurterClient,
      ).fetchLatestRate();
      expect(primarySnap.isLive, isTrue);
      expect(primarySnap.sgdToMyr, closeTo(3.2150, 0.0001));
      expect(primarySnap.myrToSgd, closeTo(1 / 3.2150, 0.0001));
      expect(primarySnap.rateDate, '2026-12-28');

      final fallbackClient = MockClient((request) async {
        if (request.url.host == 'api.frankfurter.dev') {
          return http.Response('unavailable', 503);
        }
        expect(request.url.host, 'open.er-api.com');
        return http.Response(
          jsonEncode({
            'result': 'success',
            'time_last_update_unix': 1798502551,
            'rates': {'SGD': 1, 'MYR': 3.1950},
          }),
          200,
        );
      });

      final secondarySnap = await LiveExchangeRateRepository(
        client: fallbackClient,
      ).fetchLatestRate();
      expect(secondarySnap.isLive, isTrue);
      expect(secondarySnap.sgdToMyr, closeTo(3.1950, 0.0001));

      final offlineClient = MockClient(
        (_) async => http.Response('error', 500),
      );
      final offlineSnap = await LiveExchangeRateRepository(
        client: offlineClient,
      ).fetchLatestRate();
      expect(offlineSnap.isLive, isFalse);
      expect(offlineSnap.sgdToMyr, ExchangeRateSnapshot.defaultSgdToMyr);
    });

    test(
      'ExchangeRateController caches live rates across offline restarts',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final liveController = ExchangeRateController(
          repository: const _FakeExchangeRateRepository(
            rate: 3.2500,
            isLive: true,
            rateDate: '2026-12-29',
          ),
          preferences: prefs,
        );
        await liveController.refresh();
        expect(liveController.snapshot.sgdToMyr, closeTo(3.2500, 0.0001));

        final cachedOfflineController = ExchangeRateController(
          repository: const _FakeExchangeRateRepository(
            rate: 3.0000,
            isLive: false,
          ),
          preferences: prefs,
        );
        expect(
          cachedOfflineController.snapshot.sgdToMyr,
          closeTo(3.2500, 0.0001),
        );

        await cachedOfflineController.refresh();
        expect(
          cachedOfflineController.snapshot.sgdToMyr,
          closeTo(3.2500, 0.0001),
        );
      },
    );

    testWidgets(
      'converts MYR to SGD and swaps to SGD to MYR in interactive converter sheet',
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

        final fxController = ExchangeRateController(
          repository: const _FakeExchangeRateRepository(rate: 3.2000),
          preferences: prefs,
        );
        await fxController.refresh();

        await tester.pumpWidget(
          JbSpaApp(controller: spaController, exchangeController: fxController),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Convert'));
        await tester.pumpAndSettle();

        expect(find.text('1 SGD = RM 3.2000'), findsOneWidget);
        expect(find.text('1 MYR = S\$ 0.3125'), findsOneWidget);
        expect(find.text('S\$ 31.25'), findsOneWidget);

        await tester.enterText(find.byKey(const Key('fx_amount_input')), '160');
        await tester.pumpAndSettle();
        expect(find.text('S\$ 50.00'), findsOneWidget);

        await tester.tap(find.byKey(const Key('fx_swap_button')));
        await tester.pumpAndSettle();
        expect(find.text('RM 512.00'), findsOneWidget);
      },
    );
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
      'navigates to Crossing tab, displays MYR/SGD rate, switches to Tuas, and filters Explore area',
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
        final fxController = ExchangeRateController(
          repository: const _FakeExchangeRateRepository(rate: 3.2030),
          preferences: prefs,
        );
        await fxController.refresh();

        await tester.pumpWidget(
          JbSpaApp(
            controller: spaController,
            crossingController: crossingController,
            exchangeController: fxController,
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
          find.text('MYR ⇄ SGD Exchange Rate'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('MYR ⇄ SGD Exchange Rate'), findsOneWidget);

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

  group('BMAD Round 1: Cross-border discovery & multi-pax booking', () {
    test('Spa.isOpenLate and shortCrossingLabel classify curated outlets', () {
      final lateNight = loadedAssetSpas.where((s) => s.isOpenLate).toList();
      final tuasSide = loadedAssetSpas
          .where((s) => s.prefersTuasCrossing)
          .toList();

      expect(lateNight.any((s) => s.name.contains('Bangkok Spa')), isTrue);
      expect(lateNight.any((s) => s.name.contains('SPA Manja')), isTrue);
      expect(
        lateNight.any((s) => s.name.contains('Breeze Spa at Amari')),
        isFalse,
      );
      expect(tuasSide.every((s) => s.shortCrossingLabel == 'Via Tuas'), isTrue);
      expect(
        loadedAssetSpas
            .where((s) => !s.prefersTuasCrossing)
            .every((s) => s.shortCrossingLabel == 'Via Causeway'),
        isTrue,
      );
    });

    test(
      'SpaDirectoryController filters by route, budget cap, and Open Late',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _InMemorySpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();

        controller.setCrossingFilter(SpaCrossingFilter.tuas);
        expect(controller.hasActiveFilters, isTrue);
        expect(
          controller.filteredSpas.every((s) => s.prefersTuasCrossing),
          isTrue,
        );

        controller.setCrossingFilter(SpaCrossingFilter.causeway);
        controller.setMaxBudgetRm(150);
        controller.toggleOpenLateOnly();

        final subset = controller.filteredSpas;
        expect(subset, isNotEmpty);
        expect(
          subset.every(
            (s) =>
                !s.prefersTuasCrossing && s.minPriceRm <= 150 && s.isOpenLate,
          ),
          isTrue,
        );

        controller.resetFilters();
        expect(controller.hasActiveFilters, isFalse);
        expect(controller.crossingFilter, SpaCrossingFilter.all);
        expect(controller.maxBudgetRm, isNull);
        expect(controller.openLateOnly, isFalse);
        expect(controller.filteredSpas.length, 18);
      },
    );

    test('ExternalLinks.buildInquiryMessage formats pax, timing, and dual currency', () {
      final spa = loadedAssetSpas.first;
      final fx = const ExchangeRateSnapshot(sgdToMyr: 3.20);
      final msg = ExternalLinks.buildInquiryMessage(
        spa,
        selectedServices: [spa.services.first],
        pax: 2,
        preferredTiming: 'Evening',
        estimatedTotalRm: spa.services.first.priceRm * 2,
        exchangeRate: fx,
      );

      expect(msg, contains(spa.name));
      expect(msg, contains('2 guests (Evening)'));
      expect(msg, contains(spa.services.first.name));
      expect(msg, contains('Est. RM ${spa.services.first.priceRm * 2}'));
      expect(msg, contains('S\$'));
    });

    testWidgets(
      'Explore filters by Open Late, Budget & Crossing, and Crossing tab jumps to Tuas spas',
      (tester) async {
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

        final fxController = ExchangeRateController(
          repository: const _FakeExchangeRateRepository(rate: 3.2030),
          preferences: prefs,
        );
        await fxController.refresh();

        await tester.pumpWidget(
          JbSpaApp(
            controller: controller,
            crossingController: CrossingStatusController(
              repository: _FakeCrossingRepository(),
            ),
            exchangeController: fxController,
          ),
        );
        await tester.pumpAndSettle();

        // Switch to Crossing -> Tuas 2nd Link -> Browse All Tuas Spas
        await tester.tap(find.text('Crossing'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tuas 2nd Link'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Browse All Tuas Spas'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Browse All Tuas Spas'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Browse All Tuas Spas'));
        await tester.pumpAndSettle();

        expect(controller.currentTabIndex, 0);
        expect(controller.crossingFilter, SpaCrossingFilter.tuas);
        expect(find.text('Tuas Side'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Via Tuas'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Via Tuas'), findsWidgets);

        // Intersect with Open Late chip
        await tester.scrollUntilVisible(
          find.text('Open Late'),
          -150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open Late'));
        await tester.pumpAndSettle();
        expect(controller.openLateOnly, isTrue);
        expect(
          controller.filteredSpas.every(
            (s) => s.prefersTuasCrossing && s.isOpenLate,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'SpaDetailScreen scales 1-4 pax estimate cleanly and copies inquiry on narrow viewport',
      (tester) async {
        tester.view.physicalSize = const Size(340, 740);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        String? copiedClipboard;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (methodCall) async {
            if (methodCall.method == 'Clipboard.setData') {
              final args = methodCall.arguments as Map<dynamic, dynamic>;
              copiedClipboard = args['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _InMemorySpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();

        final fxController = ExchangeRateController(
          repository: const _FakeExchangeRateRepository(rate: 3.2000),
          preferences: prefs,
        );
        await fxController.refresh();

        final onsenSpa = loadedAssetSpas.first;

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
            child: MaterialApp(
              home: SpaDetailScreen(
                spa: onsenSpa,
                controller: controller,
                exchangeController: fxController,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Party size & preferred time'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.text('2 pax'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2 pax'));
        await tester.ensureVisible(find.text('Evening'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Evening'));

        await tester.scrollUntilVisible(
          find.text('Private Mineral Onsen Soak'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.text('Private Mineral Onsen Soak'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Private Mineral Onsen Soak'));
        await tester.pumpAndSettle();

        expect(find.text('Est. RM 256'), findsOneWidget);
        expect(find.textContaining('2 pax • Evening'), findsOneWidget);
        expect(find.textContaining('RM 128/pax'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip('Copy booking inquiry'));
        await tester.pumpAndSettle();

        expect(
          find.text('Booking inquiry copied to clipboard.'),
          findsOneWidget,
        );
        expect(copiedClipboard, isNotNull);
        expect(copiedClipboard, contains('2 guests (Evening)'));
        expect(copiedClipboard, contains('Est. RM 256'));
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('BMAD Round 3: UX audit', () {
    testWidgets('SpaCard favourite button meets 44dp touch target', (
      tester,
    ) async {
      final spas = loadedAssetSpas;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SpaCard(
                spa: spas.first,
                isFavorite: false,
                onTap: () {},
                onToggleFavorite: () {},
                onLocateOnMap: () {},
              ),
            ),
          ),
        ),
      );
      final heart = find.bySemanticsLabel('Save spa to favorites');
      expect(heart, findsOneWidget);
      final size = tester.getSize(
        find.ancestor(of: heart, matching: find.byType(InkWell)).first,
      );
      expect(size.width >= 44 && size.height >= 44, isTrue);
    });
  });

  group('BMAD Round 2: Shortlist planner', () {
    test('sorts, summarises budget and builds share text', () async {
      final spas = await const LocalSpaRepository().fetchSpas();
      final pick = spas.take(4).toList();
      final cheapest = sortShortlist(pick, ShortlistSort.cheapest);
      for (var i = 1; i < cheapest.length; i++) {
        expect(cheapest[i].minPriceRm >= cheapest[i - 1].minPriceRm, isTrue);
      }
      final byArea = sortShortlist(pick, ShortlistSort.area);
      for (var i = 1; i < byArea.length; i++) {
        expect(byArea[i].area.compareTo(byArea[i - 1].area) >= 0, isTrue);
      }
      expect(sortShortlist(pick, ShortlistSort.saved), pick);
      final budget = shortlistBudget(pick)!;
      expect(budget.minRm <= budget.maxRm, isTrue);
      expect(shortlistBudget(const []), isNull);
      final text = buildShortlistText(pick);
      expect(text, startsWith('My JB spa shortlist'));
      expect(text, contains('1. ${pick.first.name}'));
      expect(text.split('\n').length, pick.length + 1);
    });
  });

  group('BMAD Round 4: Access, Compare, Trip Cost & Accessibility', () {
    test(
      'SpaDirectoryController filters by SpaAccessFilter and persists sort',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();

        controller.setAccessFilter(SpaAccessFilter.walkableCiq);
        expect(controller.hasActiveFilters, isTrue);
        expect(
          controller.filteredSpas.every((s) => s.isWalkableFromCiq),
          isTrue,
        );

        controller.setAccessFilter(SpaAccessFilter.couplesSuite);
        expect(controller.filteredSpas.every((s) => s.hasCouplesSuite), isTrue);

        controller.resetFilters();
        expect(controller.accessFilter, SpaAccessFilter.all);
        expect(controller.hasActiveFilters, isFalse);

        await controller.setShortlistSort(ShortlistSort.cheapest);
        final reloaded = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        expect(reloaded.shortlistSort, ShortlistSort.cheapest);
      },
    );

    testWidgets(
      'FavoritesScreen toggles Compare view cleanly at 340px @ 1.25x scale',
      (tester) async {
        tester.view.physicalSize = const Size(340, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();
        await controller.toggleFavorite(loadedAssetSpas[0].id);
        await controller.toggleFavorite(loadedAssetSpas[1].id);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: FavoritesScreen(controller: controller),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final compareChip = find.byKey(
          const ValueKey('shortlist-compare-chip'),
        );
        expect(compareChip, findsOneWidget);
        await tester.ensureVisible(compareChip);
        await tester.tap(compareChip);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('shortlist-compare-card')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'SpaDetailScreen adds +RM 15 Grab/Bus ride and keeps 44dp copy button',
      (tester) async {
        tester.view.physicalSize = const Size(340, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();
        final spa = loadedAssetSpas.first;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: SpaDetailScreen(spa: spa, controller: controller),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final firstServicePrice = spa.services.first.priceRm;
        await tester.scrollUntilVisible(
          find.text(spa.services.first.name),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(spa.services.first.name));
        await tester.pumpAndSettle();

        final rideChip = find.byKey(const ValueKey('trip-ride-15'));
        await tester.scrollUntilVisible(
          rideChip,
          -200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        await tester.tap(rideChip);
        await tester.pumpAndSettle();

        expect(find.text('Est. RM ${firstServicePrice + 15}'), findsOneWidget);

        final copyButton = find.byTooltip('Copy booking inquiry');
        final copySize = tester.getSize(copyButton);
        expect(copySize.width >= 44 && copySize.height >= 44, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('BMAD Round 5: Venue Data & Trust Enrichment', () {
    test('curated dataset includes enriched parking, pairings & WhatsApp', () {
      expect(loadedAssetSpas.length, 18);
      expect(loadedAssetSpas.every((s) => s.parkingInfo != null), isTrue);
      expect(loadedAssetSpas.every((s) => s.nearbyPairings.isNotEmpty), isTrue);
      expect(loadedAssetSpas.every((s) => s.payPerVisit), isTrue);
      expect(loadedAssetSpas.where((s) => s.hasWhatsApp).length >= 4, isTrue);
      final bangkokSpa = loadedAssetSpas.firstWhere((s) => s.id == 'jb-07');
      expect(bangkokSpa.shuttleInfo, isNotNull);
    });

    testWidgets(
      'SpaCard shows Free Shuttle and SpaDetailScreen shows Getting There & Trust at 340px @ 1.25x',
      (tester) async {
        tester.view.physicalSize = const Size(340, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();
        final bangkokSpa = loadedAssetSpas.firstWhere((s) => s.id == 'jb-07');

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: Scaffold(
                body: SingleChildScrollView(
                  child: SpaCard(
                    spa: bangkokSpa,
                    isFavorite: false,
                    onTap: () {},
                    onToggleFavorite: () {},
                    onLocateOnMap: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        expect(find.text('Free Shuttle'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: SpaDetailScreen(spa: bangkokSpa, controller: controller),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final trustCard = find.byKey(const ValueKey('detail-trust-card'));
        await tester.scrollUntilVisible(
          trustCard,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();

        expect(find.text('Getting There & Trust'), findsOneWidget);
        expect(find.text('Pay-per-visit'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('BMAD Round 6: Smart Inquiry, Map Pins, RTS, Notes & Counter Card', () {
    test('distanceKmFromCheckpoint, fitsBeforeClose, inquiry prefs & notes', () async {
      final ciqSpa = loadedAssetSpas.firstWhere((s) => !s.prefersTuasCrossing);
      expect(ciqSpa.distanceKmFromCheckpoint() > 0, isTrue);
      expect(ciqSpa.checkpointDistanceLabel, contains('from CIQ'));

      final tuasSpa = loadedAssetSpas.firstWhere((s) => s.prefersTuasCrossing);
      expect(tuasSpa.checkpointDistanceLabel, contains('from Tuas'));

      // Overnight spa (11:00 - 05:00) fits 90m at 02:00, does not fit at 04:30.
      final lateSpa = loadedAssetSpas.firstWhere((s) => s.id == 'jb-07');
      expect(lateSpa.fitsBeforeClose(90, DateTime(2026, 12, 30, 2, 0)), isTrue);
      expect(
        lateSpa.fitsBeforeClose(90, DateTime(2026, 12, 30, 4, 30)),
        isFalse,
      );

      final msg = ExternalLinks.buildInquiryMessage(
        ciqSpa,
        selectedServices: [ciqSpa.services.first],
        pax: 2,
        therapistPreference: 'Female',
        roomPreference: 'Private / Lockable',
      );
      expect(msg, contains('Female therapist'));
      expect(msg, contains('Private / Lockable room'));

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = SpaDirectoryController(
        repository: _StaticSpaRepository(loadedAssetSpas),
        preferences: prefs,
      );
      await controller.setSpaNote(ciqSpa.id, 'Ask for therapist #12');
      final reloaded = SpaDirectoryController(
        repository: _StaticSpaRepository(loadedAssetSpas),
        preferences: prefs,
      );
      expect(reloaded.noteFor(ciqSpa.id), 'Ask for therapist #12');
    });

    testWidgets(
      'CrossingScreen shows RTS Link preview & SpaDetailScreen opens Counter Card at 340px @ 1.25x',
      (tester) async {
        tester.view.physicalSize = const Size(340, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();

        final crossingController = CrossingStatusController(
          repository: _FakeCrossingRepository(),
        );
        await crossingController.refresh();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: CrossingScreen(
                crossingController: crossingController,
                onSelectJbArea: (_) {},
                onBrowseCrossingSpas: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final rtsCard = find.byKey(const ValueKey('crossing-rts-preview'));
        await tester.scrollUntilVisible(
          rtsCard,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('RTS Link (Feb 2027 Target)'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: SpaDetailScreen(
                spa: loadedAssetSpas.first,
                controller: controller,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final counterBtn = find.byKey(
          const ValueKey('detail-counter-card-btn'),
        );
        await tester.scrollUntilVisible(
          counterBtn,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        await tester.tap(counterBtn);
        await tester.pumpAndSettle();

        expect(find.text('Show Receptionist (EN / 中文 / BM)'), findsOneWidget);
        expect(find.text('中文'), findsOneWidget);
        expect(find.text('Bahasa Melayu'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('BMAD Round 7: AdMob Banner & Dummy Preview', () {
    testWidgets(
      'SpaAdBanner renders dummy preview cleanly at 340px @ 1.25x scale',
      (tester) async {
        tester.view.physicalSize = const Size(340, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: const MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: Scaffold(
                body: Center(child: Text('Explore')),
                bottomNavigationBar: SpaAdBanner(forceDummyPreview: true),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('spa-dummy-ad-banner')),
          findsOneWidget,
        );
        expect(find.text('Ad Preview • 320×50 Banner Slot'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('BMAD Round 8: Crossing Planner, Checklist, Split & Calendar', () {
    test('CrossingStatusController persists side, pinned cam & checklist, and buildCalendarUrl is HTTPS', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = CrossingStatusController(
        repository: _FakeCrossingRepository(),
        preferences: prefs,
      );
      await controller.refresh();

      controller.selectSide(CheckpointSide.tuas);
      final tuasCams = controller.orderedCamerasFor(CheckpointSide.tuas);
      expect(tuasCams.length >= 2, isTrue);
      final secondId = tuasCams[1].cameraId;
      await controller.togglePinCamera(secondId);
      expect(
        controller.orderedCamerasFor(CheckpointSide.tuas).first.cameraId,
        secondId,
      );

      final item = CrossingStatusController.borderChecklistItems.first;
      await controller.toggleChecklistItem(item);
      expect(controller.isChecklistItemChecked(item), isTrue);

      final reloaded = CrossingStatusController(
        repository: _FakeCrossingRepository(),
        preferences: prefs,
      );
      expect(reloaded.selectedSide, CheckpointSide.tuas);
      expect(reloaded.pinnedCameraId, secondId);
      expect(reloaded.isChecklistItemChecked(item), isTrue);

      final spa = loadedAssetSpas.first;
      final calUrl = ExternalLinks.buildCalendarUrl(
        spa,
        selectedServices: [spa.services.first],
        pax: 2,
        preferredTiming: 'Evening',
      );
      expect(calUrl.scheme, 'https');
      expect(calUrl.host, 'calendar.google.com');
      expect(calUrl.queryParameters['text'], '${spa.name} (2 pax)');
    });

    testWidgets(
      'CrossingScreen checklist & SpaDetailScreen per-pax split + Calendar button at 340px @ 1.25x',
      (tester) async {
        tester.view.physicalSize = const Size(340, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final crossingController = CrossingStatusController(
          repository: _FakeCrossingRepository(),
          preferences: prefs,
        );
        await crossingController.refresh();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: CrossingScreen(
                crossingController: crossingController,
                onSelectJbArea: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final plannerCard = find.byKey(const ValueKey('crossing-planner-card'));
        await tester.scrollUntilVisible(
          plannerCard,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Best Time to Cross & Border Checklist'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: SpaDetailScreen(
                spa: loadedAssetSpas.first,
                controller: controller,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final firstService = loadedAssetSpas.first.services.first.name;
        await tester.scrollUntilVisible(
          find.text(firstService),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(firstService));
        await tester.pumpAndSettle();

        final pax2 = find.text('2 pax');
        await tester.scrollUntilVisible(
          pax2,
          -200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(pax2);
        await tester.pumpAndSettle();
        await tester.tap(pax2);
        await tester.pumpAndSettle();

        final calBtn = find.byKey(const ValueKey('detail-calendar-btn'));
        await tester.scrollUntilVisible(
          calBtn,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        final calSize = tester.getSize(calBtn);
        expect(calSize.height >= 44, isTrue);

        expect(find.textContaining('/pax'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('BMAD Round 9: Pre-Submission Polish', () {
    test('SpaDirectoryController persists hasSeenWelcome', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = SpaDirectoryController(
        repository: _StaticSpaRepository(loadedAssetSpas),
        preferences: prefs,
      );
      expect(controller.hasSeenWelcome, isFalse);
      await controller.markWelcomeSeen();
      expect(controller.hasSeenWelcome, isTrue);

      final reloaded = SpaDirectoryController(
        repository: _StaticSpaRepository(loadedAssetSpas),
        preferences: prefs,
      );
      expect(reloaded.hasSeenWelcome, isTrue);
    });

    testWidgets(
      'AppInfoSheet Share/Report buttons & 1-time Welcome sheet at 340px @ 1.25x',
      (tester) async {
        tester.view.physicalSize = const Size(340, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: JbSpaApp(
                controller: controller,
                crossingController: CrossingStatusController(
                  repository: _FakeCrossingRepository(),
                ),
                exchangeController: ExchangeRateController(
                  repository: const _FakeExchangeRateRepository(),
                ),
                enableWelcomePrompt: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Welcome to JB SPALAH!'), findsOneWidget);
        final dismissBtn = find.byKey(const ValueKey('welcome-dismiss-btn'));
        await tester.tap(dismissBtn);
        await tester.pumpAndSettle();
        expect(controller.hasSeenWelcome, isTrue);

        final infoBtn = find.byIcon(Icons.info_outline_rounded).first;
        await tester.tap(infoBtn);
        await tester.pumpAndSettle();

        final shareBtn = find.byKey(const ValueKey('info-share-app-btn'));
        final reportBtn = find.byKey(const ValueKey('info-report-spa-btn'));
        await tester.ensureVisible(shareBtn);
        expect(tester.getSize(shareBtn).height >= 44, isTrue);
        expect(tester.getSize(reportBtn).height >= 44, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('BMAD Round 10: Holidays, Camera Zoom, Visited, Indoor & A11y', () {
    test('SgJbHolidayCalendar & SpaDirectoryController persist visited, ratings, viewed & indoor filter', () async {
      final holidays = SgJbHolidayCalendar.upcoming(DateTime(2026, 12, 30));
      expect(holidays, isNotEmpty);
      expect(
        SgJbHolidayCalendar.isHighJamSoon(
          holidays.first,
          DateTime(2026, 12, 30),
        ),
        isTrue,
      );

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = SpaDirectoryController(
        repository: _StaticSpaRepository(loadedAssetSpas),
        preferences: prefs,
      );
      await controller.loadSpas();

      final firstSpa = loadedAssetSpas.first;
      await controller.toggleVisited(firstSpa.id);
      await controller.setPersonalRating(firstSpa.id, 5);
      await controller.recordRecentlyViewed(firstSpa.id);
      expect(controller.isVisited(firstSpa.id), isTrue);
      expect(controller.personalRatingFor(firstSpa.id), 5);
      expect(controller.recentlyViewedSpas.first.id, firstSpa.id);

      final allCount = controller.filteredSpas.length;
      controller.toggleIndoorMallOnly();
      expect(controller.indoorMallOnly, isTrue);
      expect(controller.filteredSpas.length, lessThanOrEqualTo(allCount));
      expect(controller.filteredSpas.every((s) => s.isIndoorOrMall), isTrue);

      final restored = SpaDirectoryController(
        repository: _StaticSpaRepository(loadedAssetSpas),
        preferences: prefs,
      );
      await restored.loadSpas();
      expect(restored.isVisited(firstSpa.id), isTrue);
      expect(restored.personalRatingFor(firstSpa.id), 5);
      expect(restored.recentlyViewedSpas.first.id, firstSpa.id);
    });

    testWidgets(
      'CrossingScreen holidays & camera zoom + Explore Indoor/Visited at 340px @ 1.25x',
      (tester) async {
        tester.view.physicalSize = const Size(340, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();

        final liveCrossingRepo = _LiveFakeCrossingRepository();
        final crossingController = CrossingStatusController(
          repository: liveCrossingRepo,
          preferences: prefs,
        );
        await crossingController.refresh();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: CrossingScreen(
                crossingController: crossingController,
                onSelectJbArea: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final camZoomTrigger = find.byIcon(Icons.zoom_in_rounded).first;
        await tester.ensureVisible(camZoomTrigger);
        await tester.tap(camZoomTrigger);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('camera-zoom-dialog')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('camera-zoom-close-btn')));
        await tester.pumpAndSettle();

        final holidaysCard = find.byKey(
          const ValueKey('crossing-holidays-card'),
        );
        await tester.scrollUntilVisible(
          holidaysCard,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(holidaysCard, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('BMAD Round 11: Body Intake Counter Card & Payment Readiness', () {
    testWidgets(
      'SpaDetailScreen payment badges + Counter Card focus/avoid chips & CrossingScreen payment guide at 340px @ 1.25x',
      (tester) async {
        tester.view.physicalSize = const Size(340, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();

        final crossingController = CrossingStatusController(
          repository: _FakeCrossingRepository(),
          preferences: prefs,
        );
        await crossingController.refresh();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: CrossingScreen(
                crossingController: crossingController,
                onSelectJbArea: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final paymentGuide = find.byKey(
          const ValueKey('crossing-payment-guide'),
        );
        await tester.scrollUntilVisible(
          paymentGuide,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(paymentGuide, findsOneWidget);
        expect(find.text('JB Payment & Tipping Guide'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: SpaDetailScreen(
                spa: loadedAssetSpas.first,
                controller: controller,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final paymentBadges = find.byKey(
          const ValueKey('detail-payment-badges'),
        );
        await tester.scrollUntilVisible(
          paymentBadges,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(paymentBadges, findsOneWidget);
        expect(find.text('DuitNow / TNG QR'), findsOneWidget);

        final counterBtn = find.byKey(
          const ValueKey('detail-counter-card-btn'),
        );
        await tester.scrollUntilVisible(
          counterBtn,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(counterBtn);
        await tester.pumpAndSettle();
        await tester.tap(counterBtn);
        await tester.pumpAndSettle();

        final lowerBackChip = find.byKey(
          const ValueKey('counter-focus-Lower Back'),
        );
        final noOilChip = find.byKey(
          const ValueKey('counter-pref-No Oil / Dry'),
        );
        await tester.ensureVisible(lowerBackChip);
        await tester.tap(lowerBackChip);
        await tester.ensureVisible(noOilChip);
        await tester.tap(noOilChip);
        await tester.pumpAndSettle();

        expect(find.textContaining('Lower Back'), findsWidgets);
        expect(find.textContaining('下背部'), findsOneWidget);
        expect(find.textContaining('免油干按'), findsOneWidget);
        expect(find.textContaining('tanpa minyak'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group(
    'BMAD Round 12: 18 Spas, Quick Match, New-to-Me & Explored Progress',
    () {
      test('SpaDirectoryController filters by SpaQuickGoal and unvisitedOnly across 18 spas', () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = SpaDirectoryController(
          repository: _StaticSpaRepository(loadedAssetSpas),
          preferences: prefs,
        );
        await controller.loadSpas();

        expect(controller.allSpas.length, 18);

        controller.applyQuickGoal(SpaQuickGoal.footReflex);
        expect(
          controller.filteredSpas.every(
            (s) => s.category == 'Reflexology & Lounge',
          ),
          isTrue,
        );
        expect(controller.filteredSpas, isNotEmpty);

        controller.applyQuickGoal(SpaQuickGoal.couples);
        expect(controller.filteredSpas.every((s) => s.hasCouplesSuite), isTrue);

        controller.applyQuickGoal(SpaQuickGoal.couples); // toggles off
        expect(controller.quickGoal, isNull);

        await controller.toggleVisited(loadedAssetSpas.first.id);
        controller.toggleUnvisitedOnly();
        expect(controller.unvisitedOnly, isTrue);
        expect(controller.filteredSpas.length, 17);
        expect(
          controller.filteredSpas.any((s) => s.id == loadedAssetSpas.first.id),
          isFalse,
        );
      });

      testWidgets(
        'ExploreScreen Quick Match, New-to-Me chip & Explored progress at 340px @ 1.25x',
        (tester) async {
          tester.view.physicalSize = const Size(340, 820);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();
          final controller = SpaDirectoryController(
            repository: _StaticSpaRepository(loadedAssetSpas),
            preferences: prefs,
          );
          await controller.loadSpas();
          await controller.toggleVisited(loadedAssetSpas.first.id);

          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
              child: JbSpaApp(
                controller: controller,
                crossingController: CrossingStatusController(
                  repository: _FakeCrossingRepository(),
                ),
                exchangeController: ExchangeRateController(
                  repository: const _FakeExchangeRateRepository(),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final goalStrip = find.byKey(
            const ValueKey('explore-quick-goal-strip'),
          );
          await tester.scrollUntilVisible(
            goalStrip,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(goalStrip);
          await tester.pumpAndSettle();
          expect(goalStrip, findsOneWidget);

          await tester.tap(find.byKey(const ValueKey('quick-goal-deepMuscle')));
          await tester.pumpAndSettle();
          expect(controller.quickGoal, SpaQuickGoal.deepMuscle);

          final unvisitedChip = find.byKey(
            const ValueKey('explore-unvisited-chip'),
          );
          await tester.scrollUntilVisible(
            unvisitedChip,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(unvisitedChip);
          await tester.pumpAndSettle();
          await tester.tap(unvisitedChip);
          await tester.pumpAndSettle();
          expect(controller.unvisitedOnly, isTrue);

          final progressPill = find.byKey(
            const ValueKey('explore-progress-pill'),
          );
          await tester.scrollUntilVisible(
            progressPill,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(progressPill, findsOneWidget);
          expect(find.text('1/18 Explored'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    },
  );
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

class _LiveFakeCrossingRepository implements CrossingRepository {
  @override
  Future<CrossingSnapshot> fetchCheckpointCameras() async {
    final liveCameras = LtaCrossingRepository.defaultCameraCatalog
        .map(
          (cam) => CheckpointCamera(
            cameraId: cam.cameraId,
            side: cam.side,
            label: cam.label,
            direction: cam.direction,
            imageUrl: 'https://images.data.gov.sg/api/traffic-images/2026/12/sample.jpg',
            capturedAt: DateTime.utc(2026, 12, 30, 4, 45),
            isLive: true,
          ),
        )
        .toList(growable: false);
    return CrossingSnapshot(
      cameras: liveCameras,
      fetchedAt: DateTime.utc(2026, 12, 30, 4, 45),
      isFromLiveFeed: true,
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
