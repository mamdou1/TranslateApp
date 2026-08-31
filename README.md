# Manga Trad

![Icône Manga Trad](frontend/assets/images/manga_trad_icon.png)

Manga Trad est une application Flutter principalement destinée à Android. Elle
capture, avec l'autorisation explicite de l'utilisateur, le contenu visible dans
une application de manga ou de webtoon, reconnaît localement le texte avec
Google ML Kit, le traduit avec LibreTranslate et affiche le résultat directement
au-dessus des bulles d'origine.

Le dépôt contient deux applications :

- `frontend/` : application Flutter et intégration Android native ;
- `backend/` : API Node.js/Express protégée qui communique avec LibreTranslate.

## Fonctionnalités

- Bulle flottante déplaçable au-dessus des autres applications Android.
- Capture d'écran avec l'API Android MediaProjection.
- OCR local : la capture complète n'est jamais envoyée au backend.
- Traduction anglais → français avec LibreTranslate.
- Positionnement des traductions à partir des coordonnées OCR.
- Ajustement automatique de la police entre 5 et 18 sp.
- Calques non tactiles qui laissent défiler le manga.
- Bouton `×` en haut à droite pour effacer immédiatement les traductions.
- Fallback visuel et message d'erreur en cas de problème réseau.
- Mode sombre, URL de serveur configurable et actualisation automatique.
- Cache des traductions, concurrence limitée et nouvelles tentatives réseau.
- Validation, limitation de débit, authentification et journaux côté backend.

## Fonctionnement

```text
Appui sur la bulle
       │
       ▼
MediaProjection Android ──► PNG temporaire dans le cache privé
       │
       ▼
Google ML Kit OCR ──► texte + coordonnées des paragraphes
       │
       ▼
API Manga Trad (Node.js, port 3000)
       │
       ▼
LibreTranslate (port 5000)
       │
       ▼
Fenêtres Android non tactiles positionnées sur les bulles
```

Le fichier temporaire est supprimé dans un bloc `finally`, y compris après une
erreur. Les anciens fichiers résiduels sont nettoyés au démarrage du service.

## Prérequis

- Flutter stable avec Dart 3.
- Android SDK et un appareil Android API 26 ou supérieur.
- Node.js 18 ou supérieur.
- Docker Desktop, ou une installation accessible de LibreTranslate.
- Téléphone autorisé pour le débogage USB.

Vérifier l'environnement :

```powershell
flutter doctor -v
node --version
docker --version
```

## Installation

### 1. Installer les dépendances

```powershell
cd backend
npm install

cd ..\frontend
flutter pub get
```

### 2. Créer le fichier d'environnement

Depuis la racine du dépôt :

```powershell
Copy-Item backend\.env.example backend\.env

$bytes = New-Object byte[] 32
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($bytes)
$rng.Dispose()
$secret = [Convert]::ToBase64String($bytes)

(Get-Content backend\.env).Replace(
  "replace-with-at-least-32-random-characters",
  $secret
) | Set-Content backend\.env
```

Configuration disponible dans `backend/.env` :

| Variable | Rôle | Exemple |
|---|---|---|
| `PORT` | Port de l'API Node.js | `3000` |
| `APP_SECRET_KEY` | Secret partagé avec l'application | valeur aléatoire |
| `LIBRETRANSLATE_URL` | Adresse interne de LibreTranslate | `http://127.0.0.1:5000` |
| `LIBRETRANSLATE_API_KEY` | Clé LibreTranslate si nécessaire | vide en local |
| `DEFAULT_SOURCE_LANG` | Langue source | `en` |
| `DEFAULT_TARGET_LANG` | Langue cible | `fr` |
| `TRANSLATION_CONCURRENCY` | Nombre maximal de traductions parallèles | `5` |
| `TRANSLATION_CACHE_SIZE` | Nombre d'entrées gardées en mémoire | `500` |
| `CORS_ORIGIN` | Origine web autorisée | `false` pour mobile uniquement |

