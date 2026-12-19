# Film App

Application mobile Flutter de découverte de films : catalogue TMDB, comptes utilisateurs, favoris synchronisés, commentaires notés et mode hors ligne.

Projet d'examen, testé sur Android.

## Fonctionnalités

- **Catalogue** : films à l'affiche, populaires et à découvrir (API TMDB)
- **Recherche** : suggestions en direct dès la première lettre, résultats complets avec Entrée
- **Détails** : synopsis, genres, durée, note, réalisateur, distribution, films similaires
- **Bandes-annonces** lues dans l'application (YouTube)
- **Comptes** : inscription, connexion et réinitialisation du mot de passe (Firebase Auth)
- **Favoris** et **À regarder plus tard** synchronisés entre appareils (Firestore)
- **Commentaires** partagés avec note en étoiles et moyenne de la communauté
- **Hors ligne** : contenu et fiches consultés conservés, films sauvegardés, recherche filtrante
- **Thème** clair, sombre ou automatique, mémorisé
- **Navigation** par barre inférieure avec compteurs

## Technologies

| Domaine | Outils |
|---|---|
| Interface et état | Flutter (Material 3), Provider |
| Données distantes | API TMDB, Firebase Auth, Cloud Firestore |
| Stockage local | sqflite (cache et films sauvegardés), shared_preferences |
| Médias | youtube_player_iframe, cached_network_image |
| Réseau | http, connectivity_plus |

## Architecture

```
lib/
├── main.dart             # Providers, thèmes, routes, AuthGate
├── firebase_options.dart # Généré par flutterfire configure
├── models/               # Film, FilmDetails, Critique
├── services/             # ApiService (TMDB), CloudService (Firestore)
├── providers/            # Session, Film, Critique, Theme, DatabaseHelper
├── pages/                # Écrans (accueil, détails, favoris, connexion...)
└── widgets/              # Composants réutilisables (Affiche)
```

**Principe hors ligne** : le dernier contenu enregistré s'affiche immédiatement, puis il est actualisé si le réseau répond. Un bandeau signale le mode hors ligne.

| Disponible hors ligne | Nécessite internet |
|---|---|
| Accueil, films et fiches déjà consultés | Nouveaux films et nouvelles fiches |
| Favoris et À regarder plus tard | Connexion et inscription |
| Films sauvegardés, recherche locale | Bandes-annonces, catalogue complet |

## Installation

**Prérequis** : Flutter, JDK 17 ou 21, Android SDK, Node.js, compte Firebase, clé API TMDB.

1. Cloner le projet puis installer les dépendances :
   ```
   flutter pub get
   ```
2. **Clé TMDB** : la renseigner dans `lib/services/api_service.dart` (`apiKey`). Ne jamais publier une vraie clé : préférer `--dart-define` ou un fichier `.env` ignoré par Git.
3. **Firebase** :
   - Créer un projet, activer **Authentication → E-mail/Mot de passe** et **Firestore**
   - Publier les règles de sécurité ci-dessous
   - Configurer l'application :
     ```
     npm install -g firebase-tools
     firebase login
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```
4. Lancer :
   ```
   flutter run
   ```

## Règles Firestore

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
    match /films/{filmId}/commentaires/{id} {
      allow read: if request.auth != null;
      allow create: if request.auth != null
        && request.resource.data.uid == request.auth.uid
        && request.resource.data.note is int
        && request.resource.data.note >= 1 && request.resource.data.note <= 5
        && request.resource.data.contenu is string
        && request.resource.data.contenu.size() > 0
        && request.resource.data.contenu.size() <= 1000;
      allow delete: if request.auth != null && resource.data.uid == request.auth.uid;
      allow update: if false;
    }
  }
}
```

## Configuration Android requise

- Gradle 8.11.1, plugin Android 8.9.1, Kotlin 2.4 ou plus récent
- Java 17 (`compileOptions` et `kotlinOptions`), `compileSdk 36`, `minSdkVersion 23`
- Plugin `com.google.gms.google-services` activé

## Limites connues

- Les films « sauvegardés » sont des fiches stockées localement, pas des vidéos.
- La liste « Hors ligne » est propre à l'appareil, non liée au compte.
- Les bandes-annonces dépendent de YouTube et de l'autorisation d'intégration de chaque vidéo.

## Pistes d'évolution

Connexion Google, rappels de sortie par notification, recommandations selon les favoris, tests automatisés et intégration continue.

## Crédits

Données et images : [TMDB](https://www.themoviedb.org). Cette application utilise l'API TMDB mais n'est ni approuvée ni certifiée par TMDB.