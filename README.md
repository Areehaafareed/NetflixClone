# Nightreel

A streaming app built with Flutter: accounts, profiles, plans, full-length free
films, trailers and episode guides. Title data comes from
[The Movie Database (TMDB)](https://www.themoviedb.org/).

Nightreel is a demo project. It takes no payments, and it is not connected to
any streaming service.

## Features

- **Accounts**: sign up, sign in, stay signed in, and sign out
- **Plans**: Basic, Standard and Premium. The plan limits picture quality, the
  number of profiles, and which films can be watched
- **Profiles**: each one has its own Watch Later list and progress
- **Player**: full films and a short series, with skip, picture quality, next
  episode, and Continue Watching
- **Trailers**: any TMDB movie, show or episode that has one on YouTube
- **Title details**: seasons and episodes, cast, and similar titles
- **Home, Search and Hot News**: browse and search movies and TV shows

## Setup

1. Install Flutter 3.41 or newer.
2. Copy `lib/common/secrets.dart.example` to `lib/common/secrets.dart` and paste
   in your [TMDB API key](https://www.themoviedb.org/settings/api). Git ignores
   `secrets.dart`, so the key stays on your computer.
3. From the project folder, run:

   ```bash
   flutter pub get
   flutter run
   ```

The app is made for Android. The player and trailers have no Windows or Linux
support, and an iOS build needs its minimum iOS version raised for Firebase.

## Online accounts

Until Firebase is set up, accounts are kept on the phone only. To make them work
on every device:

1. In the [Firebase console](https://console.firebase.google.com/), create a
   project and add an Android app with the package name
   `com.example.netflix_app`.
2. In **Authentication**, turn on **Email/Password**.
3. In **Firestore Database**, create a database, then paste `firestore.rules`
   into its **Rules** tab and publish.
4. Put the values from the downloaded `google-services.json` into
   `lib/firebase_options.dart`:

   ```dart
   const FirebaseOptions? firebaseOptions = FirebaseOptions(
     apiKey: "...",            // api_key > current_key
     appId: "...",             // mobilesdk_app_id
     messagingSenderId: "...", // project_number
     projectId: "...",         // project_id
   );
   ```

The app writes the chosen plan itself, which is fine for a demo. Real payments
need a server that sets the plan after the payment succeeds.

## Project layout

```
lib/
  common/        private API key, addresses, formatting, theme
  model/         titles, details, plans, accounts, progress
  services/      TMDB client, accounts, session, lists, free film catalogue
  screens/       sign in, plans, profiles, home, search, details, players
  widgets/       cards, rows, episodes, buttons, loading/error views
test/            model, account and screen tests
firestore.rules  keeps each person's online data private to them
```

## Credits

- Title data and images: TMDB. This product uses the TMDB API but is not
  endorsed or certified by TMDB.
- Free films: [Blender Open Movies](https://studio.blender.org/films/) by the
  Blender Foundation, Creative Commons Attribution, streamed from
  [video.blender.org](https://video.blender.org/).
- Display font: Krona One, SIL Open Font License (`assets/fonts/OFL.txt`).