Le fichier `.env` est ignoré par Git. Il ne doit jamais être envoyé, publié ou
copié dans une capture d'écran.

### 3. Démarrer LibreTranslate

Lancer Docker Desktop, puis :

```powershell
docker run --rm -it -p 5000:5000 libretranslate/libretranslate
```

Vérifier le service :

```powershell
Invoke-RestMethod http://127.0.0.1:5000/languages
```

### 4. Démarrer le backend

Le backend doit être démarré après la création ou la modification du `.env` :

```powershell
cd backend
npm start
```

Dans un autre terminal :

```powershell
Invoke-RestMethod http://127.0.0.1:3000/health
```

La réponse doit indiquer `server: ok` et `libretranslate: ok`.

### 5. Relier le téléphone au backend

La méthode recommandée en développement est un tunnel USB ADB :

```powershell
& "C:\Android\Sdk\platform-tools\adb.exe" reverse tcp:3000 tcp:3000
```

Le téléphone peut alors joindre le backend avec `http://127.0.0.1:3000`. Le
tunnel doit être recréé après certaines déconnexions ou certains redémarrages.

Pour un test par Wi-Fi, utiliser l'adresse IPv4 du PC et autoriser le port 3000
dans le pare-feu Windows. `127.0.0.1` sans tunnel désigne le téléphone lui-même.

### 6. Lancer Manga Trad

Depuis `frontend/` :

```powershell
$secretLine = Get-Content ..\backend\.env |
  Where-Object { $_ -like "APP_SECRET_KEY=*" }
$secret = $secretLine.Substring("APP_SECRET_KEY=".Length)

flutter run `
  --dart-define="BACKEND_BASE_URL=http://127.0.0.1:3000" `
  --dart-define="APP_SECRET_KEY=$secret"
```

HTTP est autorisé uniquement dans la variante Android `debug`. Une version de
production exige HTTPS avec un certificat reconnu.

## Utilisation

1. Ouvrir Manga Trad.
2. Appuyer sur **Activer la traduction**.
3. Autoriser l'affichage au-dessus des autres applications.
4. Accepter la demande Android de capture d'écran.
5. Ouvrir le manga ou webtoon.
6. Toucher la bulle flottante pour traduire la page visible.
7. Toucher le bouton `×` en haut à droite pour retirer les traductions.
8. Faire un appui long sur la bulle pour effacer ou fermer le service.

États de la bulle :

| Couleur/icône | Signification |
|---|---|
| Bleu, traduction | Prête |
| Orange, sablier | Capture/OCR/traduction en cours |
| Vert, coche | Traduction affichée |
| Rouge, avertissement | Erreur réseau, serveur ou authentification |
| Texte | Aucun texte reconnu |

## Paramètres

- **URL du serveur** : adresse de l'API Node.js, jamais le port 5000 de
  LibreTranslate directement.
- **Langue source/cible** : détection automatique en source, puis anglais,
  français, espagnol, allemand, italien, portugais, néerlandais, turc et
  polonais selon le sens choisi.
- **Actualisation automatique** : vérifie périodiquement la page et ignore les
  captures inchangées.
- **Mode sombre** : appliqué immédiatement à l'application principale.

## Architecture du dépôt

```text
TranslateApp/
├── README.md
├── backend/
│   ├── config/          # constantes et journalisation
│   ├── controllers/     # orchestration des traductions
│   ├── middleware/      # auth, validation, rate limit, erreurs
│   ├── routes/          # /health et /api/translate
│   ├── services/        # client LibreTranslate + cache
│   ├── test/            # tests Node.js
│   ├── utils/           # nettoyage OCR et retry
│   ├── .env.example
│   └── server.js
└── frontend/
    ├── assets/images/manga_trad_icon.png
    ├── android/app/src/main/java/com/screentranslator/
    │   ├── MainActivity.kt
    │   └── ScreenCaptureService.kt
    ├── lib/
    │   ├── core/        # thème, constantes, permissions
    │   ├── data/        # modèles, OCR, HTTP, paramètres, capture
    │   └── presentation/# accueil, réglages et bulle overlay
    └── test/            # tests Flutter
```

