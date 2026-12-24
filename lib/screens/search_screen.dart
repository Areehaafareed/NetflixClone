import 'dart:async';

import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/services/api_services.dart';
import 'package:netflix_app/widgets/movie_grid.dart';
import 'package:netflix_app/widgets/status_views.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  Future<List<Movie>>? _results;

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final query = value.trim();
      setState(() {
        _results = query.isEmpty ? null : ApiServices.search(query);
      });
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _results = null);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: TextField(
                controller: _controller,
                onChanged: _onChanged,
                textInputAction: TextInputAction.search,
                cursorColor: AppColors.red,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search movies and TV shows",
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear, color: Colors.white54),
                    onPressed: _clear,
                  ),
                  filled: true,
                  fillColor: AppColors.cardBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    final future = _results;
    if (future == null) {
      return const EmptyView(
        icon: Icons.movie_filter_outlined,
        message: "Search for a movie or TV show",
      );
    }

    return FutureBuilder<List<Movie>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        if (snapshot.hasError) {
          return const ErrorView(
            message: "Search failed. Check your connection and try again.",
          );
        }
        final movies = snapshot.data ?? const <Movie>[];
        if (movies.isEmpty) {
          return const EmptyView(
            icon: Icons.search_off,
            message: "No results found.",
          );
        }
        return MovieGrid(movies: movies);
      },
    );
  }
}
