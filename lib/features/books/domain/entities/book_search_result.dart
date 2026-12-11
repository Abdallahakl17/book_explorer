import 'package:equatable/equatable.dart';

import 'book.dart';

/// One page of search results plus the total number of matches, which is what
/// tells the list whether it should keep loading.
class BookSearchResult extends Equatable {
  const BookSearchResult({
    required this.books,
    required this.totalFound,
    this.isFromCache = false,
  });

  final List<Book> books;
  final int totalFound;

  /// True when the results came from the on device cache because the network
  /// request failed. The UI shows an offline banner in that case.
  final bool isFromCache;

  bool get isEmpty => books.isEmpty;

  @override
  List<Object?> get props => [books, totalFound, isFromCache];
}