Les noms techniques historiques (`screentranslator`, package Android et classes
internes) sont volontairement conservés pour éviter une rupture de migration.
Le nom présenté à l'utilisateur est **Manga Trad**.

## API backend

### `GET /health`

Retourne l'état du serveur et de LibreTranslate.

### `POST /api/translate`

En-têtes :

```http
Content-Type: application/json
Authorization: Bearer <APP_SECRET_KEY>
```

Exemple de requête :

```json
{
  "source": "en",
  "target": "fr",
  "blocks": [
    {
      "id": "block_001",
      "text": "Hello, how are you?",
      "bbox": { "x": 40, "y": 120, "width": 220, "height": 70 }
    }
  ]
}
```

Le backend valide les textes, identifiants et coordonnées, nettoie les artefacts
OCR, traduit avec une concurrence limitée et conserve l'ordre des blocs.

## Tests et qualité

```powershell
cd frontend
flutter analyze
flutter test

cd ..\backend
npm test
```

Générer un APK debug :

```powershell
cd frontend
flutter build apk --debug `
  --dart-define="BACKEND_BASE_URL=http://127.0.0.1:3000" `
  --dart-define="APP_SECRET_KEY=$secret"
```

## Régénérer les icônes

Le master est `frontend/assets/images/manga_trad_icon.png`.

```powershell
cd frontend
dart run flutter_launcher_icons
```

La commande met à jour les icônes Android, iOS, Web, Windows et macOS.

## Dépannage

### La bulle devient rouge

- Vérifier `/health`.
- Vérifier que Node et LibreTranslate sont démarrés.
- Redémarrer Node après toute modification de `.env`.
- Vérifier que la clé fournie à Flutter correspond exactement au `.env`.
- Recréer `adb reverse tcp:3000 tcp:3000`.
- Ne pas utiliser le port 5000 comme `BACKEND_BASE_URL`.

### `adb` n'est pas reconnu

```powershell
& "C:\Android\Sdk\platform-tools\adb.exe" devices
```

### Le texte n'est pas détecté

- Vérifier que le texte est latin et suffisamment net.
- Agrandir la page avant la capture.
- Certaines polices décoratives de manga restent difficiles pour l'OCR.

### La capture est noire

Les applications utilisant Android `FLAG_SECURE` interdisent volontairement la
capture. Manga Trad ne contourne pas cette protection.

### Les traductions sont mal alignées

Le placement dépend des coordonnées OCR et des dimensions de la capture. Les
barres système, rotations ou interfaces atypiques peuvent nécessiter un nouvel
appui après stabilisation de l'écran.

## Sécurité et production

- Utiliser HTTPS et interdire le trafic HTTP en release.
- Ne jamais signer une release avec la clé Android debug.
- Ne jamais committer `.env` ni une clé réelle.
- Une clé compilée dans un APK peut être extraite : pour une diffusion publique,
  préférer des comptes utilisateurs et des jetons courts.
- Restreindre les ports 3000 et 5000 au réseau nécessaire.
- Placer Node derrière un reverse proxy, superviser les processus et surveiller
  les réponses 401, 403, 429 et 5xx.
- Respecter les conditions d'utilisation et les droits d'auteur des contenus
  traduits.

## Limites actuelles

- Expérience principale optimisée pour Android.
- Reconnaissance OCR configurée pour l'alphabet latin.
- Langues proposées dans l'interface : anglais vers français.
- La qualité dépend fortement de la police, du contraste et de la mise en page.
- Une traduction française peut nécessiter une police très petite dans une bulle
  étroite, malgré l'auto-dimensionnement.

## Identité visuelle

Nom public : **Manga Trad**.

L'icône du projet est dérivée du visuel fourni pour l'application : livre/manga,
bulles de dialogue, flèche de traduction et téléphone sur fond bleu. Vérifier
les droits d'utilisation de l'image avant toute publication commerciale.
