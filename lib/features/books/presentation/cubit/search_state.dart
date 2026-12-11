import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/book.dart';

enum SearchStatus { initial, loading, success, empty, failure, loadingMore }

const Object _unset = Object();

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.books = const <Book>[],
    this.page = 0,
    this.totalFound = 0,
    this.isFromCache = false,
    this.loadMoreFailed = false,
    this.failure,
  });

  final SearchStatus status;
  final String query;
  final List<Book> books;

  /// Last page that was loaded successfully.
  final int page;

  /// Total number of matches reported by the API, used to know when to stop
  /// asking for more pages.
  final int totalFound;

  /// True when the visible results came from the offline cache.
  final bool isFromCache;

  /// True when loading the next page failed; the list stays visible and offers
  /// a retry instead of replacing everything with an error screen.
  final bool loadMoreFailed;

  final Failure? failure;

  bool get hasMore => books.length < totalFound;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<Book>? books,
    int? page,
    int? totalFound,
    bool? isFromCache,
    bool? loadMoreFailed,
    Object? failure = _unset,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      books: books ?? this.books,
      page: page ?? this.page,
      totalFound: totalFound ?? this.totalFound,
      isFromCache: isFromCache ?? this.isFromCache,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
    );
  }

  @override
  List<Object?> get props => [
        status,
        query,
        books,
        page,
        totalFound,
        isFromCache,
        loadMoreFailed,
        failure,
      ];
}
