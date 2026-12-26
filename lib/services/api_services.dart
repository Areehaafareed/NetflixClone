import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:netflix_app/common/secrets.dart';
import 'package:netflix_app/common/utils.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/model/title_details.dart';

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

  /// Runtime, cast, trailer, seasons and similar titles, in one request.
  static Future<TitleDetails> getDetails(Movie movie) async {
    final data = await _get("${movie.mediaType}/${movie.id}", {
      "append_to_response": "credits,videos,recommendations",
      "include_video_language": "en,null",
    });
    return TitleDetails.fromJson(data, mediaType: movie.mediaType);
  }

  static Future<List<Episode>> getEpisodes(int showId, int season) async {
    final data = await _get("tv/$showId/season/$season");
    return ((data["episodes"] as List<dynamic>?) ?? const [])
        .map((e) => Episode.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// The YouTube id of a clip or trailer for one episode, falling back to its
  /// season. Null when TMDB lists neither.
  static Future<String?> getEpisodeTrailer(int showId, Episode episode) async {
    final season = "tv/$showId/season/${episode.season}";
    for (final path in [
      "$season/episode/${episode.number}/videos",
      "$season/videos",
    ]) {
      final data = await _get(path, {"include_video_language": "en,null"});
      final key = pickTrailer(data["results"] as List<dynamic>?);
      if (key != null) return key;
    }
    return null;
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
