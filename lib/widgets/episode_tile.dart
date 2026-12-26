import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/widgets/movie_card.dart';

/// One episode: picture, number, title, length and what it is about.
class EpisodeTile extends StatelessWidget {
  final int number;
  final String title;
  final String? image;
  final String? length;
  final String overview;
  final VoidCallback onTap;

  const EpisodeTile({
    super.key,
    required this.number,
    required this.title,
    required this.image,
    required this.length,
    required this.onTap,
    this.overview = "",
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 128,
                    height: 72,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        TmdbImage(
                          path: image,
                          size: "w300",
                          fallback: Container(color: AppColors.cardBg),
                        ),
                        const Icon(
                          Icons.play_circle_outline,
                          color: Colors.white,
                          size: 32,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$number. $title",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (length != null)
                        Text(
                          length!,
                          style: const TextStyle(color: AppColors.greyText),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (overview.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                overview,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.greyText, height: 1.35),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
