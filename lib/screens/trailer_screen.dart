import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Plays one YouTube trailer.
class TrailerScreen extends StatefulWidget {
  final String title;
  final String videoId;

  const TrailerScreen({super.key, required this.title, required this.videoId});

  @override
  State<TrailerScreen> createState() => _TrailerScreenState();
}

class _TrailerScreenState extends State<TrailerScreen> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        // YouTube only plays inside apps that say who they are: this is the
        // Android application id written as a web address.
        origin: "https://com.example.netflix_app",
        showFullscreenButton: true,
        strictRelatedVideos: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shrinks to the space left when the phone is on its side.
          Flexible(
            child: Center(
              heightFactor: 1,
              child: YoutubePlayer(
                controller: _controller,
                backgroundColor: Colors.black,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Trailer from YouTube",
                  style: TextStyle(color: AppColors.greyText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
