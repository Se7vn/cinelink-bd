import 'dart:convert';

class PlatformOffer {
  const PlatformOffer({
    required this.name,
    required this.url,
    required this.isFree,
  });

  final String name;
  final String url;
  final bool isFree;
}

class MediaItem {
  const MediaItem({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.category,
    required this.mediaType,
    required this.year,
    required this.runtime,
    required this.rating,
    required this.genresEn,
    required this.genresBn,
    required this.synopsisEn,
    required this.synopsisBn,
    required this.cast,
    required this.posterAsset,
    this.posterNetworkUrl,
    this.backdropNetworkUrl,
    this.streamUrl,
    this.backupStreamUrl,
    this.trailerUrl,
    this.licenseLabel,
    this.isFreeStreamable = false,
    this.isTmdb = false,
    this.platforms = const [],
  });

  final String id;
  final String titleEn;
  final String titleBn;
  final String category; // open, bangla, hindi, hollywood, anime, series
  final String mediaType; // movie, series
  final int year;
  final String runtime;
  final double rating;
  final List<String> genresEn;
  final List<String> genresBn;
  final String synopsisEn;
  final String synopsisBn;
  final List<String> cast;
  final String? posterAsset;
  final String? posterNetworkUrl;
  final String? backdropNetworkUrl;
  final String? streamUrl;
  final String? backupStreamUrl;
  final String? trailerUrl;
  final String? licenseLabel;
  final bool isFreeStreamable;
  final bool isTmdb;
  final List<PlatformOffer> platforms;

  String title(bool isBn) => isBn ? titleBn : titleEn;
  String synopsis(bool isBn) => isBn ? synopsisBn : synopsisEn;
  List<String> genres(bool isBn) => isBn ? genresBn : genresEn;
}

class CustomStreamItem {
  const CustomStreamItem({
    required this.id,
    required this.title,
    required this.url,
    required this.isLocalFile,
    required this.addedAtMillis,
  });

  final String id;
  final String title;
  final String url;
  final bool isLocalFile;
  final int addedAtMillis;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'url': url,
        'isLocalFile': isLocalFile,
        'addedAtMillis': addedAtMillis,
      };

  factory CustomStreamItem.fromJson(Map<String, dynamic> map) =>
      CustomStreamItem(
        id: map['id'] as String? ?? '',
        title: map['title'] as String? ?? 'Untitled Video',
        url: map['url'] as String? ?? '',
        isLocalFile: map['isLocalFile'] as bool? ?? false,
        addedAtMillis: map['addedAtMillis'] as int? ?? 0,
      );

  static String encodeList(List<CustomStreamItem> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<CustomStreamItem> decodeList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(CustomStreamItem.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }
}

class AppStrings {
  const AppStrings(this.isBn);
  final bool isBn;

  String get appName => isBn ? 'সিনেলিংক বিডি' : 'CineLink BD';
  String get tagline => isBn
      ? 'বৈধ মুভি গাইড ও ওপেন সিনেমা প্লেয়ার'
      : 'Legal Movie Guide & Open Cinema Player';

  // Nav
  String get navHome => isBn ? 'হোম' : 'Home';
  String get navExplore => isBn ? 'খুঁজুন' : 'Explore';
  String get navPlayer => isBn ? 'প্লেয়ার' : 'Player';
  String get navLibrary => isBn ? 'তালিকা' : 'Library';

  // Actions
  String get watchNow => isBn ? 'এখনই দেখুন' : 'Watch Now';
  String get trailer => isBn ? 'ট্রেলার' : 'Trailer';
  String get watchlist => isBn ? 'ওয়াচলিস্ট' : 'Watchlist';
  String get saved => isBn ? 'সেভ করা আছে' : 'Saved';
  String get watched => isBn ? 'দেখা হয়েছে' : 'Watched';
  String get markWatched => isBn ? 'দেখা হয়েছে চিহ্নিত করুন' : 'Mark Watched';
  String get remove => isBn ? 'মুছুন' : 'Remove';
  String get play => isBn ? 'চালান' : 'Play';
  String get cancel => isBn ? 'বাতিল' : 'Cancel';
  String get save => isBn ? 'সেভ করুন' : 'Save';
  String get retry => isBn ? 'আবার চেষ্টা করুন' : 'Retry';
  String get reset => isBn ? 'রিসেট' : 'Reset';
  String get clear => isBn ? 'মুছে ফেলুন' : 'Clear';

  // Badges
  String get freeBadge => isBn ? 'ফ্রি' : 'FREE';
  String get guideBadge => isBn ? 'গাইড' : 'GUIDE';
  String get movieBadge => isBn ? 'মুভি' : 'MOVIE';
  String get seriesBadge => isBn ? 'সিরিজ' : 'SERIES';
  String get localBadge => isBn ? 'ফোন ফাইল' : 'LOCAL';
  String get hlsBadge => 'HLS';
  String get mp4Badge => 'MP4';

