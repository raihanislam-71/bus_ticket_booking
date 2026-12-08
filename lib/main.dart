import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/app_settings_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final uid = FirebaseAuth.instance.currentUser?.uid;
  final settingsService = AppSettingsService();
  final initialThemeMode = await settingsService.getThemeMode(uid: uid);
  final initialLocale = await settingsService.getLocale(uid: uid);

  runApp(
    BusTicketApp(
      initialThemeMode: initialThemeMode,
      initialLocale: initialLocale,
    ),
  );
}
