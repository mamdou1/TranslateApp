/// Constantes globales de l'application ScreenTranslator
class AppConstants {
  AppConstants._();

  // ── Serveur backend ────────────────────────────────────────────────────────
  /// URL du backend Node.js — à modifier selon votre VPS
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: 'https://10.0.2.2:3000',
  );
  static const String translateEndpoint = '/api/translate';
  static const String healthEndpoint = '/health';

  /// Clé secrète partagée avec le backend (APP_SECRET_KEY dans .env)
  static const String appSecretKey = String.fromEnvironment(
    'APP_SECRET_KEY',
    defaultValue: '',
  );

  // ── OCR ────────────────────────────────────────────────────────────────────
  static const int ocrMinTextLength = 2; // Ignorer les détections < 2 chars
  static const double ocrMinConfidence = 0.6; // Confiance minimale ML Kit

  // ── Overlay ────────────────────────────────────────────────────────────────
  static const double overlayBubbleSize = 56.0;
  static const double overlayMinFontSize = 7.0;
  static const double overlayDefaultFontSize = 13.0;
  static const int overlayFontSizeStep = 1; // Réduction par palier (overflow)
  static const int scrollStopDelayMs = 4000; // Vérification périodique de la page

  // ── Réseau ─────────────────────────────────────────────────────────────────
  // LibreTranslate peut prendre plusieurs secondes sur la première traduction
  // d'une langue, notamment lorsque les modèles viennent d'être chargés.
  static const int requestTimeoutMs = 60000;
  static const int retryCount = 1;

  // ── Langues ────────────────────────────────────────────────────────────────
  static const String defaultSourceLang = 'en';
  static const String defaultTargetLang = 'fr';

  static const Map<String, String> sourceLanguages = {
    'auto': 'Détection automatique',
    'en': 'Anglais',
    'fr': 'Français',
    'es': 'Espagnol',
    'de': 'Allemand',
    'it': 'Italien',
    'pt': 'Portugais',
    'nl': 'Néerlandais',
    'tr': 'Turc',
    'pl': 'Polonais',
  };

  static const Map<String, String> targetLanguages = {
    'en': 'Anglais',
    'fr': 'Français',
    'es': 'Espagnol',
    'de': 'Allemand',
    'it': 'Italien',
    'pt': 'Portugais',
    'nl': 'Néerlandais',
    'tr': 'Turc',
    'pl': 'Polonais',
  };
}
