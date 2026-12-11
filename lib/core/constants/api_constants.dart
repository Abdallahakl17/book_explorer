/// Everything the app knows about the Open Library API lives here, so the
/// networking layer never hardcodes a URL.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://openlibrary.org';
  static const String searchPath = '/search.json';
  static const String worksPath = '/works';
  static const String coversBaseUrl = 'https://covers.openlibrary.org/b/id';

  /// Results requested per page. The API accepts any value from 1 to 100.
  static const int pageSize = 20;

  /// Only the fields the UI renders are requested, which keeps the payload
  /// small and the models predictable.
  static const String searchFields =
      'key,title,author_name,first_publish_year,cover_i,edition_count,'
      'ratings_average,ratings_count';

  /// Cover images are served in three sizes: S, M and L.
  static String coverUrl(int coverId, {String size = 'M'}) =>
      '$coversBaseUrl/$coverId-$size.jpg';
}
