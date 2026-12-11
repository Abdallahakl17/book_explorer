import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/book_details.dart';
import '../repositories/book_repository.dart';

@injectable
class GetBookDetails {
  const GetBookDetails(this._repository);

  final BookRepository _repository;

  Future<Either<Failure, BookDetails>> call(String workId) async {
    final id = workId.trim();
    if (id.isEmpty) {
      return const Left(NotFoundFailure('A book id is required.'));
    }
    return _repository.getBookDetails(id);
  }
}
