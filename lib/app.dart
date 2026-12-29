import 'package:material_ui/material_ui.dart';

import 'state/spa_directory_controller.dart';
import 'theme/app_theme.dart';
import 'screens/explore_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/map_screen.dart';

class JbSpaApp extends StatelessWidget {
  const JbSpaApp({super.key, required this.controller});

  final SpaDirectoryController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JB Spa Guide',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: _MainNavigationShell(controller: controller),
    );
  }
}

class _MainNavigationShell extends StatelessWidget {
  const _MainNavigationShell({required this.controller});

  final SpaDirectoryController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final tabIndex = controller.currentTabIndex;
        final favoriteCount = controller.favoriteCount;

        Widget body;
        switch (tabIndex) {
          case 1:
            body = MapScreen(controller: controller);
          case 2:
            body = FavoritesScreen(controller: controller);
          case 0:
          default:
            body = ExploreScreen(controller: controller);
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
