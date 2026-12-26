import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/media_item.dart';

class TmdbService {
  static const _base = 'https://api.themoviedb.org/3';
  static const _imgW500 = 'https://image.tmdb.org/t/p/w500';
  static const _imgW780 = 'https://image.tmdb.org/t/p/w780';

  static const Map<int, String> _genreNamesEn = {
    28: 'Action',
    12: 'Adventure',
    16: 'Animation',
    35: 'Comedy',
    80: 'Crime',
    99: 'Documentary',
    18: 'Drama',
    10751: 'Family',
    14: 'Fantasy',
    36: 'History',
    27: 'Horror',
    10402: 'Music',
    9648: 'Mystery',
    10749: 'Romance',
    878: 'Sci-Fi',
    53: 'Thriller',
    10752: 'War',
    37: 'Western',
    10759: 'Action & Adventure',
    10765: 'Sci-Fi & Fantasy',
  };

  Future<List<MediaItem>> fetchTrending(String apiKey) async {
    final uri = Uri.parse('$_base/trending/all/week?api_key=$apiKey');
    final resp = await http.get(uri).timeout(const Duration(seconds: 12));
    if (resp.statusCode != 200) {
      throw Exception('TMDB error ${resp.statusCode}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>? ?? []);
    return _mapResults(results);
  }

  Future<List<MediaItem>> search(String apiKey, String query) async {
    final encoded = Uri.encodeQueryComponent(query.trim());
    final uri = Uri.parse(
      '$_base/search/multi?api_key=$apiKey&query=$encoded&include_adult=false',
    );
    final resp = await http.get(uri).timeout(const Duration(seconds: 12));
    if (resp.statusCode != 200) {
      throw Exception('TMDB search error ${resp.statusCode}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>? ?? []);
    return _mapResults(results);
  }

  Future<String?> fetchOfficialTrailerUrl(
    String apiKey,
    String tmdbItemId,
  ) async {
    // Expected id format: tmdb_movie_123 or tmdb_tv_123
    final parts = tmdbItemId.split('_');
    if (parts.length < 3) return null;
    final type = parts[1] == 'tv' ? 'tv' : 'movie';
    final numericId = parts[2];
    final uri = Uri.parse('$_base/$type/$numericId/videos?api_key=$apiKey');
    try {
      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final videos = (data['results'] as List<dynamic>? ?? []);
      for (final raw in videos) {
        if (raw is! Map<String, dynamic>) continue;
        final site = raw['site'] as String?;
        final key = raw['key'] as String?;
        final vType = raw['type'] as String?;
        if (site == 'YouTube' && key != null && key.isNotEmpty) {
          if (vType == 'Trailer') {
            return 'https://www.youtube.com/watch?v=$key';
          }
        }
      }
      for (final raw in videos) {
        if (raw is! Map<String, dynamic>) continue;
        final site = raw['site'] as String?;
        final key = raw['key'] as String?;
        if (site == 'YouTube' && key != null && key.isNotEmpty) {
          return 'https://www.youtube.com/watch?v=$key';
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  List<MediaItem> _mapResults(List<dynamic> results) {
    final items = <MediaItem>[];
    for (final raw in results) {
      if (raw is! Map<String, dynamic>) continue;
      final mType = (raw['media_type'] as String?) ?? 'movie';
      if (mType != 'movie' && mType != 'tv') continue;

      final id = raw['id']?.toString() ?? '';
      if (id.isEmpty) continue;

      final title =
          (raw['title'] ?? raw['name'] ?? raw['original_title'] ?? 'Untitled')
              .toString();
      final dateStr =
          (raw['release_date'] ?? raw['first_air_date'] ?? '').toString();
      final year = dateStr.length >= 4
          ? (int.tryParse(dateStr.substring(0, 4)) ?? 0)
          : 0;
      final vote = (raw['vote_average'] as num?)?.toDouble() ?? 0.0;
      final overview = (raw['overview'] as String? ?? '').trim();
      final posterPath = raw['poster_path'] as String?;
      final backdropPath = raw['backdrop_path'] as String?;
      final genreIds = (raw['genre_ids'] as List<dynamic>? ?? [])
          .whereType<num>()
          .map((n) => _genreNamesEn[n.toInt()])
          .whereType<String>()
          .take(3)
          .toList();

      final lang = (raw['original_language'] as String? ?? '').toLowerCase();
      String category = 'hollywood';
      if (mType == 'tv') {
        category = 'series';
      } else if (lang == 'bn') {
        category = 'bangla';
      } else if (lang == 'hi' || lang == 'ta' || lang == 'te') {
        category = 'hindi';
      } else if (lang == 'ja' || genreIds.contains('Animation')) {
        category = 'anime';
      }

      final searchQ = Uri.encodeQueryComponent('$title official trailer');
      final watchQ = Uri.encodeQueryComponent(title);

      items.add(
        MediaItem(
          id: 'tmdb_${mType}_$id',
          titleEn: title,
          titleBn: title,
          category: category,
          mediaType: mType == 'tv' ? 'series' : 'movie',
          year: year,
          runtime: mType == 'tv' ? 'Series' : 'TMDB',
          rating: double.parse(vote.toStringAsFixed(1)),
          genresEn: genreIds.isEmpty ? ['Cinema'] : genreIds,
          genresBn: genreIds.isEmpty ? ['সিনেমা'] : genreIds,
          synopsisEn: overview.isEmpty
              ? 'Metadata fetched live from TMDB.'
              : overview,
          synopsisBn: overview.isEmpty
              ? 'TMDB থেকে লাইভ পাওয়া তথ্য।'
              : overview,
          cast: const ['TMDB Live Guide'],
          posterAsset: null,
          posterNetworkUrl: posterPath != null ? '$_imgW500$posterPath' : null,
          backdropNetworkUrl:
              backdropPath != null ? '$_imgW780$backdropPath' : null,
          trailerUrl: 'https://www.youtube.com/results?search_query=$searchQ',
          isFreeStreamable: false,
          isTmdb: true,
          platforms: [
            PlatformOffer(
              name: 'JustWatch BD',
              url: 'https://www.justwatch.com/in/search?q=$watchQ',
              isFree: false,
            ),
            PlatformOffer(
              name: 'YouTube Trailer',
              url: 'https://www.youtube.com/results?search_query=$searchQ',
              isFree: true,
            ),
          ],
        ),
      );
    }
    return items;
  }
}
