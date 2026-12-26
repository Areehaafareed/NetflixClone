import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/services/api_services.dart';
import 'package:netflix_app/widgets/movie_card.dart';
import 'package:netflix_app/widgets/my_list_button.dart';
import 'package:netflix_app/widgets/status_views.dart';

/// "Hot News" tab: upcoming movies (or TV shows currently on the air) as feature tiles.
class HotNewsScreen extends StatefulWidget {
  const HotNewsScreen({super.key});

  @override
  State<HotNewsScreen> createState() => _HotNewsScreenState();
}

class _HotNewsScreenState extends State<HotNewsScreen>
    with AutomaticKeepAliveClientMixin {
  // Keeps this tab's state when the user switches to another tab.
  @override
  bool get wantKeepAlive => true;

  String _mediaType = "movie";
  late Future<List<Movie>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Movie>> _load() => ApiServices.getList(
        _mediaType,
        _mediaType == "tv" ? "on_the_air" : "upcoming",
      );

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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(15, 12, 15, 10),
              child: Text(
                "Hot News",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: "movie", label: Text("Movies")),
                  ButtonSegment(value: "tv", label: Text("TV Shows")),
                ],
                selected: {_mediaType},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => _setType(selection.first),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Movie>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LoadingView();
                  }
                  if (snapshot.hasError) {
                    return ErrorView(
                      message: "Couldn't load news. Check your connection.",
                      onRetry: _retry,
                    );
                  }
                  final movies = snapshot.data ?? const <Movie>[];
                  if (movies.isEmpty) {
                    return const EmptyView(
                      icon: Icons.newspaper,
                      message: "Nothing new to show right now.",
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                    itemCount: movies.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 22),
                    itemBuilder: (context, i) => _NewsTile(movie: movies[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsTile extends StatelessWidget {
  final Movie movie;

  const _NewsTile({required this.movie});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openMovieDetails(context, movie),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: TmdbImage(
                path: movie.backdropPath ?? movie.posterPath,
                size: "w780",
                fallback: Container(color: AppColors.cardBg),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          // The button moves to its own line when both don't fit.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  movie.dateLine(DateTime.now()),
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                MyListButton(movie: movie),
              ],
            ),
          ),
          Text(
            movie.overview,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.greyText, height: 1.35),
          ),
        ],
      ),
    );
  }
}
