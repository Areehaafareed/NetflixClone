// this url is same for all apis only the end point will be changed
const baseUrl = "https://api.themoviedb.org/3/";

// TMDB image CDN. Combine with a size such as w185, w342, w500, w780 or original.
const imageBaseUrl = "https://image.tmdb.org/t/p/";

String posterUrl(String? path, {String size = "w500"}) {
  if (path == null || path.isEmpty) return "";
  // Free films carry a full image address of their own.
  if (path.startsWith("https://")) return path;
  return "$imageBaseUrl$size$path";
}

/// e.g. 95 minutes becomes "1h 35m", and 42 becomes "42m".
String formatMinutes(int minutes) {
  if (minutes < 60) return "${minutes}m";
  final rest = minutes % 60;
  return rest == 0 ? "${minutes ~/ 60}h" : "${minutes ~/ 60}h ${rest}m";
}

/// e.g. "4:07" or "1:02:09".
String formatClock(Duration d) {
  final seconds = (d.inSeconds % 60).toString().padLeft(2, "0");
  if (d.inHours == 0) return "${d.inMinutes}:$seconds";
  final minutes = (d.inMinutes % 60).toString().padLeft(2, "0");
  return "${d.inHours}:$minutes:$seconds";
}
