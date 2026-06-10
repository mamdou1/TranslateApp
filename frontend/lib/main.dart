import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/overlay/overlay_entry_point.dart';
import 'core/theme/app_theme.dart';

/// Point d'entrée principal de l'application ScreenTranslator
void main() {
  WidgetsFlutterBinding.ensureInitialized();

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
    return MaterialApp(
      title: 'ScreenTranslator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Dark mode par défaut (CDC §4.2)
      home: const HomeScreen(),
    );
  }
}
