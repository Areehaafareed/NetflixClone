import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/common/utils.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/model/title_details.dart';
import 'package:netflix_app/services/api_services.dart';
import 'package:netflix_app/services/playback.dart';
import 'package:netflix_app/widgets/episode_tile.dart';
import 'package:netflix_app/widgets/status_views.dart';

/// Season picker and episode list for a TMDB show. Episodes play a clip or
/// trailer, because the real episodes need a licence.
class SeasonEpisodes extends StatefulWidget {
  final Movie show;
  final List<Season> seasons;

  /// Used when an episode and its season have no video of their own.
  final String? showTrailerId;

  const SeasonEpisodes({
    super.key,
    required this.show,
    required this.seasons,
    required this.showTrailerId,
  });

  @override
  State<SeasonEpisodes> createState() => _SeasonEpisodesState();
}

class _SeasonEpisodesState extends State<SeasonEpisodes> {
  late Season _season = widget.seasons.first;
  late Future<List<Episode>> _episodes = _load();

  Future<List<Episode>> _load() =>
      ApiServices.getEpisodes(widget.show.id, _season.number);

  void _pick(Season? season) {
    if (season == null || season == _season) return;
    setState(() {
      _season = season;
      _episodes = _load();
    });
  }

  void _play(Episode episode) => playTrailer(
        context,
        "${widget.show.title}: ${episode.title}",
        () async =>
            await ApiServices.getEpisodeTrailer(widget.show.id, episode) ??
            widget.showTrailerId,
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          // As wide as the longest name, but never wider than the page.
          child: IntrinsicWidth(
            child: DropdownButton<Season>(
              value: _season,
              onChanged: _pick,
              isExpanded: true,
              dropdownColor: AppColors.cardBg,
              underline: const SizedBox.shrink(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              items: [
                for (final season in widget.seasons)
                  DropdownMenuItem(
                    value: season,
                    child: Text(
                      season.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Text(
            "Episodes play a clip or trailer.",
            style: TextStyle(color: AppColors.greyText),
          ),
        ),
        FutureBuilder<List<Episode>>(
          future: _episodes,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(height: 160, child: LoadingView());
            }
            if (snapshot.hasError) {
              return ErrorView(
                message: "Couldn't load the episodes.",
                onRetry: () => setState(() => _episodes = _load()),
              );
            }
            return Column(
              children: [
                for (final episode in snapshot.data ?? const <Episode>[])
                  EpisodeTile(
                    number: episode.number,
                    title: episode.title,
                    image: episode.stillPath,
                    length: (episode.minutes ?? 0) > 0
                        ? formatMinutes(episode.minutes!)
                        : null,
                    overview: episode.overview,
                    onTap: () => _play(episode),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
