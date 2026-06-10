/// Toutes les chaînes de texte UI de l'application
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'ScreenTranslator';
  static const String appTagline = 'Traduisez vos webtoons en temps réel';

  // Écran d'accueil
  static const String homeTitle = 'ScreenTranslator';
  static const String serviceActivate = 'Activer la traduction';
  static const String serviceDeactivate = 'Désactiver la traduction';
  static const String serviceRunning = 'Service actif';
  static const String serviceStopped = 'Service arrêté';
  static const String settingsTitle = 'Paramètres';

  // Overlay
  static const String overlayNoText = 'Aucun texte détecté';
  static const String overlayTranslating = 'Traduction…';
  static const String overlayError = 'Erreur de traduction';
  static const String overlayNetworkError = 'Réseau indisponible';

  // Permissions
  static const String permissionOverlayTitle = 'Permission requise';
  static const String permissionOverlayBody =
      'ScreenTranslator doit afficher une superposition '
      'sur les autres applications.';
  static const String permissionMediaTitle = 'Capture d\'écran';
  static const String permissionMediaBody =
      'Pour traduire le contenu, l\'application doit '
      'pouvoir capturer votre écran.';
  static const String permissionGrant = 'Autoriser';
  static const String permissionDeny = 'Plus tard';

  // Settings
  static const String settingsServer = 'Serveur backend';
  static const String settingsServerUrl = 'URL du serveur';
  static const String settingsSourceLang = 'Langue source';
  static const String settingsTargetLang = 'Langue cible';
  static const String settingsAutoScroll = 'Traduction automatique au défilement';
  static const String settingsDarkMode = 'Mode sombre';
  static const String settingsSave = 'Enregistrer';
}
