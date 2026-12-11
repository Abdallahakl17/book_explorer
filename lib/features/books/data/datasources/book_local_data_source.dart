import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';

abstract class BookLocalDataSource {
  Future<Map<String, dynamic>?> getCachedSearchResult(String query);

  Future<void> cacheSearchResult({
    required String query,
    required Map<String, dynamic> payload,
  });

  Future<String?> getLastQuery();

  Future<void> saveLastQuery(String query);
}

/// Stores the first page of each search on the device, so the last search is
/// still readable when the phone is offline or the API is down.
@LazySingleton(as: BookLocalDataSource)
class BookLocalDataSourceImpl implements BookLocalDataSource {
  const BookLocalDataSourceImpl(this._preferences);

  final SharedPreferences _preferences;

  static const String _lastQueryKey = 'last_search_query';
  static const String _cacheKeyPrefix = 'search_cache_';
  static const String _cachedQueriesKey = 'cached_search_queries';
  static const int _maxCachedQueries = 10;

  @override
  Future<Map<String, dynamic>?> getCachedSearchResult(String query) async {
    final key = _keyFor(query);
    final raw = _preferences.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      await _preferences.remove(key);
      throw const CacheException('The cached search result has an unexpected shape.');
    } on FormatException {
      await _preferences.remove(key);
      throw const CacheException('The cached search result is corrupted.');
    }
  }

  @override
  Future<void> cacheSearchResult({
    required String query,
    required Map<String, dynamic> payload,
  }) async {
    final key = _keyFor(query);
    final saved = await _preferences.setString(key, jsonEncode(payload));
    if (!saved) {
      throw const CacheException('The search result could not be written to the cache.');
    }
    await _rememberCachedKey(key);
  }

  @override
  Future<String?> getLastQuery() async => _preferences.getString(_lastQueryKey);

  @override
  Future<void> saveLastQuery(String query) async {
    final saved = await _preferences.setString(_lastQueryKey, query);
    if (!saved) {
      throw const CacheException('The last search query could not be saved.');
    }
  }

  /// Keeps at most [_maxCachedQueries] searches on disk and deletes the rest.
  Future<void> _rememberCachedKey(String key) async {
    final keys = _preferences.getStringList(_cachedQueriesKey) ?? <String>[];
    final updated = <String>[key, ...keys.where((item) => item != key)];
    for (final stale in updated.skip(_maxCachedQueries)) {
      await _preferences.remove(stale);
    }
    await _preferences.setStringList(
      _cachedQueriesKey,
      updated.take(_maxCachedQueries).toList(growable: false),
    );
  }

  String _keyFor(String query) => '$_cacheKeyPrefix${query.trim().toLowerCase()}';
}
