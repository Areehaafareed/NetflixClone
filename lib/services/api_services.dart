import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:netflix_app/common/utils.dart';
import 'package:netflix_app/model/movie_model.dart';

class Genre {
  final int id;
  final String name;

  Genre({required this.id, required this.name});

  factory Genre.fromJson(Map<String, dynamic> j) =>
      Genre(id: (j["id"] as num).toInt(), name: j["name"] as String);
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiServices {
  ApiServices._();

  static final http.Client _client = http.Client();

  /// [mediaType] is "movie" or "tv".
  static Future<List<Movie>> getTrending(String mediaType) async {
    final data = await _get("trending/$mediaType/week");
    return MovieResponse.fromJson(data, mediaType: mediaType).results;
  }

  /// Category examples:
  ///   movie: now_playing, popular, top_rated, upcoming
  ///   tv:    airing_today, popular, top_rated, on_the_air
  static Future<List<Movie>> getList(String mediaType, String category) async {
    final data = await _get("$mediaType/$category");
    return MovieResponse.fromJson(data, mediaType: mediaType).results;
  }

  static Future<List<Movie>> search(String query) async {
    final results = await Future.wait<List<Movie>>([
      _searchType("movie", query),
      _searchType("tv", query),
    ]);
    return [...results[0], ...results[1]];
  }

  static Future<List<Genre>> getGenres(String mediaType) async {
    final data = await _get("genre/$mediaType/list");
    final genres = (data["genres"] as List<dynamic>?) ?? const [];
    return genres
        .map((g) => Genre.fromJson(g as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Movie>> discoverByGenre(
    String mediaType,
    int genreId,
  ) async {
    final data = await _get("discover/$mediaType", {
      "with_genres": "$genreId",
      "sort_by": "popularity.desc",
      "include_adult": "false",
    });
    return MovieResponse.fromJson(data, mediaType: mediaType).results;
  }

  static Future<List<Movie>> _searchType(String mediaType, String query) async {
    final data = await _get("search/$mediaType", {
      "query": query,
      "include_adult": "false",
    });
    return MovieResponse.fromJson(data, mediaType: mediaType).results;
  }

  static Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    final uri = Uri.parse("$baseUrl$path").replace(queryParameters: {
      "api_key": apiKey,
      "language": "en-US",
      ...query,
    });

    final response = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw ApiException("Server error (${response.statusCode}).");
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }
}
