import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/common/utils.dart';
import 'package:netflix_app/model/free_title.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/model/plan.dart';
import 'package:netflix_app/screens/movie_detail_screen.dart';
import 'package:netflix_app/services/free_catalog.dart';

void openMovieDetails(BuildContext context, Movie movie) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
  );
}

/// Network image from TMDB with a placeholder and a fallback for missing/broken images.
class TmdbImage extends StatelessWidget {
  final String? path;
  final String size;
  final BoxFit fit;
  final Widget fallback;

  /// Read out by screen readers, for pictures that stand in for a title.
  final String? label;

  const TmdbImage({
    super.key,
    required this.path,
    required this.fallback,
    this.size = "w500",
    this.fit = BoxFit.cover,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) return fallback;

    final image = CachedNetworkImage(
      imageUrl: posterUrl(p, size: size),
      fit: fit,
      placeholder: (_, __) => Container(color: AppColors.cardBg),
      errorWidget: (_, __, ___) => fallback,
    );
    if (label == null) return image;
    return Semantics(image: true, label: label, child: image);
  }
}

/// Poster tile (2:3) that opens the details screen when tapped.
class MovieCard extends StatelessWidget {
  final Movie movie;

  const MovieCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final free = FreeCatalog.find(movie);
    return GestureDetector(
      onTap: () => openMovieDetails(context, movie),
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              TmdbImage(
                path: movie.posterPath,
                label: free == null ? movie.title : null,
                fallback: _TitleFallback(title: movie.title),
              ),
              if (free != null) _FreeLabel(title: free),
            ],
          ),
        ),
      ),
    );
  }
}

/// Name strip for free films, whose pictures don't include the title, with a
/// tag on the ones that need Premium.
class _FreeLabel extends StatelessWidget {
  final FreeTitle title;

  const _FreeLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (title.minPlan == Plan.basic)
          const SizedBox.shrink()
        else
          Container(
            margin: const EdgeInsets.all(6),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              title.minPlan.label,
              style: const TextStyle(
                color: AppColors.onAccent,
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black87],
            ),
          ),
          child: Text(
            title.movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _TitleFallback extends StatelessWidget {
  final String title;

  const _TitleFallback({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardBg,
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: Text(
        title,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
    );
  }
}
