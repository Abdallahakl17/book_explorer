import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/book_details.dart';
import '../../domain/entities/book_search_result.dart';
import '../../domain/repositories/book_repository.dart';
import '../datasources/book_local_data_source.dart';
import '../datasources/book_remote_data_source.dart';
import '../models/book_search_response_model.dart';

@LazySingleton(as: BookRepository)
class BookRepositoryImpl implements BookRepository {
  const BookRepositoryImpl(this._remoteDataSource, this._localDataSource);

  final BookRemoteDataSource _remoteDataSource;
  final BookLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, BookSearchResult>> searchBooks({
    required String query,
    required int page,
  }) async {
    try {
      final response = await _remoteDataSource.searchBooks(query: query, page: page);
      if (page == 1) {
        await _cacheFirstPage(query: query, response: response);
      }
      return Right(
        BookSearchResult(books: response.books, totalFound: response.totalFound),
      );
    } on NoConnectionException {
      return _cacheOr(query: query, page: page, failure: const NetworkFailure());
    } on RequestTimeoutException {
      return _cacheOr(query: query, page: page, failure: const TimeoutFailure());
    } on ServerException catch (error) {
      return _cacheOr(
        query: query,
        page: page,
        failure: ServerFailure(error.message, statusCode: error.statusCode),
      );
    } on NotFoundException {
      return const Left(NotFoundFailure());
    } on ParseException catch (error) {
      return Left(ParseFailure(error.message));
    }
  }

  @override
  Future<Either<Failure, BookDetails>> getBookDetails(String workId) async {
    try {
      final details = await _remoteDataSource.getBookDetails(workId);
      return Right(details);
    } on NotFoundException {
      return const Left(NotFoundFailure());
    } on NoConnectionException {
      return const Left(NetworkFailure());
    } on RequestTimeoutException {
      return const Left(TimeoutFailure());
    } on ServerException catch (error) {
      return Left(ServerFailure(error.message, statusCode: error.statusCode));
    } on ParseException catch (error) {
      return Left(ParseFailure(error.message));
    }
  }

  @override
  Future<String?> getLastQuery() async {
    try {
      return await _localDataSource.getLastQuery();
    } on CacheException {
      return null;
    }
  }

  /// Only the first page is cached: it is what the app opens on, and it keeps
  /// the stored payload small. Later pages stay online only.
  Future<void> _cacheFirstPage({
    required String query,
    required BookSearchResponseModel response,
  }) async {
    try {
      await _localDataSource.saveLastQuery(query);
      await _localDataSource.cacheSearchResult(query: query, payload: response.toJson());
    } on CacheException {
      // Caching is best effort: a failed write must never fail a good response.
    }
  }

  Future<Either<Failure, BookSearchResult>> _cacheOr({
    required String query,
    required int page,
    required Failure failure,
  }) async {
    if (page != 1) return Left(failure);
    final cached = await _readCachedPage(query);
    return cached == null ? Left(failure) : Right(cached);
  }

  Future<BookSearchResult?> _readCachedPage(String query) async {
    try {
      final payload = await _localDataSource.getCachedSearchResult(query);
      if (payload == null) return null;
      final response = BookSearchResponseModel.fromJson(payload);
      return BookSearchResult(
        books: response.books,
        totalFound: response.totalFound,
        isFromCache: true,
      );
    } on CacheException {
      return null;
    } on FormatException {
      return null;
    }
  }
}
