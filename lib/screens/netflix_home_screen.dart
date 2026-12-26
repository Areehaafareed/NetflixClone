import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/screens/genre_results_screen.dart';
import 'package:netflix_app/services/api_services.dart';
import 'package:netflix_app/services/free_catalog.dart';
import 'package:netflix_app/services/my_list_service.dart';
import 'package:netflix_app/services/playback.dart';
import 'package:netflix_app/widgets/continue_watching_row.dart';
import 'package:netflix_app/widgets/movie_card.dart';
import 'package:netflix_app/widgets/movie_row.dart';
import 'package:netflix_app/widgets/my_list_button.dart';
import 'package:netflix_app/widgets/nightreel_logo.dart';
import 'package:netflix_app/widgets/status_views.dart';

class HomeData {
  final List<Movie> trending;
  final List<Movie> popular;
  final List<Movie> nowPlaying;
  final List<Movie> topRated;
  final List<Movie> upcoming;

  HomeData({
    required this.trending,
    required this.popular,
    required this.nowPlaying,
    required this.topRated,
    required this.upcoming,
  });
}

class NetflixHomeScreen extends StatefulWidget {
  const NetflixHomeScreen({super.key});

  @override
  State<NetflixHomeScreen> createState() => _NetflixHomeScreenState();
}

class _NetflixHomeScreenState extends State<NetflixHomeScreen>
    with AutomaticKeepAliveClientMixin {
  // Keeps this tab's state when the user switches to another tab.
  @override
  bool get wantKeepAlive => true;

  String _mediaType = "movie"; // "movie" or "tv"
  late Future<HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<HomeData> _load() async {
    final isTv = _mediaType == "tv";
    final results = await Future.wait<List<Movie>>([
      ApiServices.getTrending(_mediaType),
      ApiServices.getList(_mediaType, "popular"),
      ApiServices.getList(_mediaType, isTv ? "airing_today" : "now_playing"),
      ApiServices.getList(_mediaType, "top_rated"),
      ApiServices.getList(_mediaType, isTv ? "on_the_air" : "upcoming"),
    ]);
    return HomeData(
      trending: results[0],
      popular: results[1],
      nowPlaying: results[2],
      topRated: results[3],
      upcoming: results[4],
    );
  }

  void _setType(String type) {
    if (type == _mediaType) return;
    setState(() {
      _mediaType = type;
      _future = _load();
    });
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  void _showCategories() {
    final genresFuture = ApiServices.getGenres(_mediaType);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBg,
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.6,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Categories",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<Genre>>(
                    future: genresFuture,
                    builder: (ctx, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const LoadingView();
                      }
                      if (snapshot.hasError) {
                        return const ErrorView(
                          message: "Couldn't load categories.",
                        );
                      }
                      final genres = snapshot.data ?? const <Genre>[];
                      return ListView.builder(
                        itemCount: genres.length,
                        itemBuilder: (_, i) {
                          final genre = genres[i];
                          return ListTile(
                            title: Text(
                              genre.name,
                              style: const TextStyle(color: Colors.white),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: Colors.white54,
                            ),
                            onTap: () {
                              Navigator.pop(sheetContext);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GenreResultsScreen(
                                    genre: genre,
                                    mediaType: _mediaType,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            _header(),
            _chips(),
            FutureBuilder<HomeData>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const SizedBox(height: 420, child: LoadingView());
                }
                if (snapshot.hasError || snapshot.data == null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ..._ownRows(),
                      SizedBox(
                        height: 220,
                        child: ErrorView(
                          message:
                              "Couldn't load more titles. Check your connection and try again.",
                          onRetry: _retry,
                        ),
                      ),
                    ],
                  );
                }
                return _content(snapshot.data!);
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 8, 0),
      child: Row(
        children: [
          const NightreelWordmark(),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.search, size: 27, color: Colors.white),
            onPressed: () => DefaultTabController.of(context).animateTo(1),
          ),
        ],
      ),
    );
  }

  Widget _chips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Row(
        children: [
          _chip("TV Shows", _mediaType == "tv", () => _setType("tv")),
          const SizedBox(width: 8),
          _chip("Movies", _mediaType == "movie", () => _setType("movie")),
          const SizedBox(width: 8),
          _chip("Categories", false, _showCategories,
              trailing: Icons.keyboard_arrow_down),
        ],
      ),
    );
  }

  Widget _chip(
    String label,
    bool selected,
    VoidCallback onTap, {
    IconData? trailing,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.white : Colors.white38),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.black : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (trailing != null) Icon(trailing, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _content(HomeData data) {
    final isTv = _mediaType == "tv";
    final hero = data.trending.isNotEmpty ? data.trending.first : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hero != null) _hero(hero),
        ..._ownRows(),
        MovieRow(title: "Trending Now", movies: data.trending),
        MovieRow(title: "Popular", movies: data.popular),
        MovieRow(
          title: isTv ? "Airing Today" : "Now Playing",
          movies: data.nowPlaying,
        ),
        MovieRow(title: "Top Rated", movies: data.topRated),
        MovieRow(
          title: isTv ? "On the Air" : "Coming Soon",
          movies: data.upcoming,
        ),
      ],
    );
  }

  /// Rows that work even when TMDB can't be reached.
  List<Widget> _ownRows() => [
        const ContinueWatchingRow(),
        ValueListenableBuilder<List<Movie>>(
          valueListenable: MyListService.instance.items,
          builder: (context, items, __) =>
              MovieRow(title: "Watch Later", movies: items),
        ),
        MovieRow(title: "Watch in full, free", movies: FreeCatalog.movies),
      ];

  Widget _hero(Movie movie) {
    return SizedBox(
      height: 470,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TmdbImage(
            path: movie.backdropPath ?? movie.posterPath,
            size: "w780",
            fallback: Container(color: AppColors.cardBg),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xDD0A0D1C), AppColors.background],
                stops: [0.0, 0.8, 1.0],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  movie.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  movie.metaLine,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                // Wraps to a second line on narrow screens or with large text.
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                      onPressed: () => playMovie(context, movie),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text(
                        "Trailer",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.cardBg,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      onPressed: () => openMovieDetails(context, movie),
                      icon: const Icon(Icons.info_outline, color: Colors.white),
                      label: const Text(
                        "More Info",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    MyListButton(movie: movie),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
