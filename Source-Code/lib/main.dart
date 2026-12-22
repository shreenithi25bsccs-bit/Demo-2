import 'package:material_ui/material_ui.dart';

import 'app/hobby_hunt_app.dart';
import 'data/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorage.create();
  runApp(HobbyHuntApp(storage: storage));
}
