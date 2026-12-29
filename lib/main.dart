import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'repositories/google_places_spa_repository.dart';
import 'repositories/spa_repository.dart';
import 'state/spa_directory_controller.dart';

const String _googlePlacesApiKey = String.fromEnvironment(
  'GOOGLE_PLACES_API_KEY',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
  await controller.loadSpas();

  runApp(JbSpaApp(controller: controller));
}
