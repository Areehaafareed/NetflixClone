import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/title_details.dart';
import 'package:netflix_app/widgets/movie_card.dart';
import 'package:netflix_app/widgets/movie_row.dart';

/// Main actors with their photos. Renders nothing when [cast] is empty.
class CastRow extends StatelessWidget {
  final List<CastMember> cast;

  const CastRow({super.key, required this.cast});

  @override
  Widget build(BuildContext context) {
    if (cast.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RowTitle("Cast"),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final person in cast)
                SizedBox(
                  width: 92,
                  child: Column(
                    children: [
                      ClipOval(
                        child: SizedBox.square(
                          dimension: 68,
                          child: TmdbImage(
                            path: person.photoPath,
                            size: "w185",
                            fallback: const ColoredBox(
                              color: AppColors.cardBg,
                              child: Icon(Icons.person, color: Colors.white38),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _text(person.name, Colors.white),
                      _text(person.character, AppColors.greyText),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _text(String text, Color color) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(color: color, fontSize: 12),
        ),
      );
}
