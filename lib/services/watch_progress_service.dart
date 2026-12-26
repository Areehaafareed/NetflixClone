import 'package:flutter/foundation.dart';
import 'package:netflix_app/model/free_title.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/model/watch_progress.dart';
import 'package:netflix_app/services/account_backend.dart';

/// The active profile's Continue Watching list, most recent first.
class WatchProgressService {
  WatchProgressService._();
  static final WatchProgressService instance = WatchProgressService._();

  /// Less than this is treated as not started.
  static const _minimum = Duration(seconds: 5);

  final ValueNotifier<List<WatchProgress>> items =
      ValueNotifier<List<WatchProgress>>([]);

  Future<void> Function(List<WatchProgress>)? _save;

  Future<void> open(
    AccountBackend backend,
    String accountId,
    String profileId,
  ) async {
    final saved =
        await backend.loadList(accountId, profileId, ProfileList.progress);
    _save = (list) => backend.saveList(
          accountId,
          profileId,
          ProfileList.progress,
          list.map((p) => p.toJson()).toList(),
        );
    items.value = saved.map(WatchProgress.fromJson).toList();
  }

  void close() {
    _save = null;
    items.value = [];
  }

  WatchProgress? find(Movie movie) {
    for (final p in items.value) {
      if (_isSame(p, movie)) return p;
    }
    return null;
  }

  /// Saves the place in [episode]. Near the end, a film leaves the list and a
  /// series moves on to its next episode.
  Future<void> record(
    FreeTitle title,
    int episode,
    Duration position,
    Duration duration,
  ) async {
    if (duration == Duration.zero) return;
    final finished = position.inMilliseconds >= duration.inMilliseconds * 0.95;
    final hasNext = episode + 1 < title.episodes.length;

    if (!finished && position < _minimum) return;

    final others =
        items.value.where((p) => !_isSame(p, title.movie)).toList();
    items.value = [
      if (!finished)
        WatchProgress(
          movie: title.movie,
          episode: episode,
          position: position,
          duration: duration,
        )
      else if (hasNext)
        WatchProgress(
          movie: title.movie,
          episode: episode + 1,
          position: Duration.zero,
          duration: title.episodes[episode + 1].duration,
        ),
      ...others,
    ];
    await _save?.call(items.value);
  }

  Future<void> remove(Movie movie) async {
    items.value = items.value.where((p) => !_isSame(p, movie)).toList();
    await _save?.call(items.value);
  }

  static bool _isSame(WatchProgress p, Movie movie) =>
      p.movie.id == movie.id && p.movie.mediaType == movie.mediaType;
}
