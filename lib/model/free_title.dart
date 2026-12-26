import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/model/plan.dart';

/// One playable video: a film, or one episode of a series.
class FreeVideo {
  final String title;
  final Duration duration;
  final String? image;

  /// The same video in different picture qualities.
  final Map<VideoQuality, String> files;

  const FreeVideo({
    required this.title,
    required this.duration,
    required this.files,
    this.image,
  });

  /// Qualities [plan] can play, best first. When a video has nothing low
  /// enough for the plan, its lowest quality is allowed, so it still plays.
  List<VideoQuality> qualitiesFor(Plan plan) {
    final sorted = files.keys.toList()
      ..sort((a, b) => b.index.compareTo(a.index));
    final allowed =
        sorted.where((q) => q.index <= plan.maxQuality.index).toList();
    return allowed.isEmpty ? [sorted.last] : allowed;
  }
}

/// A film or series that the app can play in full.
class FreeTitle {
  final Movie movie;
  final Plan minPlan;

  /// A film has exactly one entry.
  final List<FreeVideo> episodes;

  const FreeTitle({
    required this.movie,
    required this.minPlan,
    required this.episodes,
  });

  bool get isSeries => movie.isTv;

  String get credit =>
      "\"${movie.title}\" by Blender Foundation (blender.org), "
      "Creative Commons Attribution.";
}
