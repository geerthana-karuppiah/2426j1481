import 'package:material_ui/material_ui.dart';

import 'providers/app_state_controller.dart';
import 'school_safe_app.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  StorageService? storage;
  try {
    storage = await StorageService.create();
  } catch (_) {
    storage = null;
  }

  final controller = AppStateController(storage: storage);
  await controller.hydrate();

  runApp(SchoolSafeApp(controller: controller));
}
