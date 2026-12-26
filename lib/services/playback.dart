import 'package:flutter/material.dart';
import 'package:netflix_app/model/free_title.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/screens/plan_screen.dart';
import 'package:netflix_app/screens/player_screen.dart';
import 'package:netflix_app/screens/trailer_screen.dart';
import 'package:netflix_app/services/api_services.dart';
import 'package:netflix_app/services/free_catalog.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/services/watch_progress_service.dart';

/// Plays a free film or series from where the profile stopped, or the trailer
/// of any other title.
Future<void> playMovie(BuildContext context, Movie movie) async {
  final free = FreeCatalog.find(movie);
  if (free != null) {
    final episode = WatchProgressService.instance.find(movie)?.episode ?? 0;
    playFree(context, free, episode);
    return;
  }
  await playTrailer(
    context,
    movie.title,
    () async => (await ApiServices.getDetails(movie)).trailerId,
  );
}

void playFree(BuildContext context, FreeTitle title, int episode) {
  if (!Session.instance.plan.includes(title.minPlan)) {
    showPlanNeeded(context, title);
    return;
  }
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => PlayerScreen(title: title, episode: episode),
    ),
  );
}

void showPlanNeeded(BuildContext context, FreeTitle title) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => PlanScreen(suggested: title.minPlan),
    ),
  );
}

/// Finds a YouTube trailer with [find], then plays it. Says so when there is
/// none.
Future<void> playTrailer(
  BuildContext context,
  String title,
  Future<String?> Function() find,
) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  String? id;
  try {
    id = await find();
  } catch (_) {
    say("Couldn't load the trailer. Check your connection.");
    return;
  }
  if (id == null) {
    say("There's no trailer for $title yet.");
    return;
  }
  final videoId = id;
  if (!navigator.mounted) return;
  await navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => TrailerScreen(title: title, videoId: videoId),
    ),
  );
}
