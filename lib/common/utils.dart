const apiKey = "c1a66ecd9d6737b2d8b3eba868882359";

// this url is same for all apis only the end point will be changed
const baseUrl = "https://api.themoviedb.org/3/";

// TMDB image CDN. Combine with a size such as w185, w342, w500, w780 or original.
const imageBaseUrl = "https://image.tmdb.org/t/p/";

String posterUrl(String? path, {String size = "w500"}) {
  if (path == null || path.isEmpty) return "";
  return "$imageBaseUrl$size$path";
}
