import 'package:flutter/foundation.dart';
import '../data/catalog_data.dart';
import '../models/media_item.dart';
import '../services/storage_service.dart';
import '../services/tmdb_service.dart';

class AppController extends ChangeNotifier {
  AppController(this._storage, this._tmdb);

  final StorageService _storage;
  final TmdbService _tmdb;

  bool _isBangla = true;
  Set<String> _watchlistIds = {};
  Set<String> _watchedIds = {};
  List<CustomStreamItem> _customStreams = [];
  Map<String, int> _positions = {};
  String _tmdbApiKey = '';

  List<MediaItem> _tmdbTrending = [];
  List<MediaItem> _tmdbSearchResults = [];
  bool _loadingTmdb = false;
  String? _tmdbError;

  bool get isBangla => _isBangla;
  AppStrings get s => AppStrings(_isBangla);
  Set<String> get watchlistIds => _watchlistIds;
  Set<String> get watchedIds => _watchedIds;
  List<CustomStreamItem> get customStreams => _customStreams;
  Map<String, int> get positions => _positions;
  String get tmdbApiKey => _tmdbApiKey;
  bool get hasTmdbKey => _tmdbApiKey.isNotEmpty;

  List<MediaItem> get builtInCatalog => CatalogData.items;
  List<MediaItem> get tmdbTrending => _tmdbTrending;
  List<MediaItem> get tmdbSearchResults => _tmdbSearchResults;
  bool get loadingTmdb => _loadingTmdb;
  String? get tmdbError => _tmdbError;

  List<MediaItem> get allKnownItems {
    final map = <String, MediaItem>{};
    for (final item in builtInCatalog) {
      map[item.id] = item;
    }
    for (final item in _tmdbTrending) {
      map[item.id] = item;
    }
    for (final item in _tmdbSearchResults) {
      map[item.id] = item;
    }
    return map.values.toList();
  }

  List<MediaItem> get openCinemaItems =>
      builtInCatalog.where((e) => e.isFreeStreamable).toList();

  List<MediaItem> get guideShowcaseItems =>
      builtInCatalog.where((e) => !e.isFreeStreamable).toList();

  List<MediaItem> get continueWatchingItems => builtInCatalog
      .where((e) => e.isFreeStreamable && (_positions[e.id] ?? 0) > 5)
      .toList();

  Future<void> init() async {
    await _storage.init();
    _isBangla = _storage.isBangla;
    _watchlistIds = _storage.watchlistIds;
    _watchedIds = _storage.watchedIds;
    _customStreams = _storage.customStreams;
    _positions = _storage.playbackPositions;
    _tmdbApiKey = _storage.tmdbApiKey;
    notifyListeners();

    if (_tmdbApiKey.isNotEmpty) {
      await loadTmdbTrending();
    }
  }

  Future<void> toggleLanguage() async {
    _isBangla = !_isBangla;
    await _storage.setIsBangla(_isBangla);
    notifyListeners();
  }

  Future<void> setLanguage(bool bn) async {
    if (_isBangla == bn) return;
    _isBangla = bn;
    await _storage.setIsBangla(_isBangla);
    notifyListeners();
  }

  bool isInWatchlist(String id) => _watchlistIds.contains(id);
  bool isWatched(String id) => _watchedIds.contains(id);

  Future<void> toggleWatchlist(String id) async {
    if (_watchlistIds.contains(id)) {
      _watchlistIds.remove(id);
    } else {
      _watchlistIds.add(id);
    }
    await _storage.setWatchlistIds(_watchlistIds);
    notifyListeners();
  }

  Future<void> toggleWatched(String id) async {
    if (_watchedIds.contains(id)) {
      _watchedIds.remove(id);
    } else {
      _watchedIds.add(id);
    }
    await _storage.setWatchedIds(_watchedIds);
    notifyListeners();
  }

  int savedPositionSeconds(String id) => _positions[id] ?? 0;

  Future<void> savePositionSeconds(String id, int seconds) async {
    if (seconds < 0) return;
    _positions[id] = seconds;
    await _storage.setPlaybackPositions(_positions);
    notifyListeners();
  }

  Future<CustomStreamItem> addCustomStream({
    required String title,
    required String url,
    required bool isLocalFile,
  }) async {
    final item = CustomStreamItem(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim().isEmpty
          ? (isBangla ? 'আমার ভিডিও' : 'My Video')
          : title.trim(),
      url: url.trim(),
      isLocalFile: isLocalFile,
      addedAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
    _customStreams = [item, ..._customStreams];
    await _storage.setCustomStreams(_customStreams);
    notifyListeners();
    return item;
  }

  Future<void> deleteCustomStream(String id) async {
    _customStreams.removeWhere((e) => e.id == id);
    await _storage.setCustomStreams(_customStreams);
    notifyListeners();
  }

  Future<bool> saveAndLoadTmdbKey(String key) async {
    final trimmed = key.trim();
    _tmdbApiKey = trimmed;
    await _storage.setTmdbApiKey(trimmed);
    if (trimmed.isEmpty) {
      _tmdbTrending = [];
      _tmdbSearchResults = [];
      _tmdbError = null;
      notifyListeners();
      return true;
    }
    return loadTmdbTrending();
  }

  Future<bool> loadTmdbTrending() async {
    if (_tmdbApiKey.isEmpty) return false;
    _loadingTmdb = true;
    _tmdbError = null;
    notifyListeners();
    try {
      final list = await _tmdb.fetchTrending(_tmdbApiKey);
      _tmdbTrending = list;
      _loadingTmdb = false;
      notifyListeners();
      return true;
    } catch (_) {
      _tmdbError = s.tmdbErrorMsg;
      _loadingTmdb = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> searchTmdb(String query) async {
    if (_tmdbApiKey.isEmpty || query.trim().isEmpty) {
      _tmdbSearchResults = [];
      notifyListeners();
      return;
    }
    _loadingTmdb = true;
    _tmdbError = null;
    notifyListeners();
    try {
      _tmdbSearchResults = await _tmdb.search(_tmdbApiKey, query);
    } catch (_) {
      _tmdbError = s.tmdbErrorMsg;
    }
    _loadingTmdb = false;
    notifyListeners();
  }

  Future<String?> resolveTrailerUrl(MediaItem item) async {
    if (item.isTmdb && _tmdbApiKey.isNotEmpty) {
      final official =
          await _tmdb.fetchOfficialTrailerUrl(_tmdbApiKey, item.id);
      if (official != null) return official;
    }
    return item.trailerUrl;
  }

  Future<void> resetLocalData() async {
    await _storage.clearAll();
    _watchlistIds = {};
    _watchedIds = {};
    _customStreams = [];
    _positions = {};
    notifyListeners();
  }
}
