import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved "My List" titles, persisted with SharedPreferences.
class MyListService {
  MyListService._();
  static final MyListService instance = MyListService._();

  static const _prefsKey = "my_list";

  final ValueNotifier<List<Movie>> items = ValueNotifier<List<Movie>>([]);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_prefsKey) ?? const [];
    items.value = raw
        .map((s) => Movie.fromJson(json.decode(s) as Map<String, dynamic>))
        .toList();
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

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      list.map((m) => json.encode(m.toJson())).toList(),
    );
  }
}
