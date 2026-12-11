import 'package:equatable/equatable.dart';

/// A book as it appears in a search result.
///
/// This is a pure domain object: no JSON, no `dio`, no Flutter imports.
class Book extends Equatable {
  const Book({
    required this.id,
    required this.title,
    this.authors = const <String>[],
    this.firstPublishYear,
    this.coverId,
    this.editionCount = 0,
    this.averageRating,
    this.ratingCount,
  });

  /// Open Library work id, for example `OL82563W`.
  final String id;

  final String title;
  final List<String> authors;
  final int? firstPublishYear;

  /// Cover image id, used to build the covers URL. Null when the work has no
  /// cover, which the UI shows as a placeholder.
  final int? coverId;

  final int editionCount;
  final double? averageRating;
  final int? ratingCount;

  @override
  List<Object?> get props => [
        id,
        title,
        authors,
        firstPublishYear,
        coverId,
        editionCount,
        averageRating,
        ratingCount,
      ];
}