  // Home Sections
  String get openCinemaTitle =>
      isBn ? 'ফ্রি ওপেন সিনেমা (সরাসরি দেখুন)' : 'Free Open Cinema (Watch Now)';
  String get continueWatching =>
      isBn ? 'আবার শুরু করুন' : 'Continue Watching';
  String get guideShowcaseTitle =>
      isBn ? 'বাংলা, অ্যানিমে ও ড্রামা গাইড' : 'Bangla, Anime & Drama Guide';
  String get tmdbTrendingTitle =>
      isBn ? 'TMDB লাইভ ট্রেন্ডিং' : 'TMDB Live Trending';
  String get allTitles => isBn ? 'সবগুলো টাইটেল' : 'All Titles';
  String get seeAll => isBn ? 'সব দেখুন' : 'See all';
  String get customBannerTitle =>
      isBn ? 'নিজের ভিডিও বা লিংক চালান' : 'Play Your Own Video or Link';
  String get customBannerSub => isBn
      ? 'বৈধ MP4 / HLS (.m3u8) লিংক বা ফোনের ভিডিও ফাইল সরাসরি প্লে করুন'
      : 'Stream legal MP4 / HLS (.m3u8) links or pick local phone videos';

  // Categories
  String categoryLabel(String cat) {
    switch (cat) {
      case 'all':
        return isBn ? 'সব' : 'All';
      case 'open':
        return isBn ? 'ফ্রি মুভি' : 'Free Movies';
      case 'bangla':
        return isBn ? 'বাংলা' : 'Bangla';
      case 'series':
        return isBn ? 'সিরিজ' : 'Series';
      case 'anime':
        return isBn ? 'অ্যানিমে' : 'Anime';
      case 'hindi':
        return isBn ? 'দক্ষিণ এশীয়' : 'South Asian';
      case 'hollywood':
        return isBn ? 'হলিউড' : 'Hollywood';
      default:
        return cat;
    }
  }

  // Explore
  String get searchHint =>
      isBn ? 'মুভি বা সিরিজের নাম লিখুন...' : 'Search movies or series...';
  String get filterAll => isBn ? 'সব' : 'All';
  String get filterFreeOnly => isBn ? 'শুধু ফ্রি দেখুন' : 'Free Only';
  String get filterGuideOnly => isBn ? 'শুধু গাইড' : 'Guide Only';
  String get minRating => isBn ? 'সর্বনিম্ন রেটিং' : 'Min Rating';
  String get noResults =>
      isBn ? 'কোনো ফলাফল পাওয়া যায়নি' : 'No matching titles found';
  String get searchTmdbBtn =>
      isBn ? 'TMDB লাইভ সার্চ' : 'Search Live TMDB';
  String get tmdbNotConfigured => isBn
      ? 'লাইভ TMDB রেজাল্ট পেতে তালিকা > সেটিংস থেকে আপনার ফ্রি TMDB API Key যোগ করুন।'
      : 'Add your free TMDB API key in Library > Settings to enable live search.';

  // Detail
  String get overview => isBn ? 'কাহিনী সংক্ষেপ' : 'Storyline';
  String get castTitle => isBn ? 'অভিনয়শিল্পী / ক্রিয়েটর' : 'Cast & Creators';
  String get whereToWatch =>
      isBn ? 'কোথায় বৈধভাবে দেখবেন' : 'Where to Watch Legally';
  String get guideNote => isBn
      ? 'এটি একটি ডিসকভারি গাইড। সম্পূর্ণ কপিরাইটযুক্ত ভিডিও এই অ্যাপে হোস্ট বা প্লে করা হয় না।'
      : 'This is a discovery guide. Full copyrighted videos are not hosted or streamed in this app.';
  String get licenseTitle => isBn ? 'লাইসেন্স' : 'License';
  String get trailerOpenError =>
      isBn ? 'ট্রেলার লিংক খোলা যায়নি' : 'Could not open trailer link';

  // Player Hub
  String get playerHubTitle =>
      isBn ? 'আমার লিগ্যাল প্লেয়ার' : 'My Legal Player';
  String get addStreamTitle =>
      isBn ? 'নতুন ভিডিও লিংক যোগ করুন' : 'Add Legal Stream URL';
  String get videoTitleHint =>
      isBn ? 'ভিডিওর নাম (যেমন: আমার ভ্রমণ ভিডিও)' : 'Video title (e.g. Travel Clip)';
  String get videoUrlHint =>
      'https://example.com/video.mp4  বা  .m3u8';
  String get playAndSave => isBn ? 'সেভ করে চালান' : 'Save & Play';
  String get pickLocalVideo =>
      isBn ? 'ফোন থেকে ভিডিও ফাইল বেছে নিন' : 'Pick Local Video File';
  String get savedStreams =>
      isBn ? 'সংরক্ষিত লিংক ও ফাইল' : 'Saved Links & Files';
  String get noSavedStreams => isBn
      ? 'এখনো কোনো নিজের লিংক যোগ করা হয়নি। উপরের ফর্ম থেকে একটি বৈধ MP4/M3U8 লিংক দিন বা ফোন থেকে ভিডিও বাছুন।'
      : 'No custom links saved yet. Add a legal MP4/M3U8 URL above or pick a video from your device.';
  String get invalidUrlError => isBn
      ? 'অনুগ্রহ করে সঠিক http:// বা https:// লিংক দিন'
      : 'Please enter a valid http:// or https:// URL';
  String get quickSamples =>
      isBn ? 'দ্রুত পরীক্ষা (ফ্রি ওপেন স্ট্রিম)' : 'Quick Test (Open Streams)';

