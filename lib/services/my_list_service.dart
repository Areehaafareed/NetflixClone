import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/services/account_backend.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The active profile's Watch Later titles, newest first.
class MyListService {
  MyListService._();
  static final MyListService instance = MyListService._();

  /// Where the list was saved before the app had accounts.
  static const _oldPrefsKey = "my_list";

  final ValueNotifier<List<Movie>> items = ValueNotifier<List<Movie>>([]);

  Future<void> Function(List<Movie>)? _save;

  Future<void> open(
    AccountBackend backend,
    String accountId,
    String profileId,
  ) async {
    final saved =
        await backend.loadList(accountId, profileId, ProfileList.watchLater);
    _save = (list) => backend.saveList(
          accountId,
          profileId,
          ProfileList.watchLater,
          list.map((m) => m.toJson()).toList(),
        );
    items.value = saved.map((j) => Movie.fromJson(j)).toList();
    await _moveOldList();
  }

  void close() {
    _save = null;
    items.value = [];
  }

  bool contains(Movie movie) => items.value.any(
        (m) => m.id == movie.id && m.mediaType == movie.mediaType,
      );

  Future<void> toggle(Movie movie) async {
    final list = List<Movie>.from(items.value);
    if (contains(movie)) {
      list.removeWhere(
        (m) => m.id == movie.id && m.mediaType == movie.mediaType,
      );
    } else {
      list.insert(0, movie);
    }
    items.value = list;
    await _save?.call(list);
  }

  /// Gives the first profile that opens the titles saved before accounts.
  Future<void> _moveOldList() async {
    final prefs = await SharedPreferences.getInstance();
    final old = prefs.getStringList(_oldPrefsKey);
    if (old == null) return;
    final movies = old
        .map((s) => Movie.fromJson(json.decode(s) as Map<String, dynamic>))
        .where((m) => !contains(m));
    items.value = [...items.value, ...movies];
    await _save?.call(items.value);
    await prefs.remove(_oldPrefsKey);
  }
}
