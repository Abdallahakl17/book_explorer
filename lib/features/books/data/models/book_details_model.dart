import '../../domain/entities/book_details.dart';

/// JSON mapping for `GET /works/{id}.json`.
class BookDetailsModel extends BookDetails {
  const BookDetailsModel({
    required super.id,
    required super.title,
    super.description,
    super.subjects,
  });

  /// Open Library stores `description` either as a plain string or as an
  /// object such as `{"type": "/type/text", "value": "..."}`. Both shapes are
  /// handled here.
  factory BookDetailsModel.fromJson(Map<String, dynamic> json, {required String id}) {
    final title = json['title'];
    return BookDetailsModel(
      id: id,
      title: title is String && title.trim().isNotEmpty ? title.trim() : id,
      description: cleanDescription(json['description']),
      subjects: _cleanSubjects(json['subjects']),
    );
  }

  /// Turns either description shape into plain text, and strips the
  /// `([source][1])` markers that some Open Library records carry.
  static String? cleanDescription(Object? raw) {
    final String? text;
    if (raw is String) {
      text = raw;
    } else if (raw is Map) {
      final value = raw['value'];
      text = value is String ? value : null;
    } else {
      text = null;
    }
    if (text == null) return null;

    final cleaned = text
        .replaceAll(RegExp(r'\s*\(\[source\]\[\d+\]\)'), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    return cleaned.isEmpty ? null : cleaned;
  }

  /// Subjects arrive as a long, noisy list. Entries such as
  /// `series:Harry_Potter` are internal tags rather than readable subjects, so
  /// they are dropped, duplicates are removed and the list is capped.
  static List<String> _cleanSubjects(Object? raw) {
    if (raw is! List) return const <String>[];
    final seen = <String>{};
    final subjects = <String>[];
    for (final item in raw) {
      if (item is! String) continue;
      final subject = item.trim();
      if (subject.isEmpty || subject.contains(':')) continue;
      if (!seen.add(subject.toLowerCase())) continue;
      subjects.add(subject);
      if (subjects.length == 12) break;
    }
    return List<String>.unmodifiable(subjects);
  }
}
