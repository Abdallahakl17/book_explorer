import 'package:bloc_test/bloc_test.dart';
import 'package:book_explorer/core/error/failures.dart';
import 'package:book_explorer/features/books/domain/entities/book.dart';
import 'package:book_explorer/features/books/domain/entities/book_search_result.dart';
import 'package:book_explorer/features/books/domain/usecases/get_last_query.dart';
import 'package:book_explorer/features/books/domain/usecases/search_books.dart';
import 'package:book_explorer/features/books/presentation/cubit/search_cubit.dart';
import 'package:book_explorer/features/books/presentation/cubit/search_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSearchBooks extends Mock implements SearchBooks {}

class MockGetLastQuery extends Mock implements GetLastQuery {}

void main() {
  const dune = Book(id: 'OL1W', title: 'Dune');
  const messiah = Book(id: 'OL2W', title: 'Dune Messiah');

  late MockSearchBooks searchBooks;
  late MockGetLastQuery getLastQuery;

  setUpAll(() {
    registerFallbackValue(const SearchBooksParams(query: ''));
  });

  setUp(() {
    searchBooks = MockSearchBooks();
    getLastQuery = MockGetLastQuery();
    when(() => getLastQuery()).thenAnswer((_) async => null);
  });

  SearchCubit buildCubit() => SearchCubit(searchBooks, getLastQuery);

  blocTest<SearchCubit, SearchState>(
    'emits loading then success, with the trimmed query',
    setUp: () {
      when(() => searchBooks(any())).thenAnswer(
        (_) async => const Right<Failure, BookSearchResult>(
          BookSearchResult(books: <Book>[dune], totalFound: 1),
        ),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.search('  dune  '),
    expect: () => <SearchState>[
      const SearchState(status: SearchStatus.loading, query: 'dune'),
      const SearchState(
        status: SearchStatus.success,
        query: 'dune',
        books: <Book>[dune],
        page: 1,
        totalFound: 1,
      ),
    ],
  );

  blocTest<SearchCubit, SearchState>(
    'emits empty when the search finds nothing',
    setUp: () {
      when(() => searchBooks(any())).thenAnswer(
        (_) async => const Right<Failure, BookSearchResult>(
          BookSearchResult(books: <Book>[], totalFound: 0),
        ),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.search('zzzz'),
    expect: () => <SearchState>[
      const SearchState(status: SearchStatus.loading, query: 'zzzz'),
      const SearchState(status: SearchStatus.empty, query: 'zzzz', page: 1),
    ],
  );

  blocTest<SearchCubit, SearchState>(
    'emits failure and keeps the query so retry can reuse it',
    setUp: () {
      when(() => searchBooks(any())).thenAnswer(
        (_) async => const Left<Failure, BookSearchResult>(NetworkFailure()),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.search('dune'),
    expect: () => <SearchState>[
      const SearchState(status: SearchStatus.loading, query: 'dune'),
      const SearchState(
        status: SearchStatus.failure,
        query: 'dune',
        failure: NetworkFailure(),
      ),
    ],
  );

  blocTest<SearchCubit, SearchState>(
    'shows cached results with the offline flag set',
    setUp: () {
      when(() => searchBooks(any())).thenAnswer(
        (_) async => const Right<Failure, BookSearchResult>(
          BookSearchResult(books: <Book>[dune], totalFound: 1, isFromCache: true),
        ),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.search('dune'),
    expect: () => <SearchState>[
      const SearchState(status: SearchStatus.loading, query: 'dune'),
      const SearchState(
        status: SearchStatus.success,
        query: 'dune',
        books: <Book>[dune],
        page: 1,
        totalFound: 1,
        isFromCache: true,
      ),
    ],
  );

  blocTest<SearchCubit, SearchState>(
    'appends the next page and drops books already in the list',
    setUp: () {
      var call = 0;
      when(() => searchBooks(any())).thenAnswer((_) async {
        call++;
        return call == 1
            ? const Right<Failure, BookSearchResult>(
                BookSearchResult(books: <Book>[dune], totalFound: 3),
              )
            : const Right<Failure, BookSearchResult>(
                BookSearchResult(books: <Book>[dune, messiah], totalFound: 3),
              );
      });
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.search('dune');
      await cubit.loadMore();
    },
    expect: () => <SearchState>[
      const SearchState(status: SearchStatus.loading, query: 'dune'),
      const SearchState(
        status: SearchStatus.success,
        query: 'dune',
        books: <Book>[dune],
        page: 1,
        totalFound: 3,
      ),
      const SearchState(
        status: SearchStatus.loadingMore,
        query: 'dune',
        books: <Book>[dune],
        page: 1,
        totalFound: 3,
      ),
      const SearchState(
        status: SearchStatus.success,
        query: 'dune',
        books: <Book>[dune, messiah],
        page: 2,
        totalFound: 3,
      ),
    ],
  );

  blocTest<SearchCubit, SearchState>(
    'keeps the list and flags the footer when loading more fails',
    setUp: () {
      var call = 0;
      when(() => searchBooks(any())).thenAnswer((_) async {
        call++;
        return call == 1
            ? const Right<Failure, BookSearchResult>(
                BookSearchResult(books: <Book>[dune], totalFound: 3),
              )
            : const Left<Failure, BookSearchResult>(NetworkFailure());
      });
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.search('dune');
      await cubit.loadMore();
    },
    expect: () => <SearchState>[
      const SearchState(status: SearchStatus.loading, query: 'dune'),
      const SearchState(
        status: SearchStatus.success,
        query: 'dune',
        books: <Book>[dune],
        page: 1,
        totalFound: 3,
      ),
      const SearchState(
        status: SearchStatus.loadingMore,
        query: 'dune',
        books: <Book>[dune],
        page: 1,
        totalFound: 3,
      ),
      const SearchState(
        status: SearchStatus.success,
        query: 'dune',
        books: <Book>[dune],
        page: 1,
        totalFound: 3,
        loadMoreFailed: true,
      ),
    ],
  );

  blocTest<SearchCubit, SearchState>(
    'does nothing when there are no more pages',
    setUp: () {
      when(() => searchBooks(any())).thenAnswer(
        (_) async => const Right<Failure, BookSearchResult>(
          BookSearchResult(books: <Book>[dune], totalFound: 1),
        ),
      );
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.search('dune');
      await cubit.loadMore();
    },
    skip: 2,
    expect: () => <SearchState>[],
  );

  blocTest<SearchCubit, SearchState>(
    'reopens the last search on start',
    setUp: () {
      when(() => getLastQuery()).thenAnswer((_) async => 'dune');
      when(() => searchBooks(any())).thenAnswer(
        (_) async => const Right<Failure, BookSearchResult>(
          BookSearchResult(books: <Book>[dune], totalFound: 1),
        ),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.restoreLastSearch(),
    expect: () => <SearchState>[
      const SearchState(status: SearchStatus.loading, query: 'dune'),
      const SearchState(
        status: SearchStatus.success,
        query: 'dune',
        books: <Book>[dune],
        page: 1,
        totalFound: 1,
      ),
    ],
  );

  blocTest<SearchCubit, SearchState>(
    'stays idle on start when no search was saved',
    build: buildCubit,
    act: (cubit) => cubit.restoreLastSearch(),
    expect: () => <SearchState>[],
  );

  blocTest<SearchCubit, SearchState>(
    'clearing the query returns to the intro state',
    setUp: () {
      when(() => searchBooks(any())).thenAnswer(
        (_) async => const Right<Failure, BookSearchResult>(
          BookSearchResult(books: <Book>[dune], totalFound: 1),
        ),
      );
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.search('dune');
      cubit.clear();
    },
    skip: 2,
    expect: () => <SearchState>[const SearchState()],
  );
}
