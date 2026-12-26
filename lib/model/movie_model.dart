// Lightweight models for TMDB movie and TV results.
// Movie and TV results share most fields; TV uses `name` / `first_air_date`
// instead of `title` / `release_date`, which is handled in Movie.fromJson.

class MovieResponse {
  final int page;
  final List<Movie> results;
  final int totalPages;

  MovieResponse({
    required this.page,
    required this.results,
    required this.totalPages,
  });

  factory MovieResponse.fromJson(
    Map<String, dynamic> json, {
    String mediaType = "movie",
  }) {
    final raw = (json["results"] as List<dynamic>?) ?? const [];
    return MovieResponse(
      page: (json["page"] as int?) ?? 1,
      totalPages: (json["total_pages"] as int?) ?? 1,
      results: raw
          .map((x) => Movie.fromJson(
                x as Map<String, dynamic>,
                defaultType: mediaType,
              ))
          .toList(),
    );
  }
}

class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final String releaseDate; // yyyy-MM-dd, may be empty
  final List<int> genreIds;
  final String mediaType; // "movie" or "tv"

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
    required this.genreIds,
    required this.mediaType,
  });

  factory Movie.fromJson(
    Map<String, dynamic> json, {
    String defaultType = "movie",
  }) {
    return Movie(
      id: (json["id"] as num?)?.toInt() ?? 0,
      title: (json["title"] ??
              json["name"] ??
              json["original_title"] ??
              json["original_name"] ??
              "Untitled")
          .toString(),
      overview: (json["overview"] as String?) ?? "",
      posterPath: json["poster_path"] as String?,
      backdropPath: json["backdrop_path"] as String?,
      voteAverage: ((json["vote_average"] as num?) ?? 0).toDouble(),
      releaseDate: ((json["release_date"] ?? json["first_air_date"]) as String?) ??
          "",
      genreIds: ((json["genre_ids"] as List<dynamic>?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      mediaType: (json["media_type"] as String?) ?? defaultType,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "overview": overview,
        "poster_path": posterPath,
        "backdrop_path": backdropPath,
        "vote_average": voteAverage,
        "release_date": releaseDate,
        "genre_ids": genreIds,
        "media_type": mediaType,
      };

  bool get isTv => mediaType == "tv";

  String get year => releaseDate.length >= 4 ? releaseDate.substring(0, 4) : "";

  /// e.g. "Releases 2027-01-15" or, for a show that already started,
  /// "Premiered 2017-12-01". TMDB lists only give a show's first air date,
  /// not the date of its next episode.
  String dateLine(DateTime now) {
    if (releaseDate.isEmpty) return "Release date to be announced";
    final date = DateTime.tryParse(releaseDate);
    final isPast =
        date != null && date.isBefore(DateTime(now.year, now.month, now.day));
    final verb = isTv
        ? (isPast ? "Premiered" : "Premieres")
        : (isPast ? "Released" : "Releases");
    return "$verb $releaseDate";
  }

  /// e.g. "2024  •  Movie  •  ★ 7.8"
  String get metaLine => [
        if (year.isNotEmpty) year,
        isTv ? "TV Show" : "Movie",
        if (voteAverage > 0) "★ ${voteAverage.toStringAsFixed(1)}",
      ].join("  •  ");
}
