import 'package:book_explorer/core/error/failures.dart';
import 'package:book_explorer/features/books/domain/entities/book.dart';
import 'package:book_explorer/features/books/domain/entities/book_search_result.dart';
import 'package:book_explorer/features/books/domain/repositories/book_repository.dart';
import 'package:book_explorer/features/books/domain/usecases/search_books.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockBookRepository extends Mock implements BookRepository {}

void main() {
  late MockBookRepository repository;
  late SearchBooks searchBooks;

  const result = BookSearchResult(
    books: <Book>[Book(id: 'OL1W', title: 'Dune')],
    totalFound: 1,
  );

  setUp(() {
    repository = MockBookRepository();
    searchBooks = SearchBooks(repository);
  });

  test('trims the query before asking the repository', () async {
    when(() => repository.searchBooks(query: 'dune', page: 1))
        .thenAnswer((_) async => const Right(result));

    final outcome = await searchBooks(
      const SearchBooksParams(query: '   dune   '),
    );

    expect(outcome, const Right<Failure, BookSearchResult>(result));
    verify(() => repository.searchBooks(query: 'dune', page: 1)).called(1);
  });

  test('rejects a query shorter than two characters without a network call', () async {
    final outcome = await searchBooks(const SearchBooksParams(query: ' a '));

    expect(outcome.isLeft(), isTrue);
    expect(outcome.fold((failure) => failure, (_) => null), isA<InvalidQueryFailure>());
    verifyNever(() => repository.searchBooks(query: any(named: 'query'), page: any(named: 'page')));
  });

  test('rejects a page number below one', () async {
    final outcome = await searchBooks(
      const SearchBooksParams(query: 'dune', page: 0),
    );

    expect(outcome.fold((failure) => failure, (_) => null), isA<UnexpectedFailure>());
    verifyNever(() => repository.searchBooks(query: any(named: 'query'), page: any(named: 'page')));
  });

  test('passes the requested page through to the repository', () async {
    when(() => repository.searchBooks(query: 'dune', page: 3))
        .thenAnswer((_) async => const Right(result));

    await searchBooks(const SearchBooksParams(query: 'dune', page: 3));

    verify(() => repository.searchBooks(query: 'dune', page: 3)).called(1);
  });

  test('returns a repository failure unchanged', () async {
    when(() => repository.searchBooks(query: 'dune', page: 1))
        .thenAnswer((_) async => const Left<Failure, BookSearchResult>(NetworkFailure()));

    final outcome = await searchBooks(const SearchBooksParams(query: 'dune'));

    expect(outcome.fold((failure) => failure, (_) => null), isA<NetworkFailure>());
  });
}
