import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/common/utils.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/screens/movie_detail_screen.dart';

void openMovieDetails(BuildContext context, Movie movie) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
  );
}

void showPlaybackNotice(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Playback isn't available in this app. Showing title info only."),
    ),
  );
}

/// Network image from TMDB with a placeholder and a fallback for missing/broken images.
class TmdbImage extends StatelessWidget {
  final String? path;
  final String size;
  final BoxFit fit;
  final Widget fallback;

  const TmdbImage({
    super.key,
    required this.path,
    required this.fallback,
    this.size = "w500",
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) return fallback;

    return CachedNetworkImage(
      imageUrl: posterUrl(p, size: size),
      fit: fit,
      placeholder: (_, __) => Container(color: AppColors.cardBg),
      errorWidget: (_, __, ___) => fallback,
    );
  }
}

/// Poster tile (2:3) that opens the details screen when tapped.
class MovieCard extends StatelessWidget {
  final Movie movie;

  const MovieCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openMovieDetails(context, movie),
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: TmdbImage(
            path: movie.posterPath,
            fallback: _TitleFallback(title: movie.title),
          ),
        ),
      ),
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
