import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/services/api_services.dart';
import 'package:netflix_app/widgets/movie_grid.dart';
import 'package:netflix_app/widgets/status_views.dart';

/// Popular titles for one category (genre), opened from the Categories sheet.
class GenreResultsScreen extends StatefulWidget {
  final Genre genre;
  final String mediaType;

  const GenreResultsScreen({
    super.key,
    required this.genre,
    required this.mediaType,
  });

  @override
  State<GenreResultsScreen> createState() => _GenreResultsScreenState();
}

class _GenreResultsScreenState extends State<GenreResultsScreen> {
  late Future<List<Movie>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Movie>> _load() =>
      ApiServices.discoverByGenre(widget.mediaType, widget.genre.id);

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.genre.name)),
      body: FutureBuilder<List<Movie>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: "Couldn't load this category.",
              onRetry: _retry,
            );
          }
          final movies = snapshot.data ?? const <Movie>[];
          if (movies.isEmpty) {
            return const EmptyView(
              icon: Icons.movie_outlined,
              message: "No titles in this category yet.",
            );
          }
          return MovieGrid(movies: movies);
        },
      ),
    );
  }
}
