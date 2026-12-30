import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'repositories/crossing_repository.dart';
import 'repositories/exchange_rate_repository.dart';
import 'repositories/google_places_spa_repository.dart';
import 'repositories/spa_repository.dart';
import 'state/crossing_status_controller.dart';
import 'state/exchange_rate_controller.dart';
import 'state/spa_directory_controller.dart';
import 'widgets/spa_ad_banner.dart';

const String _googlePlacesApiKey = String.fromEnvironment(
  'GOOGLE_PLACES_API_KEY',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(SpaAdMobService.initialize());

  final preferences = await SharedPreferences.getInstance();
  final SpaRepository repository = _googlePlacesApiKey.isNotEmpty
      ? GooglePlacesSpaRepository(
          apiKey: _googlePlacesApiKey,
          fallbackRepository: const LocalSpaRepository(),
        )
      : const LocalSpaRepository();

  final controller = SpaDirectoryController(
    repository: repository,
    preferences: preferences,
  );
  final exchangeController = ExchangeRateController(
    repository: LiveExchangeRateRepository(),
    preferences: preferences,
  );
  final crossingController = CrossingStatusController(
    repository: LtaCrossingRepository(),
    preferences: preferences,
  );
  unawaited(exchangeController.ensureLoaded());
  await controller.loadSpas();

  runApp(
    JbSpaApp(
      controller: controller,
      exchangeController: exchangeController,
      crossingController: crossingController,
      enableWelcomePrompt: true,
    ),
  );
}
