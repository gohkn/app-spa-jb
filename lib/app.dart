import 'package:material_ui/material_ui.dart';

import 'models/crossing_status.dart';
import 'repositories/crossing_repository.dart';
import 'repositories/exchange_rate_repository.dart';
import 'state/crossing_status_controller.dart';
import 'state/exchange_rate_controller.dart';
import 'state/spa_directory_controller.dart';
import 'theme/app_theme.dart';
import 'screens/crossing_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/map_screen.dart';

class JbSpaApp extends StatefulWidget {
  const JbSpaApp({
    super.key,
    required this.controller,
    this.crossingController,
    this.exchangeController,
    this.enableWelcomePrompt = false,
  });

  final SpaDirectoryController controller;
  final CrossingStatusController? crossingController;
  final ExchangeRateController? exchangeController;
  final bool enableWelcomePrompt;

  @override
  State<JbSpaApp> createState() => _JbSpaAppState();
}

class _JbSpaAppState extends State<JbSpaApp> {
  late final CrossingStatusController _crossingController;
  late final bool _ownsCrossingController;
  late final ExchangeRateController _exchangeController;
  late final bool _ownsExchangeController;

  @override
  void initState() {
    super.initState();
    _ownsCrossingController = widget.crossingController == null;
    _crossingController =
        widget.crossingController ??
        CrossingStatusController(repository: LtaCrossingRepository());
    _ownsExchangeController = widget.exchangeController == null;
    _exchangeController =
        widget.exchangeController ??
        ExchangeRateController(repository: LiveExchangeRateRepository());
  }

  @override
  void dispose() {
    if (_ownsCrossingController) {
      _crossingController.dispose();
    }
    if (_ownsExchangeController) {
      _exchangeController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JB SPALAH',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: _MainNavigationShell(
        controller: widget.controller,
        crossingController: _crossingController,
        exchangeController: _exchangeController,
        enableWelcomePrompt: widget.enableWelcomePrompt,
      ),
    );
  }
}

class _MainNavigationShell extends StatelessWidget {
  const _MainNavigationShell({
    required this.controller,
    required this.crossingController,
    required this.exchangeController,
    this.enableWelcomePrompt = false,
  });

  final SpaDirectoryController controller;
  final CrossingStatusController crossingController;
  final ExchangeRateController exchangeController;
  final bool enableWelcomePrompt;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final tabIndex = controller.currentTabIndex.clamp(0, 3);
        final favoriteCount = controller.favoriteCount;

        Widget body;
        switch (tabIndex) {
          case 1:
            body = MapScreen(
              controller: controller,
              exchangeController: exchangeController,
            );
          case 2:
            body = CrossingScreen(
              crossingController: crossingController,
              exchangeController: exchangeController,
              onSelectJbArea: (area) {
                controller.selectArea(area);
                controller.setTabIndex(0);
              },
              onBrowseCrossingSpas: (side) {
                controller.applyCrossingPreset(
                  side == CheckpointSide.causeway
                      ? SpaCrossingFilter.causeway
                      : SpaCrossingFilter.tuas,
                );
              },
            );
          case 3:
            body = FavoritesScreen(
              controller: controller,
              exchangeController: exchangeController,
            );
          case 0:
          default:
            body = ExploreScreen(
              controller: controller,
              exchangeController: exchangeController,
              enableWelcomePrompt: enableWelcomePrompt,
              onOpenCrossings: () => controller.setTabIndex(2),
            );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: tabIndex,
            onDestinationSelected: controller.setTabIndex,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.spa_outlined),
                selectedIcon: Icon(Icons.spa_rounded),
                label: 'Explore',
              ),
              const NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map_rounded),
                label: 'Map',
              ),
              const NavigationDestination(
                icon: Icon(Icons.traffic_outlined),
                selectedIcon: Icon(Icons.traffic_rounded),
                label: 'Crossing',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: favoriteCount > 0,
                  label: Text('$favoriteCount'),
                  child: const Icon(Icons.favorite_border_rounded),
                ),
                selectedIcon: Badge(
                  isLabelVisible: favoriteCount > 0,
                  label: Text('$favoriteCount'),
                  child: const Icon(Icons.favorite_rounded),
                ),
                label: 'Saved',
              ),
            ],
          ),
        );
      },
    );
  }
}
