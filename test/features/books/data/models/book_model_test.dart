import 'package:book_explorer/features/books/data/models/book_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BookModel.tryFromJson', () {
    test('reads a full search document', () {
      final book = BookModel.tryFromJson(<String, dynamic>{
        'key': '/works/OL82563W',
        'title': 'Harry Potter and the Philosopher\'s Stone',
        'author_name': <String>['J. K. Rowling'],
        'first_publish_year': 1997,
        'cover_i': 15155833,
        'edition_count': 401,
        'ratings_average': 4.25,
        'ratings_count': 120,
      });

      expect(book, isNotNull);
      expect(book!.id, 'OL82563W');
      expect(book.title, 'Harry Potter and the Philosopher\'s Stone');
      expect(book.authors, <String>['J. K. Rowling']);
      expect(book.firstPublishYear, 1997);
      expect(book.coverId, 15155833);
      expect(book.editionCount, 401);
      expect(book.averageRating, 4.25);
      expect(book.ratingCount, 120);
    });

    test('fills in defaults for a document with only a key and a title', () {
      final book = BookModel.tryFromJson(<String, dynamic>{
        'key': '/works/OL1W',
        'title': 'Minimal',
      });

      expect(book, isNotNull);
      expect(book!.authors, isEmpty);
      expect(book.firstPublishYear, isNull);
      expect(book.coverId, isNull);
      expect(book.editionCount, 0);
      expect(book.averageRating, isNull);
    });

    test('accepts numbers that arrive as doubles', () {
      final book = BookModel.tryFromJson(<String, dynamic>{
        'key': '/works/OL2W',
        'title': 'Numeric',
        'first_publish_year': 1997.0,
        'cover_i': 42.0,
        'edition_count': 3.0,
      });

      expect(book!.firstPublishYear, 1997);
      expect(book.coverId, 42);
      expect(book.editionCount, 3);
    });

    test('returns null when the document has no usable title', () {
      expect(
        BookModel.tryFromJson(<String, dynamic>{'key': '/works/OL3W'}),
        isNull,
      );
      expect(
        BookModel.tryFromJson(<String, dynamic>{'key': '/works/OL4W', 'title': '   '}),
        isNull,
      );
    });

    test('returns null when the document has no key', () {
      expect(
        BookModel.tryFromJson(<String, dynamic>{'title': 'Orphan'}),
        isNull,
      );
    });

    test('survives a round trip through toJson', () {
      final original = BookModel.tryFromJson(<String, dynamic>{
        'key': '/works/OL5W',
        'title': 'Round Trip',
        'author_name': <String>['A. Author'],
        'first_publish_year': 2001,
        'cover_i': 7,
        'edition_count': 2,
        'ratings_average': 3.5,
        'ratings_count': 8,
      });

      final restored = BookModel.tryFromJson(original!.toJson());

      expect(restored, equals(original));
    });
  });
}
