# Manga Trad — Frontend Flutter

Application mobile Android de traduction automatique de mangas et webtoons en superposition.

## Prérequis

- Flutter SDK >= 3.0.0
- Android Studio / VS Code avec extension Flutter
- Appareil Android API 26+ (Android 8.0 minimum)
- Backend Node.js démarré (voir dossier `backend/`)

## Installation

```bash
# 1. Installer les dépendances
flutter pub get

# 2. Fournir la configuration sans modifier le code source
flutter run --dart-define=BACKEND_BASE_URL=https://serveur.example.com `
  --dart-define=APP_SECRET_KEY=votre_clé_secrète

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

| Permission                            | Utilité                                       |
| ------------------------------------- | --------------------------------------------- |
| `SYSTEM_ALERT_WINDOW`                 | Afficher l'overlay par-dessus les autres apps |
| `FOREGROUND_SERVICE_MEDIA_PROJECTION` | Capture d'écran                               |
| `POST_NOTIFICATIONS`                  | Notification service actif                    |
| `INTERNET`                            | Requêtes vers le backend                      |

## Configuration backend

`APP_SECRET_KEY` doit correspondre à celle du `.env` backend. L'URL peut être
changée ensuite dans les paramètres. Utiliser un certificat HTTPS reconnu en
production; `localhost` désigne le téléphone et non votre ordinateur.
