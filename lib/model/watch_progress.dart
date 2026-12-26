import 'package:netflix_app/model/movie_model.dart';

/// How far a profile got in a film or series.
class WatchProgress {
  final Movie movie;
  final int episode;
  final Duration position;
  final Duration duration;

  const WatchProgress({
    required this.movie,
    required this.episode,
    required this.position,
    required this.duration,
  });

  factory WatchProgress.fromJson(Map<String, dynamic> json) => WatchProgress(
        movie: Movie.fromJson(Map<String, dynamic>.from(json["movie"] as Map)),
        episode: (json["episode"] as num?)?.toInt() ?? 0,
        position: Duration(seconds: (json["position"] as num?)?.toInt() ?? 0),
        duration: Duration(seconds: (json["duration"] as num?)?.toInt() ?? 0),
      );

  Map<String, dynamic> toJson() => {
        "movie": movie.toJson(),
        "episode": episode,
        "position": position.inSeconds,
        "duration": duration.inSeconds,
      };

  double get fraction => duration.inSeconds == 0
      ? 0
      : (position.inSeconds / duration.inSeconds).clamp(0.0, 1.0);
}
