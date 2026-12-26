import 'package:netflix_app/common/utils.dart';
import 'package:netflix_app/model/movie_model.dart';

/// Picks the best YouTube video from a TMDB "videos" list: an official
/// trailer first, then any trailer, then a teaser or clip.
String? pickTrailer(List<dynamic>? videos) {
  const order = ["Trailer", "Teaser", "Clip"];
  String? best;
  var bestScore = -1;
  for (final v in videos ?? const []) {
    final video = v as Map<String, dynamic>;
    final rank = order.indexOf(video["type"] as String? ?? "");
    if (video["site"] != "YouTube" || rank < 0) continue;
    final score =
        (order.length - rank) * 2 + (video["official"] == true ? 1 : 0);
    if (score > bestScore) {
      bestScore = score;
      best = video["key"] as String?;
    }
  }
  return best;
}

class CastMember {
  final String name;
  final String character;
  final String? photoPath;

  const CastMember({
    required this.name,
    required this.character,
    required this.photoPath,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) => CastMember(
        name: (json["name"] as String?) ?? "",
        character: (json["character"] as String?) ?? "",
        photoPath: json["profile_path"] as String?,
      );
}

class Season {
  final int number;
  final String name;

  const Season({required this.number, required this.name});

  factory Season.fromJson(Map<String, dynamic> json) {
    final number = (json["season_number"] as num?)?.toInt() ?? 0;
    return Season(
      number: number,
      name: (json["name"] as String?) ?? "Season $number",
    );
  }
}

class Episode {
  final int season;
  final int number;
  final String title;
  final String overview;
  final String? stillPath;
  final int? minutes;

  const Episode({
    required this.season,
    required this.number,
    required this.title,
    required this.overview,
    required this.stillPath,
    required this.minutes,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    final number = (json["episode_number"] as num?)?.toInt() ?? 0;
    return Episode(
      season: (json["season_number"] as num?)?.toInt() ?? 0,
      number: number,
      title: (json["name"] as String?) ?? "Episode $number",
      overview: (json["overview"] as String?) ?? "",
      stillPath: json["still_path"] as String?,
      minutes: (json["runtime"] as num?)?.toInt(),
    );
  }
}

class TitleDetails {
  final int? minutes;
  final List<String> genres;
  final List<CastMember> cast;
  final List<Season> seasons;
  final List<Movie> similar;
  final String? trailerId;

  const TitleDetails({
    required this.minutes,
    required this.genres,
    required this.cast,
    required this.seasons,
    required this.similar,
    required this.trailerId,
  });

  factory TitleDetails.fromJson(
    Map<String, dynamic> json, {
    required String mediaType,
  }) {
    List<Map<String, dynamic>> list(Object? raw) =>
        ((raw as List<dynamic>?) ?? const []).cast<Map<String, dynamic>>();
    Map<String, dynamic> part(String key) =>
        (json[key] as Map<String, dynamic>?) ?? const {};

    final seasons = list(json["seasons"]).map(Season.fromJson).toList();
    // Season 0 is "Specials"; show it after the real seasons.
    final regular = seasons.where((s) => s.number > 0);
    final specials = seasons.where((s) => s.number == 0);

    return TitleDetails(
      minutes: (json["runtime"] as num?)?.toInt(),
      genres: list(json["genres"]).map((g) => g["name"] as String).toList(),
      cast: list(part("credits")["cast"])
          .take(12)
          .map(CastMember.fromJson)
          .toList(),
      seasons: [...regular, ...specials],
      similar: MovieResponse.fromJson(
        part("recommendations"),
        mediaType: mediaType,
      ).results,
      trailerId: pickTrailer(part("videos")["results"] as List<dynamic>?),
    );
  }

  /// e.g. "2h 28m  •  Action, Science Fiction" or "3 seasons  •  Drama".
  String get factsLine {
    final count = seasons.where((s) => s.number > 0).length;
    return [
      if (count > 0) count == 1 ? "1 season" : "$count seasons",
      if ((minutes ?? 0) > 0) formatMinutes(minutes!),
      if (genres.isNotEmpty) genres.take(3).join(", "),
    ].join("  •  ");
  }
}
