/// Constantes globales de l'application ScreenTranslator
class AppConstants {
  AppConstants._();

  // ── Serveur backend ────────────────────────────────────────────────────────
  /// URL du backend Node.js — à modifier selon votre VPS
  static const String backendBaseUrl = 'https://localhost:3000';
  static const String translateEndpoint = '/api/translate';
  static const String healthEndpoint = '/health';

  /// Clé secrète partagée avec le backend (APP_SECRET_KEY dans .env)
  static const String appSecretKey = 'change_this_to_a_random_secret_key';

  // ── OCR ────────────────────────────────────────────────────────────────────
  static const int ocrMinTextLength = 2; // Ignorer les détections < 2 chars
  static const double ocrMinConfidence = 0.6; // Confiance minimale ML Kit

  // ── Overlay ────────────────────────────────────────────────────────────────
  static const double overlayBubbleSize = 56.0;
  static const double overlayMinFontSize = 7.0;
  static const double overlayDefaultFontSize = 13.0;
  static const int overlayFontSizeStep = 1; // Réduction par palier (overflow)
  static const int scrollStopDelayMs = 1500; // Délai défilement auto (ms)

  // ── Réseau ─────────────────────────────────────────────────────────────────
  static const int requestTimeoutMs = 5000;
  static const int retryCount = 1;

  // ── Langues ────────────────────────────────────────────────────────────────
  static const String defaultSourceLang = 'en';
  static const String defaultTargetLang = 'fr';
}
