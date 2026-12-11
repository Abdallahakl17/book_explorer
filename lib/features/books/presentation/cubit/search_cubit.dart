import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/book.dart';
import '../../domain/usecases/get_last_query.dart';
import '../../domain/usecases/search_books.dart';
import 'search_state.dart';

@injectable
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._searchBooks, this._getLastQuery) : super(const SearchState());

  final SearchBooks _searchBooks;
  final GetLastQuery _getLastQuery;

  /// Runs a new search from the first page, replacing whatever is on screen.
  Future<void> search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      emit(const SearchState());
      return;
    }
    emit(SearchState(status: SearchStatus.loading, query: query));

    final result = await _searchBooks(SearchBooksParams(query: query));
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(status: SearchStatus.failure, failure: failure),
      ),
      (firstPage) => emit(
        SearchState(
          status: firstPage.isEmpty ? SearchStatus.empty : SearchStatus.success,
          query: query,
          books: firstPage.books,
          page: 1,
          totalFound: firstPage.totalFound,
          isFromCache: firstPage.isFromCache,
        ),
      ),
    );
  }

  /// Loads the next page and appends it. Books already in the list are skipped
  /// because the API can return the same work twice across pages.
  Future<void> loadMore() async {
    if (state.status != SearchStatus.success || !state.hasMore) return;

    final nextPage = state.page + 1;
    emit(
      state.copyWith(
        status: SearchStatus.loadingMore,
        loadMoreFailed: false,
        failure: null,
      ),
    );

    final result = await _searchBooks(
      SearchBooksParams(query: state.query, page: nextPage),
    );
    if (isClosed) return;

    result.fold(
      (_) => emit(
        state.copyWith(
          status: SearchStatus.success,
          loadMoreFailed: true,
        ),
      ),
      (page) {
        final known = state.books.map((book) => book.id).toSet();
        final fresh = page.books
            .where((book) => !known.contains(book.id))
            .toList(growable: false);
        emit(
          state.copyWith(
            status: SearchStatus.success,
            books: <Book>[...state.books, ...fresh],
            page: nextPage,
          ),
        );
      },
    );
  }

  /// Reopens the last search on app start. The repository falls back to the
  /// cache when the device is offline.
  Future<void> restoreLastSearch() async {
    final query = await _getLastQuery();
    if (isClosed) return;
    final trimmed = query?.trim() ?? '';
    if (trimmed.isEmpty) return;
    await search(trimmed);
  }

  Future<void> retry() async {
    if (state.query.isEmpty) return;
    await search(state.query);
  }

  void clear() => emit(const SearchState());
}
