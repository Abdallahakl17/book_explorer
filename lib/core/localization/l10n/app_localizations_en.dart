// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Book Explorer';

  @override
  String get searchHint => 'Search by title or author';

  @override
  String get searchAction => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get introTitle => 'Find your next read';

  @override
  String get introMessage =>
      'Search the Open Library catalogue by book title or author. Every result opens with its cover, publication year and description.';

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get noResultsTitle => 'No books found';

  @override
  String get noResultsMessage =>
      'Try a different title, or search by the author\'s name.';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorNetwork =>
      'You appear to be offline. Check your connection and try again.';

  @override
  String get errorTimeout =>
      'The server took too long to answer. Please try again.';

  @override
  String get errorServer =>
      'The catalogue is having trouble right now. Please try again.';

  @override
  String get errorNotFound => 'That book could not be found.';

  @override
  String get errorInvalidQuery => 'Type at least two characters to search.';

  @override
  String get errorCache => 'The saved results could not be read.';

  @override
  String get errorParse =>
      'The catalogue sent something that could not be read.';

  @override
  String get errorUnexpected =>
      'Something unexpected happened. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get offlineNotice => 'Showing saved results. You are offline.';

  @override
  String get aboutBook => 'About this book';

  @override
  String get noDescription => 'No description is available for this book yet.';

  @override
  String get subjects => 'Subjects';

  @override
  String firstPublished(String year) {
    return 'First published in $year';
  }

  @override
  String editionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count editions',
      one: '1 edition',
      zero: 'No editions listed',
    );
    return '$_temp0';
  }

  @override
  String ratingValue(String rating) {
    return '$rating out of 5';
  }

  @override
  String ratingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '1 rating',
      zero: 'No ratings yet',
    );
    return '$_temp0';
  }

  @override
  String byAuthor(String authors) {
    return 'by $authors';
  }

  @override
  String get unknownAuthor => 'Author unknown';

  @override
  String get loadMoreError => 'Could not load more results.';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get cancel => 'Cancel';
}
