import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/common/utils.dart';
import 'package:netflix_app/model/free_title.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/model/title_details.dart';
import 'package:netflix_app/model/watch_progress.dart';
import 'package:netflix_app/services/api_services.dart';
import 'package:netflix_app/services/free_catalog.dart';
import 'package:netflix_app/services/playback.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/services/watch_progress_service.dart';
import 'package:netflix_app/widgets/cast_row.dart';
import 'package:netflix_app/widgets/episode_tile.dart';
import 'package:netflix_app/widgets/movie_card.dart';
import 'package:netflix_app/widgets/movie_row.dart';
import 'package:netflix_app/widgets/my_list_button.dart';
import 'package:netflix_app/widgets/season_episodes.dart';
import 'package:netflix_app/widgets/status_views.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late final FreeTitle? _free = FreeCatalog.find(widget.movie);

  /// Null for free titles, which don't need anything from TMDB.
  late Future<TitleDetails>? _details = _free == null ? _load() : null;

  Movie get _movie => widget.movie;

  Future<TitleDetails> _load() => ApiServices.getDetails(_movie);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // The page scrolls behind the button, so it needs its own backdrop.
        leading: Padding(
          padding: const EdgeInsets.all(6),
          child: IconButton(
            tooltip: "Back",
            style: IconButton.styleFrom(backgroundColor: Colors.black54),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
      ),
      body: FutureBuilder<TitleDetails>(
        future: _details,
        builder: (context, snapshot) {
          final details = snapshot.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              _picture(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _summary(details),
              ),
              if (_free != null)
                ..._freeSections(_free)
              else if (snapshot.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: ErrorView(
                    message: "Couldn't load the rest of this page.",
                    onRetry: () => setState(() => _details = _load()),
                  ),
                )
              else if (details == null)
                const SizedBox(height: 140, child: LoadingView())
              else
                ..._tmdbSections(details),
            ],
          );
        },
      ),
    );
  }

  Widget _picture() {
    return SizedBox(
      height: 280,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TmdbImage(
            path: _movie.backdropPath ?? _movie.posterPath,
            size: "w780",
            fallback: Container(color: AppColors.cardBg),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, AppColors.background],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summary(TitleDetails? details) {
    final facts = _free != null
        ? _free.isSeries
            ? "${_free.episodes.length} episodes"
            : formatMinutes((_free.episodes.first.duration.inSeconds / 60)
                .round())
        : details?.factsLine ?? "";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _movie.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(_movie.metaLine, style: const TextStyle(color: Colors.white70)),
        if (facts.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(facts, style: const TextStyle(color: AppColors.greyText)),
        ],
        const SizedBox(height: 16),
        _playButton(details),
        const SizedBox(height: 8),
        MyListButton(movie: _movie),
        const SizedBox(height: 8),
        Text(
          _movie.overview.isEmpty
              ? "No description available."
              : _movie.overview,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _playButton(TitleDetails? details) {
    final free = _free;
    if (free == null) {
      final noTrailer = details != null && details.trailerId == null;
      return _wideButton(
        icon: Icons.play_arrow,
        label: noTrailer ? "No trailer yet" : "Play trailer",
        onPressed: noTrailer ? null : () => playMovie(context, _movie),
      );
    }
    // Rebuilds after a plan change and after watching.
    return ListenableBuilder(
      listenable: Listenable.merge([
        Session.instance,
        WatchProgressService.instance.items,
      ]),
      builder: (context, _) {
        if (!Session.instance.plan.includes(free.minPlan)) {
          return _wideButton(
            icon: Icons.lock,
            label: "Get ${free.minPlan.label} to watch",
            onPressed: () => showPlanNeeded(context, free),
          );
        }
        final WatchProgress? saved =
            WatchProgressService.instance.find(_movie);
        final verb = saved == null ? "Play" : "Continue";
        return _wideButton(
          icon: Icons.play_arrow,
          label: free.isSeries
              ? "$verb episode ${(saved?.episode ?? 0) + 1}"
              : verb,
          onPressed: () => playMovie(context, _movie),
        );
      },
    );
  }

  Widget _wideButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) =>
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
        ),
      );

  List<Widget> _freeSections(FreeTitle free) => [
        if (free.isSeries) ...[
          const RowTitle("Episodes"),
          for (final (i, episode) in free.episodes.indexed)
            EpisodeTile(
              number: i + 1,
              title: episode.title,
              image: episode.image,
              length: formatClock(episode.duration),
              onTap: () => playFree(context, free, i),
            ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: Text(
            free.credit,
            style: const TextStyle(color: AppColors.greyText, fontSize: 12.5),
          ),
        ),
        MovieRow(
          title: "More free films",
          movies: FreeCatalog.movies.where((m) => m.id != _movie.id).toList(),
        ),
      ];

  List<Widget> _tmdbSections(TitleDetails details) => [
        if (_movie.isTv && details.seasons.isNotEmpty)
          SeasonEpisodes(
            show: _movie,
            seasons: details.seasons,
            showTrailerId: details.trailerId,
          ),
        CastRow(cast: details.cast),
        MovieRow(title: "More like this", movies: details.similar),
      ];
}
