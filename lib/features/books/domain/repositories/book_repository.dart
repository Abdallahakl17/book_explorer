import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/book_details.dart';
import '../entities/book_search_result.dart';

abstract class BookRepository {
  /// Searches for [query] and returns one page of results.
  ///
  /// When the network request fails on the first page, the cached copy of the
  /// same search is returned instead, flagged with `isFromCache`.
  Future<Either<Failure, BookSearchResult>> searchBooks({
    required String query,
    required int page,
  });

  Future<Either<Failure, BookDetails>> getBookDetails(String workId);

  /// The last query the user searched for, so the app can reopen on it.
  Future<String?> getLastQuery();
}
