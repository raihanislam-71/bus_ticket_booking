import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/app_settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsService = AppSettingsService();
  final initialThemeMode = await settingsService.getThemeMode();
  final initialLocale = await settingsService.getLocale();

  runApp(
    BusTicketApp(
      initialThemeMode: initialThemeMode,
      initialLocale: initialLocale,
    ),
  );
}
