import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/datasources/preferences_local_storage.dart';
import 'data/repositories/opposite_repository_impl.dart';
import 'presentation/controllers/oppor_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await PreferencesLocalStorage.create();
  final repository = OppositeRepositoryImpl(storage);
  final controller = OpporController(repository: repository);
  await controller.initialize();

  runApp(OpporApp(controller: controller));
}
