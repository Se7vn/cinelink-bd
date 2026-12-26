import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/media_item.dart';

class StorageService {
  static const _kIsBangla = 'is_bangla';
  static const _kWatchlist = 'watchlist_ids';
  static const _kWatched = 'watched_ids';
  static const _kCustomStreams = 'custom_streams';
  static const _kTmdbKey = 'tmdb_api_key';
  static const _kPositions = 'playback_positions';

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get isBangla => _prefs.getBool(_kIsBangla) ?? true;
  Future<void> setIsBangla(bool value) => _prefs.setBool(_kIsBangla, value);

  Set<String> get watchlistIds =>
      (_prefs.getStringList(_kWatchlist) ?? const []).toSet();
  Future<void> setWatchlistIds(Set<String> ids) =>
      _prefs.setStringList(_kWatchlist, ids.toList());

  Set<String> get watchedIds =>
      (_prefs.getStringList(_kWatched) ?? const []).toSet();
  Future<void> setWatchedIds(Set<String> ids) =>
      _prefs.setStringList(_kWatched, ids.toList());

  List<CustomStreamItem> get customStreams =>
      CustomStreamItem.decodeList(_prefs.getString(_kCustomStreams));
  Future<void> setCustomStreams(List<CustomStreamItem> items) =>
      _prefs.setString(_kCustomStreams, CustomStreamItem.encodeList(items));

  String get tmdbApiKey => _prefs.getString(_kTmdbKey) ?? '';
  Future<void> setTmdbApiKey(String key) =>
      _prefs.setString(_kTmdbKey, key.trim());

  Map<String, int> get playbackPositions {
    final raw = _prefs.getString(_kPositions);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  Future<void> setPlaybackPositions(Map<String, int> positions) =>
      _prefs.setString(_kPositions, jsonEncode(positions));

  Future<void> clearAll() async {
    await _prefs.remove(_kWatchlist);
    await _prefs.remove(_kWatched);
    await _prefs.remove(_kCustomStreams);
    await _prefs.remove(_kPositions);
  }
}
