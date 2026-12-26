import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/watch_progress.dart';
import 'package:netflix_app/services/free_catalog.dart';
import 'package:netflix_app/services/playback.dart';
import 'package:netflix_app/services/watch_progress_service.dart';
import 'package:netflix_app/widgets/movie_card.dart';
import 'package:netflix_app/widgets/movie_row.dart';

/// Films and series the profile has started, each with a progress bar.
class ContinueWatchingRow extends StatelessWidget {
  const ContinueWatchingRow({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<WatchProgress>>(
      valueListenable: WatchProgressService.instance.items,
      builder: (context, items, _) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RowTitle("Continue Watching"),
            SizedBox(
              height: 142,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) => _ProgressCard(item: items[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final WatchProgress item;

  const _ProgressCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final movie = item.movie;
    final free = FreeCatalog.find(movie);
    final label = free != null && free.isSeries
        ? "${movie.title}: ${free.episodes[item.episode].title}"
        : movie.title;

    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TmdbImage(
                    path: movie.backdropPath ?? movie.posterPath,
                    fallback: Container(color: AppColors.cardBg),
                  ),
                  Material(
                    color: Colors.black26,
                    child: InkWell(
                      onTap: () => playMovie(context, movie),
                      child: Icon(
                        Icons.play_circle_outline,
                        color: Colors.white,
                        size: 42,
                        semanticLabel: "Continue ${movie.title}",
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: LinearProgressIndicator(
                      value: item.fraction,
                      minHeight: 4,
                      backgroundColor: Colors.white30,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
              IconButton(
                tooltip: "Remove from Continue Watching",
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                icon: const Icon(Icons.close, color: AppColors.greyText),
                onPressed: () => WatchProgressService.instance.remove(movie),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
