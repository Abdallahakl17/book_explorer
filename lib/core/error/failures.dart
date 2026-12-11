import 'package:equatable/equatable.dart';

/// Domain level errors returned by repositories.
///
/// [message] is a developer facing detail used in logs and tests. The UI never
/// shows it: it switches on the failure type and shows a localized string, so
/// no English text leaks into the Arabic build.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'The request timed out.']);
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'The requested resource was not found.']);
}

final class InvalidQueryFailure extends Failure {
  const InvalidQueryFailure([super.message = 'The search query is too short.']);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'The local cache could not be read.']);
}

final class ParseFailure extends Failure {
  const ParseFailure([super.message = 'The response could not be parsed.']);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something went wrong.']);
}
