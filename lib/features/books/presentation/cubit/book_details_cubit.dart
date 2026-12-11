import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/get_book_details.dart';
import 'book_details_state.dart';

@injectable
class BookDetailsCubit extends Cubit<BookDetailsState> {
  BookDetailsCubit(this._getBookDetails) : super(const BookDetailsState());

  final GetBookDetails _getBookDetails;

  Future<void> load(String workId) async {
    emit(const BookDetailsState(status: BookDetailsStatus.loading));

    final result = await _getBookDetails(workId);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        BookDetailsState(status: BookDetailsStatus.failure, failure: failure),
      ),
      (details) => emit(
        BookDetailsState(status: BookDetailsStatus.success, details: details),
      ),
    );
  }
}
