import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jb_spa_finder/app.dart';
import 'package:jb_spa_finder/models/spa.dart';
import 'package:jb_spa_finder/repositories/spa_repository.dart';
import 'package:jb_spa_finder/state/spa_directory_controller.dart';

class _InMemorySpaRepository implements SpaRepository {
  const _InMemorySpaRepository(this._spas);

  final List<Spa> _spas;

  @override
  Future<List<Spa>> fetchSpas() async => _spas;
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

    testWidgets('filters by Johor Bahru area and search query', (tester) async {
      final controller = await createController();

      await tester.pumpWidget(JbSpaApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('JB Spa Guide'), findsOneWidget);
      expect(find.text('12 spas found'), findsOneWidget);

      // Filter by Mount Austin area chip
      await tester.tap(find.text('Mount Austin').first);
      await tester.pumpAndSettle();

      expect(find.text('2 spas found'), findsOneWidget);
      expect(find.text('Austin Botanical Thai Sanctuary'), findsOneWidget);
      expect(find.text('Laman Lavender Muslimah Spa'), findsOneWidget);

      // Search within filtered area
      await tester.enterText(find.byType(TextField), 'Muslimah');
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('1 spa found'), findsOneWidget);
      expect(find.text('Laman Lavender Muslimah Spa'), findsOneWidget);

      // Reset filters
      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();

      expect(find.text('12 spas found'), findsOneWidget);
    });

    testWidgets('toggles and persists saved favorites across Saved tab', (
      tester,
    ) async {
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

      // Save the first displayed spa
      await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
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
      final controller = await createController();

      await tester.pumpWidget(JbSpaApp(controller: controller));
      await tester.pumpAndSettle();

      // Filter to Mount Austin for deterministic top card
      await tester.tap(find.text('Mount Austin').first);
      await tester.pumpAndSettle();

      final cardTitle = find.text('Austin Botanical Thai Sanctuary');
      await tester.ensureVisible(cardTitle);
      await tester.pumpAndSettle();
      await tester.tap(cardTitle);
      await tester.pumpAndSettle();

      expect(find.text('About this sanctuary'), findsOneWidget);

      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -380),
      );
      await tester.pumpAndSettle();

      expect(find.text('Treatment Menu'), findsOneWidget);
      final serviceItem = find.text('Traditional Royal Thai Massage');
      expect(serviceItem, findsOneWidget);

      // Select treatment to verify MYR estimator bar
      await tester.ensureVisible(serviceItem);
      await tester.pumpAndSettle();
      await tester.tap(serviceItem);
      await tester.pumpAndSettle();

      expect(find.text('1 selected • 90 min'), findsOneWidget);
      expect(find.text('Est. RM 128'), findsOneWidget);
    });
  });
}
