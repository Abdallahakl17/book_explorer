import 'package:book_explorer/core/error/exceptions.dart';
import 'package:book_explorer/core/error/failures.dart';
import 'package:book_explorer/features/books/data/datasources/book_local_data_source.dart';
import 'package:book_explorer/features/books/data/datasources/book_remote_data_source.dart';
import 'package:book_explorer/features/books/data/models/book_details_model.dart';
import 'package:book_explorer/features/books/data/models/book_model.dart';
import 'package:book_explorer/features/books/data/models/book_search_response_model.dart';
import 'package:book_explorer/features/books/data/repositories/book_repository_impl.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockBookRemoteDataSource extends Mock implements BookRemoteDataSource {}

class MockBookLocalDataSource extends Mock implements BookLocalDataSource {}

void main() {
  late MockBookRemoteDataSource remoteDataSource;
  late MockBookLocalDataSource localDataSource;
  late BookRepositoryImpl repository;

  const response = BookSearchResponseModel(
    totalFound: 2,
    books: <BookModel>[
      BookModel(id: 'OL1W', title: 'Dune'),
      BookModel(id: 'OL2W', title: 'Dune Messiah'),
    ],
  );

  Failure? failureOf(Either<Failure, dynamic> outcome) =>
      outcome.fold((failure) => failure, (_) => null);

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    remoteDataSource = MockBookRemoteDataSource();
    localDataSource = MockBookLocalDataSource();
    repository = BookRepositoryImpl(remoteDataSource, localDataSource);

    when(() => localDataSource.getCachedSearchResult(any()))
        .thenAnswer((_) async => null);
    when(() => localDataSource.saveLastQuery(any())).thenAnswer((_) async {});
    when(
      () => localDataSource.cacheSearchResult(
        query: any(named: 'query'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async {});
  });

  group('searchBooks', () {
    test('returns the first page and caches it', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 1))
          .thenAnswer((_) async => response);

      final outcome = await repository.searchBooks(query: 'dune', page: 1);

      expect(outcome.isRight(), isTrue);
      final result = outcome.getOrElse(() => throw StateError('expected a result'));
      expect(result.books.length, 2);
      expect(result.totalFound, 2);
      expect(result.isFromCache, isFalse);
      verify(() => localDataSource.saveLastQuery('dune')).called(1);
      verify(
        () => localDataSource.cacheSearchResult(
          query: 'dune',
          payload: any(named: 'payload'),
        ),
      ).called(1);
    });

    test('does not cache pages after the first', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 2))
          .thenAnswer((_) async => response);

      await repository.searchBooks(query: 'dune', page: 2);

      verifyNever(
        () => localDataSource.cacheSearchResult(
          query: any(named: 'query'),
          payload: any(named: 'payload'),
        ),
      );
      verifyNever(() => localDataSource.saveLastQuery(any()));
    });

    test('falls back to the cached first page when the device is offline', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 1))
          .thenThrow(const NoConnectionException());
      when(() => localDataSource.getCachedSearchResult('dune'))
          .thenAnswer((_) async => response.toJson());

      final outcome = await repository.searchBooks(query: 'dune', page: 1);

      final result = outcome.getOrElse(() => throw StateError('expected a result'));
      expect(result.isFromCache, isTrue);
      expect(result.books.first.title, 'Dune');
    });

    test('reports a network failure when offline with nothing cached', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 1))
          .thenThrow(const NoConnectionException());
      when(() => localDataSource.getCachedSearchResult('dune'))
          .thenAnswer((_) async => null);

      final outcome = await repository.searchBooks(query: 'dune', page: 1);

      expect(failureOf(outcome), isA<NetworkFailure>());
    });

    test('does not fall back to the cache for pages after the first', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 2))
          .thenThrow(const NoConnectionException());

      final outcome = await repository.searchBooks(query: 'dune', page: 2);

      expect(failureOf(outcome), isA<NetworkFailure>());
      verifyNever(() => localDataSource.getCachedSearchResult(any()));
    });

    test('maps a server error and keeps the status code', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 1))
          .thenThrow(const ServerException('upstream error', statusCode: 503));

      final outcome = await repository.searchBooks(query: 'dune', page: 1);

      final failure = failureOf(outcome);
      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).statusCode, 503);
    });

    test('maps a timeout', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 1))
          .thenThrow(const RequestTimeoutException());

      final outcome = await repository.searchBooks(query: 'dune', page: 1);

      expect(failureOf(outcome), isA<TimeoutFailure>());
    });

    test('maps a malformed response to a parse failure', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 1))
          .thenThrow(const ParseException());

      final outcome = await repository.searchBooks(query: 'dune', page: 1);

      expect(failureOf(outcome), isA<ParseFailure>());
    });

    test('still returns results when writing the cache fails', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 1))
          .thenAnswer((_) async => response);
      when(() => localDataSource.saveLastQuery(any()))
          .thenThrow(const CacheException());

      final outcome = await repository.searchBooks(query: 'dune', page: 1);

      expect(outcome.isRight(), isTrue);
    });

    test('ignores a corrupted cache entry', () async {
      when(() => remoteDataSource.searchBooks(query: 'dune', page: 1))
          .thenThrow(const NoConnectionException());
      when(() => localDataSource.getCachedSearchResult('dune'))
          .thenThrow(const CacheException());

      final outcome = await repository.searchBooks(query: 'dune', page: 1);

      expect(failureOf(outcome), isA<NetworkFailure>());
    });
  });

  group('getBookDetails', () {
    const details = BookDetailsModel(
      id: 'OL1W',
      title: 'Dune',
      description: 'A desert planet.',
      subjects: <String>['Science fiction'],
    );

    test('returns the details', () async {
      when(() => remoteDataSource.getBookDetails('OL1W'))
          .thenAnswer((_) async => details);

      final outcome = await repository.getBookDetails('OL1W');

      final result = outcome.getOrElse(() => throw StateError('expected details'));
      expect(result.title, 'Dune');
      expect(result.description, 'A desert planet.');
    });

    test('maps a missing work to a not found failure', () async {
      when(() => remoteDataSource.getBookDetails('OL404W'))
          .thenThrow(const NotFoundException());

      final outcome = await repository.getBookDetails('OL404W');

      expect(failureOf(outcome), isA<NotFoundFailure>());
    });
  });

  group('getLastQuery', () {
    test('returns the stored query', () async {
      when(() => localDataSource.getLastQuery()).thenAnswer((_) async => 'dune');

      expect(await repository.getLastQuery(), 'dune');
    });

    test('returns null when the cache cannot be read', () async {
      when(() => localDataSource.getLastQuery()).thenThrow(const CacheException());

      expect(await repository.getLastQuery(), isNull);
    });
  });
}
