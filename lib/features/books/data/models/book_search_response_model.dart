import 'book_model.dart';

/// The envelope returned by `GET /search.json`.
class BookSearchResponseModel {
  const BookSearchResponseModel({
    required this.totalFound,
    required this.books,
  });

  final int totalFound;
  final List<BookModel> books;

  factory BookSearchResponseModel.fromJson(Map<String, dynamic> json) {
    final docs = json['docs'];
    if (docs is! List) {
      throw const FormatException('Search response has no "docs" list.');
    }
    final books = <BookModel>[];
    for (final doc in docs) {
      if (doc is! Map) continue;
      final book = BookModel.tryFromJson(doc.cast<String, dynamic>());
      if (book != null) books.add(book);
    }
    final total = json['numFound'];
    return BookSearchResponseModel(
      totalFound: total is int ? total : int.tryParse('$total') ?? books.length,
      books: books,
    );
  }

  /// Used to write the response to the local cache, and read it back later.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'numFound': totalFound,
        'docs': books.map((book) => book.toJson()).toList(growable: false),
      };
}
