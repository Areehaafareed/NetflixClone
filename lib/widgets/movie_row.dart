import 'package:flutter/material.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/widgets/movie_card.dart';

/// Titled horizontal row of posters. Renders nothing when [movies] is empty.
class MovieRow extends StatelessWidget {
  final String title;
  final List<Movie> movies;

  const MovieRow({super.key, required this.title, required this.movies});

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 175,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              itemCount: movies.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => SizedBox(
                width: 115,
                child: MovieCard(movie: movies[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
