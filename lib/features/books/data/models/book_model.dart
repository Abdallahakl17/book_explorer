import '../../domain/entities/book.dart';

/// JSON mapping for [Book].
///
/// The Open Library search endpoint is loosely typed: numbers arrive as `int`
/// or `double`, and optional fields are simply missing when a work does not
/// have them. Every read below is therefore defensive.
class BookModel extends Book {
  const BookModel({
    required super.id,
    required super.title,
    super.authors,
    super.firstPublishYear,
    super.coverId,
    super.editionCount = 0,
    super.averageRating,
    super.ratingCount,
  });

  /// Returns null when a document cannot be understood, so one malformed
  /// entry never drops a whole page of results.
  static BookModel? tryFromJson(Map<String, dynamic> json) {
    final id = _workId(json['key']);
    final title = json['title'];
    if (id == null || title is! String || title.trim().isEmpty) return null;
    return BookModel(
      id: id,
      title: title.trim(),
      authors: _stringList(json['author_name']),
      firstPublishYear: _asInt(json['first_publish_year']),
      coverId: _asInt(json['cover_i']),
      editionCount: _asInt(json['edition_count']) ?? 0,
      averageRating: _asDouble(json['ratings_average']),
      ratingCount: _asInt(json['ratings_count']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'key': '/works/$id',
        'title': title,
        'author_name': authors,
        'first_publish_year': firstPublishYear,
        'cover_i': coverId,
        'edition_count': editionCount,
        'ratings_average': averageRating,
        'ratings_count': ratingCount,
      };

  /// Search results return `"/works/OL82563W"`; the app only needs the id.
  static String? _workId(Object? key) {
    if (key is! String) return null;
    final id = key.startsWith('/works/') ? key.substring('/works/'.length) : key;
    return id.trim().isEmpty ? null : id.trim();
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) return const <String>[];
    return value.whereType<String>().map((item) => item.trim()).where((item) => item.isNotEmpty).toList(growable: false);
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(Object? value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
