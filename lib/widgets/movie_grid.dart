import 'package:flutter/material.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/widgets/movie_card.dart';

class MovieGrid extends StatelessWidget {
  final List<Movie> movies;

  const MovieGrid({super.key, required this.movies});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2 / 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 10,
      ),
      itemCount: movies.length,
      itemBuilder: (context, i) => MovieCard(movie: movies[i]),
    );
  }
}
