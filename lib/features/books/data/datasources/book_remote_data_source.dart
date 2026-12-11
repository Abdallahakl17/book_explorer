import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/book_details_model.dart';
import '../models/book_search_response_model.dart';

abstract class BookRemoteDataSource {
  Future<BookSearchResponseModel> searchBooks({
    required String query,
    required int page,
  });

  Future<BookDetailsModel> getBookDetails(String workId);
}

@LazySingleton(as: BookRemoteDataSource)
class BookRemoteDataSourceImpl implements BookRemoteDataSource {
  const BookRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<BookSearchResponseModel> searchBooks({
    required String query,
    required int page,
  }) {
    return _guard(() async {
      final response = await _dio.get<Object?>(
        ApiConstants.searchPath,
        queryParameters: <String, dynamic>{
          'q': query,
          'page': page,
          'limit': ApiConstants.pageSize,
          'fields': ApiConstants.searchFields,
        },
      );
      return BookSearchResponseModel.fromJson(_asJsonMap(response.data));
    });
  }

  @override
  Future<BookDetailsModel> getBookDetails(String workId) {
    return _guard(() async {
      final response = await _dio.get<Object?>('${ApiConstants.worksPath}/$workId.json');
      return BookDetailsModel.fromJson(_asJsonMap(response.data), id: workId);
    });
  }

  /// Translates transport errors into the app's own exceptions, so nothing
  /// above this layer depends on `dio`.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw ParseException(error.message);
    }
  }

  Map<String, dynamic> _asJsonMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const ParseException('The API returned an unexpected payload.');
  }

  AppException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const RequestTimeoutException();
      case DioExceptionType.connectionError:
        return const NoConnectionException();
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 404) return const NotFoundException();
        return ServerException(
          'The server responded with status $statusCode.',
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return const ServerException('The request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ServerException('The server certificate could not be verified.');
      case DioExceptionType.unknown:
        return const NoConnectionException(
          'The request failed before a response was received.',
        );
    }
  }
}
