/// Low level exceptions thrown by data sources.
///
/// They never reach the presentation layer: the repository maps each one to a
/// [Failure] and returns it inside an `Either`.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});

  final int? statusCode;
}

final class NoConnectionException extends AppException {
  const NoConnectionException([super.message = 'No internet connection.']);
}

final class RequestTimeoutException extends AppException {
  const RequestTimeoutException([super.message = 'The request timed out.']);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'The requested resource was not found.']);
}

final class ParseException extends AppException {
  const ParseException([super.message = 'The response could not be parsed.']);
}

final class CacheException extends AppException {
  const CacheException([super.message = 'The local cache could not be read or written.']);
}
