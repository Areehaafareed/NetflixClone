import 'package:netflix_app/model/free_title.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/model/plan.dart';

const _videos = "https://video.blender.org/object-storage/web_videos";
const _images = "https://video.blender.org/lazy-static/thumbnails";

/// Films and series the app may play in full. They are Blender Open Movies,
/// released under Creative Commons Attribution and streamed from Blender's own
/// video site. The licence asks for the credit shown on each details page.
///
/// Ids are negative so they never clash with TMDB ids. Keep an id once it has
/// been released, because saved lists refer to it.
class FreeCatalog {
  FreeCatalog._();

  static final List<FreeTitle> all = [
    FreeTitle(
      movie: _movie(
        id: -1,
        title: "Sintel",
        year: 2010,
        image: "0eb052d0-fd51-43e6-aa33-ecdbf77a5d40",
        overview:
            "A young woman crosses a harsh land in search of the small dragon she once rescued and lost.",
      ),
      minPlan: Plan.basic,
      episodes: const [
        FreeVideo(
          title: "Sintel",
          duration: Duration(seconds: 888),
          files: {
            VideoQuality.sd:
                "$_videos/0eb052d0-fd51-43e6-aa33-ecdbf77a5d40-480.mp4",
            VideoQuality.hd:
                "$_videos/0eb052d0-fd51-43e6-aa33-ecdbf77a5d40-720.mp4",
            VideoQuality.fullHd:
                "$_videos/0eb052d0-fd51-43e6-aa33-ecdbf77a5d40-818.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -2,
        title: "Big Buck Bunny",
        year: 2008,
        image: "6402b77c-b61f-4a06-96ca-c8420a2becf4",
        overview:
            "A gentle giant rabbit has had enough of three small bullies, and plans a very thorough revenge.",
      ),
      minPlan: Plan.basic,
      episodes: const [
        FreeVideo(
          title: "Big Buck Bunny",
          duration: Duration(seconds: 634),
          files: {
            VideoQuality.sd:
                "$_videos/6402b77c-b61f-4a06-96ca-c8420a2becf4-480.mp4",
            VideoQuality.hd:
                "$_videos/6402b77c-b61f-4a06-96ca-c8420a2becf4-720.mp4",
            VideoQuality.fullHd:
                "$_videos/6402b77c-b61f-4a06-96ca-c8420a2becf4-1080.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -3,
        title: "Tears of Steel",
        year: 2012,
        image: "8533ea43-4271-4a57-9694-e9d0b35e1aa1",
        overview:
            "In a ruined Amsterdam, a group of fighters and scientists replay one painful moment to save the world from robots.",
      ),
      minPlan: Plan.basic,
      episodes: const [
        FreeVideo(
          title: "Tears of Steel",
          duration: Duration(seconds: 734),
          files: {
            VideoQuality.sd:
                "$_videos/8533ea43-4271-4a57-9694-e9d0b35e1aa1-480.mp4",
            VideoQuality.hd:
                "$_videos/8533ea43-4271-4a57-9694-e9d0b35e1aa1-720.mp4",
            VideoQuality.fullHd:
                "$_videos/8533ea43-4271-4a57-9694-e9d0b35e1aa1-800.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -4,
        title: "Cosmos Laundromat",
        year: 2015,
        image: "f507dfdc-e73e-45a4-9778-d758cbe1ce96",
        overview:
            "On a lonely island, a sheep who has given up on life meets a strange salesman with an offer he cannot refuse.",
      ),
      minPlan: Plan.basic,
      episodes: const [
        FreeVideo(
          title: "Cosmos Laundromat",
          duration: Duration(seconds: 730),
          files: {
            VideoQuality.sd:
                "$_videos/f507dfdc-e73e-45a4-9778-d758cbe1ce96-480.mp4",
            VideoQuality.hd:
                "$_videos/f507dfdc-e73e-45a4-9778-d758cbe1ce96-720.mp4",
            VideoQuality.fullHd:
                "$_videos/f507dfdc-e73e-45a4-9778-d758cbe1ce96-804.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -5,
        title: "Spring",
        year: 2019,
        image: "3d95fb3d-c866-42c8-9db1-fe82f48ccb95",
        overview:
            "A shepherd girl and her dog face ancient spirits to bring the winter to an end.",
      ),
      minPlan: Plan.basic,
      episodes: const [
        FreeVideo(
          title: "Spring",
          duration: Duration(seconds: 464),
          files: {
            VideoQuality.sd:
                "$_videos/3d95fb3d-c866-42c8-9db1-fe82f48ccb95-480.mp4",
            VideoQuality.hd:
                "$_videos/3d95fb3d-c866-42c8-9db1-fe82f48ccb95-720.mp4",
            VideoQuality.fullHd:
                "$_videos/3d95fb3d-c866-42c8-9db1-fe82f48ccb95-804.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -6,
        title: "Coffee Run",
        year: 2020,
        image: "ff8fe61b-026f-4f07-b66b-2a790d6f6ab1",
        overview:
            "Running on caffeine, a young woman races through the memories of a past relationship.",
      ),
      minPlan: Plan.basic,
      episodes: const [
        FreeVideo(
          title: "Coffee Run",
          duration: Duration(seconds: 184),
          files: {
            VideoQuality.sd:
                "$_videos/ff8fe61b-026f-4f07-b66b-2a790d6f6ab1-480.mp4",
            VideoQuality.hd:
                "$_videos/ff8fe61b-026f-4f07-b66b-2a790d6f6ab1-720.mp4",
            VideoQuality.fullHd:
                "$_videos/ff8fe61b-026f-4f07-b66b-2a790d6f6ab1-804.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -7,
        title: "Elephants Dream",
        year: 2006,
        image: "cccc3e60-0291-4ecc-aa56-39b2e2c7d0d5",
        overview:
            "Two men explore a vast machine that only one of them seems to understand.",
      ),
      minPlan: Plan.basic,
      episodes: const [
        FreeVideo(
          title: "Elephants Dream",
          duration: Duration(seconds: 654),
          files: {
            VideoQuality.sd:
                "$_videos/cccc3e60-0291-4ecc-aa56-39b2e2c7d0d5-480.mp4",
            VideoQuality.hd:
                "$_videos/cccc3e60-0291-4ecc-aa56-39b2e2c7d0d5-720.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -8,
        title: "Charge",
        year: 2022,
        image: "ffd458f8-adaf-4d95-8e09-8cbef33fd9b4",
        overview:
            "In an energy-starved future, an old man breaks into a battery factory and meets a guard built to stop him.",
      ),
      minPlan: Plan.premium,
      episodes: const [
        FreeVideo(
          title: "Charge",
          duration: Duration(seconds: 263),
          files: {
            VideoQuality.hd:
                "$_videos/70528f27-fd51-479f-8146-abb5a7a81fff-720.mp4",
            VideoQuality.fullHd:
                "$_videos/01d4421b-55f7-4349-bb6c-b8aa3053ffe4-1080.mp4",
            VideoQuality.ultraHd:
                "$_videos/020223f7-9721-4288-afab-71594f8d2411-1608.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -9,
        title: "Sprite Fright",
        year: 2021,
        image: "ff105d09-ca07-4128-b5f7-6e25351bb899",
        overview:
            "Rowdy teenagers hike into an isolated forest and find out that its cute mushroom folk bite back. Rated PG-13.",
      ),
      minPlan: Plan.premium,
      episodes: const [
        FreeVideo(
          title: "Sprite Fright",
          duration: Duration(seconds: 630),
          files: {
            VideoQuality.hd:
                "$_videos/a69d68a5-a0e0-4a80-9d66-49f093c97aaf-720.mp4",
            VideoQuality.fullHd:
                "$_videos/a69d68a5-a0e0-4a80-9d66-49f093c97aaf-804.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -10,
        title: "Wing It!",
        year: 2023,
        image: "87971309-dcb1-4583-b4f5-f4521dad2fc8",
        overview:
            "A careful engineer and a would-be pilot are launched into the sky in a space shuttle nobody can control.",
      ),
      minPlan: Plan.premium,
      episodes: const [
        FreeVideo(
          title: "Wing It!",
          duration: Duration(seconds: 238),
          files: {
            VideoQuality.sd:
                "$_videos/1be4c93c-1fd2-498d-adc7-50126823033e-480.mp4",
            VideoQuality.fullHd:
                "$_videos/9178581e-4d24-4a67-adf2-a30eadfaf32f-1080.mp4",
          },
        ),
      ],
    ),
    FreeTitle(
      movie: _movie(
        id: -11,
        title: "Caminandes",
        year: 2013,
        isSeries: true,
        image: "23f3ef79-15dc-44c5-aa45-cf92e78a4509",
        overview:
            "Koro the llama wants whatever is on the other side of the fence. Patagonia has other plans.",
      ),
      minPlan: Plan.basic,
      episodes: const [
        FreeVideo(
          title: "Gran Dillama",
          duration: Duration(seconds: 146),
          image: "$_images/fb70d459-48d2-4db5-adba-813c84f9200a.jpg",
          files: {
            VideoQuality.sd:
                "$_videos/fb70d459-48d2-4db5-adba-813c84f9200a-480.mp4",
            VideoQuality.hd:
                "$_videos/fb70d459-48d2-4db5-adba-813c84f9200a-720.mp4",
            VideoQuality.fullHd:
                "$_videos/fb70d459-48d2-4db5-adba-813c84f9200a-1080.mp4",
          },
        ),
        FreeVideo(
          title: "Llamigos",
          duration: Duration(seconds: 150),
          image: "$_images/23f3ef79-15dc-44c5-aa45-cf92e78a4509.jpg",
          files: {
            VideoQuality.sd:
                "$_videos/23f3ef79-15dc-44c5-aa45-cf92e78a4509-480.mp4",
            VideoQuality.hd:
                "$_videos/23f3ef79-15dc-44c5-aa45-cf92e78a4509-720.mp4",
            VideoQuality.fullHd:
                "$_videos/23f3ef79-15dc-44c5-aa45-cf92e78a4509-1080.mp4",
          },
        ),
      ],
    ),
  ];

  static final List<Movie> movies = [for (final t in all) t.movie];

  /// The free title behind [movie], or null when it only has a trailer.
  static FreeTitle? find(Movie movie) {
    for (final title in all) {
      if (title.movie.id == movie.id &&
          title.movie.mediaType == movie.mediaType) {
        return title;
      }
    }
    return null;
  }

  static List<Movie> search(String query) {
    final q = query.toLowerCase();
    return movies.where((m) => m.title.toLowerCase().contains(q)).toList();
  }

  static Movie _movie({
    required int id,
    required String title,
    required int year,
    required String image,
    required String overview,
    bool isSeries = false,
  }) =>
      Movie(
        id: id,
        title: title,
        overview: overview,
        posterPath: "$_images/$image.jpg",
        backdropPath: "$_images/$image.jpg",
        voteAverage: 0,
        releaseDate: "$year",
        genreIds: const [],
        mediaType: isSeries ? "tv" : "movie",
      );
}
