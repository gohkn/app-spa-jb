import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'repositories/spa_repository.dart';
import 'state/spa_directory_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final controller = SpaDirectoryController(
    repository: const LocalSpaRepository(),
    preferences: preferences,
  );
  await controller.loadSpas();

  runApp(JbSpaApp(controller: controller));
}
