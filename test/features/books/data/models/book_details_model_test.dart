import 'package:book_explorer/features/books/data/models/book_details_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BookDetailsModel.cleanDescription', () {
    test('keeps a plain string description', () {
      expect(
        BookDetailsModel.cleanDescription('A short description.'),
        'A short description.',
      );
    });

    test('reads the value of the object shape the API sometimes returns', () {
      expect(
        BookDetailsModel.cleanDescription(<String, dynamic>{
          'type': '/type/text',
          'value': 'Stored as an object.',
        }),
        'Stored as an object.',
      );
    });

    test('returns null when there is no description at all', () {
      expect(BookDetailsModel.cleanDescription(null), isNull);
      expect(BookDetailsModel.cleanDescription('   '), isNull);
      expect(BookDetailsModel.cleanDescription(<String, dynamic>{'type': '/type/text'}), isNull);
      expect(BookDetailsModel.cleanDescription(<int>[1, 2, 3]), isNull);
    });

    test('strips the source markers some records carry', () {
      expect(
        BookDetailsModel.cleanDescription(
          'A real description of the book. ([source][1])',
        ),
        'A real description of the book.',
      );
    });

    test('collapses runs of blank lines', () {
      expect(
        BookDetailsModel.cleanDescription('First.\n\n\n\nSecond.'),
        'First.\n\nSecond.',
      );
    });
  });

  group('BookDetailsModel.fromJson', () {
    test('maps title, description and subjects', () {
      final details = BookDetailsModel.fromJson(
        <String, dynamic>{
          'title': 'Fantastic Mr Fox',
          'description': 'A clever fox outsmarts three farmers.',
          'subjects': <String>['Foxes', 'Animals', 'Fiction'],
        },
        id: 'OL45804W',
      );

      expect(details.id, 'OL45804W');
      expect(details.title, 'Fantastic Mr Fox');
      expect(details.description, 'A clever fox outsmarts three farmers.');
      expect(details.subjects, <String>['Foxes', 'Animals', 'Fiction']);
    });

    test('drops internal tags, duplicates and overflow subjects', () {
      final details = BookDetailsModel.fromJson(
        <String, dynamic>{
          'title': 'Tagged',
          'subjects': <String>[
            'series:Harry_Potter',
            'Magic',
            'magic',
            '  Magic  ',
            'Witches',
            'place:Hogwarts',
            ...List<String>.generate(20, (index) => 'Subject $index'),
          ],
        },
        id: 'OL9W',
      );

      expect(details.subjects, isNot(contains('series:Harry_Potter')));
      expect(details.subjects, isNot(contains('place:Hogwarts')));
      expect(
        details.subjects.where((subject) => subject.toLowerCase() == 'magic').length,
        1,
      );
      expect(details.subjects.length, lessThanOrEqualTo(12));
    });

    test('falls back to the work id when the title is missing', () {
      final details = BookDetailsModel.fromJson(<String, dynamic>{}, id: 'OL7W');

      expect(details.title, 'OL7W');
      expect(details.description, isNull);
      expect(details.subjects, isEmpty);
    });
  });
}
