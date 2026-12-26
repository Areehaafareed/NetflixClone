import 'package:flutter_test/flutter_test.dart';
import 'package:netflix_app/model/movie_model.dart';

void main() {
  group('Movie.fromJson', () {
    test('parses a movie result', () {
      final movie = Movie.fromJson({
        'id': 27205,
        'title': 'Inception',
        'overview': 'A thief who steals secrets through dreams.',
        'poster_path': '/poster.jpg',
        'backdrop_path': null,
        'vote_average': 8.4,
        'release_date': '2010-07-16',
        'genre_ids': [28, 878],
      });

      expect(movie.title, 'Inception');
      expect(movie.year, '2010');
      expect(movie.isTv, isFalse);
      expect(movie.genreIds, [28, 878]);
      expect(movie.backdropPath, isNull);
      expect(movie.metaLine, '2010  •  Movie  •  ★ 8.4');
    });

    test('falls back to name and first_air_date for TV results', () {
      final show = Movie.fromJson({
        'id': 70523,
        'name': 'Dark',
        'overview': '',
        'poster_path': null,
        'vote_average': 0,
        'first_air_date': '2017-12-01',
        'genre_ids': <int>[],
      }, defaultType: 'tv');

      expect(show.title, 'Dark');
      expect(show.isTv, isTrue);
      expect(show.year, '2017');
      expect(show.metaLine, '2017  •  TV Show');
    });

    test('toJson round-trips through fromJson (used by My List storage)', () {
      final original = Movie.fromJson({
        'id': 1,
        'title': 'Round Trip',
        'overview': 'x',
        'poster_path': '/a.jpg',
        'vote_average': 6.5,
        'release_date': '2020-01-02',
        'genre_ids': [18],
      });

      final copy = Movie.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.title, original.title);
      expect(copy.posterPath, original.posterPath);
      expect(copy.voteAverage, original.voteAverage);
      expect(copy.releaseDate, original.releaseDate);
      expect(copy.genreIds, original.genreIds);
      expect(copy.mediaType, original.mediaType);
    });
  });

  group('Movie.dateLine', () {
    final now = DateTime(2026, 12, 26, 15);

    Movie title(String type, String date) => Movie.fromJson({
          'id': 1,
          'title': 'T',
          'release_date': date,
        }, defaultType: type);

    test('says a running show premiered, not that it airs', () {
      expect(title('tv', '2017-12-01').dateLine(now), 'Premiered 2017-12-01');
    });

    test('treats today and later as upcoming', () {
      expect(title('tv', '2027-01-15').dateLine(now), 'Premieres 2027-01-15');
      expect(title('movie', '2026-12-26').dateLine(now), 'Releases 2026-12-26');
    });

    test('handles released movies and missing dates', () {
      expect(title('movie', '2026-12-25').dateLine(now), 'Released 2026-12-25');
      expect(title('movie', '').dateLine(now), 'Release date to be announced');
    });
  });
}
