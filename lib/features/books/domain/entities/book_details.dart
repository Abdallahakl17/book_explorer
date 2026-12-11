import 'package:equatable/equatable.dart';

/// The extra information shown on the details screen. Open Library does not
/// have a description for every work, so [description] is nullable and the UI
/// shows an empty state when it is missing.
class BookDetails extends Equatable {
  const BookDetails({
    required this.id,
    required this.title,
    this.description,
    this.subjects = const <String>[],
  });

  final String id;
  final String title;
  final String? description;
  final List<String> subjects;

  @override
  List<Object?> get props => [id, title, description, subjects];
}
