# netflix_app

A Netflix-style movie and TV browser built with Flutter. Titles, posters and
ratings come from [The Movie Database (TMDB)](https://www.themoviedb.org/).

## Features

- Animated splash screen (Lottie)
- **Home**: hero banner, Movies / TV Shows toggle, Categories (genre picker),
  and rows for My List, Trending, Popular, Now Playing / Airing Today,
  Top Rated, and Coming Soon / On the Air
- **Title details**: poster, rating, year, overview, and My List toggle
- **Search**: movies and TV shows, with debounced live search
- **Hot News**: upcoming movies or TV shows that are on the air
- **My List**: saved locally with SharedPreferences, so it survives restarts

Playback is not included. TMDB only provides metadata, not video streams, so
the Play buttons show a notice.

## Setup

1. Install Flutter (3.24 or newer; the project uses Dart SDK `^3.9.2`).
2. From the project folder, run:

   ```bash
   flutter pub get
   flutter run
   ```

3. The TMDB API key is in `lib/common/utils.dart`. For anything beyond a
   personal project, move it out of source control (for example, pass it with
   `--dart-define` and read it with `String.fromEnvironment`).

## Project layout

```
lib/
  common/        constants (API key, base URL, image helper), theme
  model/         Movie / MovieResponse models
  services/      TMDB API client, My List storage
  screens/       splash, navbar, home, search, hot news, details, genre results
  widgets/       poster card, rows, grid, buttons, loading/error views
test/            model unit tests
```
