import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/book_details.dart';

enum BookDetailsStatus { initial, loading, success, failure }

class BookDetailsState extends Equatable {
  const BookDetailsState({
    this.status = BookDetailsStatus.initial,
    this.details,
    this.failure,
  });

  final BookDetailsStatus status;
  final BookDetails? details;
  final Failure? failure;

  @override
  List<Object?> get props => [status, details, failure];
}
