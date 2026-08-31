import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/overlay/overlay_entry_point.dart' hide overlayMain;
import 'core/theme/app_theme.dart';
import 'data/services/settings_service.dart';

/// Point d'entrée principal de l'application ScreenTranslator
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService.create();

  // Forcer l'orientation portrait pour la lecture de manga
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const ScreenTranslatorApp());
}

/// Point d'entrée de la fenêtre overlay système (appelé par flutter_overlay_window)
@pragma('vm:entry-point')
void overlayMain() {
  runApp(const OverlayApp());
}

class ScreenTranslatorApp extends StatelessWidget {
  const ScreenTranslatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: SettingsService.darkModeNotifier,
      builder: (_, darkMode, __) => MaterialApp(
        title: 'Manga Trad',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
        home: const HomeScreen(),
      ),
    );
  }
}
