import 'package:injectable/injectable.dart';

import '../repositories/book_repository.dart';

/// Reads the last search the user ran, so the app can reopen on it instead of
/// a blank screen.
@injectable
class GetLastQuery {
  const GetLastQuery(this._repository);

  final BookRepository _repository;

  Future<String?> call() => _repository.getLastQuery();
}
