import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/book_search_result.dart';
import '../repositories/book_repository.dart';

class SearchBooksParams extends Equatable {
  const SearchBooksParams({required this.query, this.page = 1});

  final String query;
  final int page;

  @override
  List<Object?> get props => [query, page];
}

/// Validates the search input and hands the work to the repository.
///
/// Keeping the rules here means the UI stays dumb and the rules are testable
/// without a widget test.
@injectable
class SearchBooks {
  const SearchBooks(this._repository);

  final BookRepository _repository;

  static const int minQueryLength = 2;

  Future<Either<Failure, BookSearchResult>> call(SearchBooksParams params) async {
    final query = params.query.trim();
    if (query.length < minQueryLength) {
      return const Left(InvalidQueryFailure());
    }
    if (params.page < 1) {
      return const Left(UnexpectedFailure('Page numbers start at 1.'));
    }
    return _repository.searchBooks(query: query, page: params.page);
  }
}
