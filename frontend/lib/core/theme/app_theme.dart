import 'package:flutter/material.dart';

/// Thème Material Design 3 — ScreenTranslator
/// Mode clair et mode sombre (Dark Mode natif obligatoire, cf. CDC §4.2)
class AppTheme {
  AppTheme._();

  static const Color _primaryColor = Color(0xFF2563EB);
  static const Color _secondaryColor = Color(0xFF1A2238);
  static const Color _accentColor = Color(0xFF3B82F6);
  static const Color _errorColor = Color(0xFFDC2626);
  static const Color _warningColor = Color(0xFFEA580C);

  // ── Mode clair ─────────────────────────────────────────────────────────────
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: _secondaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryColor,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.selected) ? _primaryColor : Colors.grey,
          ),
        ),
        extensions: const [AppColors.light],
      );

  // ── Mode sombre (prioritaire pour lecteurs manga) ──────────────────────────
  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A2238),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _accentColor,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E293B),
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        extensions: const [AppColors.dark],
      );
}

/// Extension de couleurs personnalisées accessibles via Theme.of(context)
class AppColors extends ThemeExtension<AppColors> {
  final Color overlayBackground;
  final Color overlayText;
  final Color bubbleActive;
  final Color bubbleIdle;
  final Color statusOk;
  final Color statusError;

  const AppColors({
    required this.overlayBackground,
    required this.overlayText,
    required this.bubbleActive,
    required this.bubbleIdle,
    required this.statusOk,
    required this.statusError,
  });

  static const light = AppColors(
    overlayBackground: Color(0xFFFFFFFF),
    overlayText: Color(0xFF1E293B),
    bubbleActive: Color(0xFF2563EB),
    bubbleIdle: Color(0xFF64748B),
    statusOk: Color(0xFF16A34A),
    statusError: Color(0xFFDC2626),
  );

  static const dark = AppColors(
    overlayBackground: Color(0xFF1E293B),
    overlayText: Color(0xFFF1F5F9),
    bubbleActive: Color(0xFF3B82F6),
    bubbleIdle: Color(0xFF475569),
    statusOk: Color(0xFF22C55E),
    statusError: Color(0xFFEF4444),
  );

  @override
  AppColors copyWith({
    Color? overlayBackground,
    Color? overlayText,
    Color? bubbleActive,
    Color? bubbleIdle,
    Color? statusOk,
    Color? statusError,
  }) =>
      AppColors(
        overlayBackground: overlayBackground ?? this.overlayBackground,
        overlayText: overlayText ?? this.overlayText,
        bubbleActive: bubbleActive ?? this.bubbleActive,
        bubbleIdle: bubbleIdle ?? this.bubbleIdle,
        statusOk: statusOk ?? this.statusOk,
        statusError: statusError ?? this.statusError,
      );

  @override
  AppColors lerp(AppColors? other, double t) => this;
}