  // Video Player
  String get loadingVideo => isBn ? 'ভিডিও লোড হচ্ছে...' : 'Loading video...';
  String get videoErrorTitle =>
      isBn ? 'ভিডিওটি চালু করা যায়নি' : 'Could not play video';
  String get tryBackup =>
      isBn ? 'ব্যাকআপ লিংক চেষ্টা করুন' : 'Try Backup Stream';
  String get speed => isBn ? 'গতি' : 'Speed';

  // Library & Settings
  String get libraryTitle =>
      isBn ? 'তালিকা ও সেটিংস' : 'Library & Settings';
  String get tabWatchlist => isBn ? 'ওয়াচলিস্ট' : 'Watchlist';
  String get tabWatched => isBn ? 'দেখা হয়েছে' : 'Watched';
  String get tabSettings => isBn ? 'সেটিংস' : 'Settings';
  String get emptyWatchlist => isBn
      ? 'আপনার ওয়াচলিস্ট খালি। যেকোনো মুভিতে গিয়ে "ওয়াচলিস্ট"-এ ট্যাপ করুন।'
      : 'Your watchlist is empty. Open any title and tap "Watchlist".';
  String get emptyWatched => isBn
      ? 'এখনো কোনো মুভি "দেখা হয়েছে" হিসেবে চিহ্নিত করা হয়নি।'
      : 'No titles marked as watched yet.';
  String get languageSetting => isBn ? 'অ্যাপের ভাষা' : 'App Language';
  String get tmdbSectionTitle =>
      isBn ? 'TMDB লাইভ API সেটিংস (ঐচ্ছিক)' : 'TMDB Live API (Optional)';
  String get tmdbKeyDesc => isBn
      ? 'themoviedb.org থেকে একটি ফ্রি API Key (v3) এনে এখানে বসালে হাজার হাজার আসল মুভি, সিরিজ, পোস্টার, রেটিং ও ট্রেলার লাইভ দেখতে পারবেন।'
      : 'Paste a free TMDB v3 API key from themoviedb.org to browse live trending movies, series, posters, ratings, and official trailers.';
  String get tmdbKeyHint => isBn ? 'TMDB v3 API Key লিখুন' : 'Enter TMDB v3 API Key';
  String get tmdbSaveLoad => isBn ? 'সেভ ও লোড করুন' : 'Save & Load';
  String get tmdbSavedMsg =>
      isBn ? 'TMDB ট্রেন্ডিং লোড হয়েছে!' : 'TMDB trending loaded!';
  String get tmdbErrorMsg => isBn
      ? 'TMDB API Key সঠিক নয় বা ইন্টারনেট সমস্যা হয়েছে।'
      : 'Invalid TMDB API key or network error.';
  String get legalDisclaimerTitle =>
      isBn ? 'আইনি ও কপিরাইট নীতিমালা' : 'Legal & Copyright Notice';
  String get legalDisclaimerBody => isBn
      ? 'CineLink BD একটি সম্পূর্ণ বৈধ মুভি/সিরিজ ডিসকভারি গাইড এবং ব্যক্তিগত ভিডিও প্লেয়ার। এই অ্যাপে কোনো পাইরেটেড মুভি হোস্ট, স্ক্র্যাপ বা বিতরণ করা হয় না। "ফ্রি ওপেন সিনেমা" সেকশনের ভিডিওগুলো Creative Commons / Public Domain লাইসেন্সপ্রাপ্ত। এছাড়া আপনি কেবল আপনার নিজের বা বৈধ অনুমতিপ্রাপ্ত ভিডিও লিংক ও লোকাল ফাইল চালাতে পারবেন।'
      : 'CineLink BD is a legal movie/series discovery guide and personal video player. No pirated content is hosted, scraped, or distributed. "Free Open Cinema" titles are Creative Commons / Public Domain works. Custom playback is intended solely for your own or authorized legal videos.';
  String get resetData => isBn ? 'সব লোকাল ডেটা রিসেট করুন' : 'Reset Local Data';
  String get resetDone =>
      isBn ? 'লোকাল ডেটা রিসেট হয়েছে' : 'Local data has been reset';
}
