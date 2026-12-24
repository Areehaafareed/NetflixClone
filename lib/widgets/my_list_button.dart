import 'package:flutter/material.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/services/my_list_service.dart';

/// Adds/removes a title from My List and updates its icon live.
class MyListButton extends StatelessWidget {
  final Movie movie;

  const MyListButton({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final service = MyListService.instance;

    return ValueListenableBuilder<List<Movie>>(
      valueListenable: service.items,
      builder: (context, _, __) {
        final saved = service.contains(movie);
        return TextButton.icon(
          onPressed: () => service.toggle(movie),
          icon: Icon(saved ? Icons.check : Icons.add, color: Colors.white),
          label: const Text(
            "My List",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        );
      },
    );
  }
}
