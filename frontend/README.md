# ScreenTranslator — Frontend Flutter

Application mobile Android de traduction automatique de Webtoons en superposition.

## Prérequis

- Flutter SDK >= 3.0.0
- Android Studio / VS Code avec extension Flutter
- Appareil Android API 26+ (Android 8.0 minimum)
- Backend Node.js démarré (voir dossier `backend/`)

## Installation

```bash
# 1. Installer les dépendances
flutter pub get

# 2. Placer votre URL de serveur dans lib/core/constants/app_constants.dart
#    static const String backendBaseUrl = 'https://VOTRE_VPS_IP:3000';
#    static const String appSecretKey   = 'votre_clé_secrète';

# 3. Lancer en mode debug
flutter run

# 4. Compiler l'APK de release
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

## Structure du projet

```
lib/
├── main.dart                          ← Point d'entrée app + overlay
├── core/
│   ├── constants/
│   │   ├── app_constants.dart         ← URLs, timeouts, tailles overlay
│   │   └── strings.dart               ← Toutes les chaînes UI
│   ├── theme/
│   │   └── app_theme.dart             ← Material Design 3, dark/light mode
│   └── utils/
│       ├── permission_helper.dart     ← Gestion permissions Android
│       └── text_overflow_handler.dart ← Calcul taille police / ellipse
├── data/
│   ├── models/
│   │   └── translation_block.dart     ← Modèles JSON (bloc OCR + réponse)
│   └── services/
│       ├── ocr_service.dart           ← Google ML Kit (on-device)
│       ├── translation_service.dart   ← HTTP vers backend Express
│       └── settings_service.dart      ← SharedPreferences
└── presentation/
    ├── screens/
    │   ├── home/home_screen.dart       ← Écran principal (toggle service)
    │   ├── overlay/overlay_entry_point.dart ← Fenêtre overlay système
    │   └── settings/settings_screen.dart    ← Paramètres utilisateur
    └── widgets/
        ├── overlay/
        │   ├── floating_bubble.dart   ← Bulle flottante (tap/long press)
        │   └── translation_layer.dart ← Calque blocs traduits positionnés
        └── common/
            ├── status_card.dart       ← Carte statut service
            └── permission_banner.dart ← Bandeau permission manquante
```

## Permissions Android requises

| Permission | Utilité |
|---|---|
| `SYSTEM_ALERT_WINDOW` | Afficher l'overlay par-dessus les autres apps |
| `FOREGROUND_SERVICE_MEDIA_PROJECTION` | Capture d'écran |
| `POST_NOTIFICATIONS` | Notification service actif |
| `INTERNET` | Requêtes vers le backend |

## Configuration backend

Modifier `lib/core/constants/app_constants.dart` :

```dart
static const String backendBaseUrl = 'https://TON_SERVEUR:3000';
static const String appSecretKey   = 'ta_clé_APP_SECRET_KEY_du_.env';
```

Ces deux valeurs doivent correspondre exactement à celles du fichier `.env` du backend.
