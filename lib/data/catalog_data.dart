import '../models/media_item.dart';

class CatalogData {
  static const List<MediaItem> items = [
    MediaItem(
      id: 'open_sintel',
      titleEn: 'Sintel',
      titleBn: 'সিন্টেল',
      category: 'open',
      mediaType: 'movie',
      year: 2010,
      runtime: '15m',
      rating: 8.1,
      genresEn: ['Fantasy', 'Adventure', 'Animation'],
      genresBn: ['ফ্যান্টাসি', 'অ্যাডভেঞ্চার', 'অ্যানিমেশন'],
      synopsisEn:
          'A lone young warrior named Sintel travels across harsh snowy mountains and ancient ruins in search of Scales, the baby dragon she raised and lost. A moving open-source fantasy short produced by the Blender Foundation.',
      synopsisBn:
          'তরুণী যোদ্ধা সিন্টেল তার হারিয়ে যাওয়া ছোট্ট ড্রাগন "স্কেলস"-কে খুঁজে বের করতে বরফে ঢাকা পাহাড় ও প্রাচীন শহরের মধ্য দিয়ে কঠিন যাত্রা শুরু করে। Blender Foundation-এর অন্যতম সেরা ফ্রি ওপেন-সোর্স ফ্যান্টাসি সিনেমা।',
      cast: ['Halina Reijn', 'Thom Hoffman', 'Colin Levy (Dir.)'],
      posterAsset: 'assets/posters/sintel.jpg',
      streamUrl:
          'https://archive.org/download/Sintel/sintel-2048-surround_512kb.mp4',
      backupStreamUrl:
          'https://download.blender.org/durian/trailer/sintel_trailer-720p.mp4',
      trailerUrl:
          'https://www.youtube.com/results?search_query=Sintel+Blender+Open+Movie+Official',
      licenseLabel: 'Creative Commons BY 3.0 (Blender Foundation)',
      isFreeStreamable: true,
      platforms: [
        PlatformOffer(
          name: 'Blender Open',
          url: 'https://durian.blender.org/',
          isFree: true,
        ),
        PlatformOffer(
          name: 'YouTube',
          url: 'https://www.youtube.com/watch?v=eRsGyueVLvQ',
          isFree: true,
        ),
      ],
    ),
    MediaItem(
      id: 'open_tears_of_steel',
      titleEn: 'Tears of Steel',
      titleBn: 'টিয়ার্স অব স্টিল',
      category: 'open',
      mediaType: 'movie',
      year: 2012,
      runtime: '12m',
      rating: 7.4,
      genresEn: ['Sci-Fi', 'Action', 'Cyberpunk'],
      genresBn: ['সাই-ফাই', 'অ্যাকশন', 'সাইবারপাঙ্ক'],
      synopsisEn:
          'In a rain-drenched future Amsterdam, a squad of fighters and scientists gathers inside an old church to stage a risky memory experiment that could stop a global robot uprising.',
      synopsisBn:
          'ভবিষ্যতের বৃষ্টিভেজা আমস্টারডামে একদল বিজ্ঞানী ও যোদ্ধা একটি পুরনো গির্জায় জড়ো হয়। রোবটদের দখল থেকে পৃথিবীকে বাঁচাতে তারা এক ঝুঁকিপূর্ণ স্মৃতি-পরীক্ষা চালায়।',
      cast: ['Derek de Lint', 'Sergio Hasselbaink', 'Ian Hubert (Dir.)'],
      posterAsset: 'assets/posters/tears_of_steel.jpg',
      streamUrl:
          'https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8',
      backupStreamUrl:
          'https://archive.org/download/Tears-of-Steel/tears_of_steel_720p.mp4',
      trailerUrl:
          'https://www.youtube.com/results?search_query=Tears+of+Steel+Blender+Open+Movie',
      licenseLabel: 'Creative Commons BY 3.0 (Blender Foundation)',
      isFreeStreamable: true,
      platforms: [
        PlatformOffer(
          name: 'Blender Open',
          url: 'https://mango.blender.org/',
          isFree: true,
        ),
        PlatformOffer(
          name: 'Internet Archive',
          url: 'https://archive.org/details/Tears-of-Steel',
          isFree: true,
        ),
      ],
    ),
    MediaItem(
      id: 'open_big_buck_bunny',
      titleEn: 'Big Buck Bunny',
      titleBn: 'বিগ বাক বানি',
      category: 'open',
      mediaType: 'movie',
      year: 2008,
      runtime: '10m',
      rating: 7.6,
      genresEn: ['Animation', 'Comedy', 'Family'],
      genresBn: ['অ্যানিমেশন', 'কমেডি', 'ফ্যামিলি'],
      synopsisEn:
          'A gentle giant rabbit wakes up to enjoy a peaceful forest morning, only to have mischievous rodents ruin his calm day. Hilarious, bright, and loved by families worldwide.',
      synopsisBn:
          'একটি শান্ত ও বিশাল খরগোশ সকালের সুন্দর প্রকৃতি উপভোগ করতে চায়। কিন্তু দুষ্টু তিনটি প্রাণীর কাণ্ডকারখানায় সে আর চুপ থাকতে পারে না! সবার জন্য উপভোগ্য মজার অ্যানিমেশন মুভি।',
      cast: ['Sacha Goedegebure (Dir.)', 'Blender Institute Team'],
      posterAsset: 'assets/posters/big_buck_bunny.jpg',
      streamUrl: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
      backupStreamUrl:
          'https://archive.org/download/BigBuckBunny_328/BigBuckBunny_512kb.mp4',
      trailerUrl:
          'https://www.youtube.com/results?search_query=Big+Buck+Bunny+Blender+Official',
      licenseLabel: 'Creative Commons BY 3.0 (Blender Foundation)',
      isFreeStreamable: true,
      platforms: [
        PlatformOffer(
          name: 'Blender Open',
          url: 'https://peach.blender.org/',
          isFree: true,
        ),
        PlatformOffer(
          name: 'Internet Archive',
          url: 'https://archive.org/details/BigBuckBunny_328',
          isFree: true,
        ),
      ],
    ),
    MediaItem(
      id: 'open_cosmos_laundromat',
      titleEn: 'Cosmos Laundromat',
      titleBn: 'কসমস লন্ড্রোম্যাট',
      category: 'open',
      mediaType: 'movie',
      year: 2015,
      runtime: '12m',
      rating: 7.9,
      genresEn: ['Animation', 'Sci-Fi', 'Drama'],
      genresBn: ['অ্যানিমেশন', 'সাই-ফাই', 'ড্রামা'],
      synopsisEn:
          'On a desolate island, a discouraged sheep named Franck meets a mysterious salesman who offers him the gift of a lifetime: endless possibilities across parallel worlds inside a washing machine.',
      synopsisBn:
          'নির্জন এক দ্বীপে হতাশ এক মেষ ফ্রাঙ্কের সাথে রহস্যময় এক ফেরিওয়ালার দেখা হয়, যে তাকে এক অদ্ভুত জাদুকরী ওয়াশিং মেশিনের মাধ্যমে নানা কাল্পনিক পৃথিবী ঘোরার প্রস্তাব দেয়।',
      cast: ['Pierre Bokma', 'Reinout Scholten van Aschat', 'Mathieu Auvray'],
      posterAsset: 'assets/posters/cosmos_laundromat.jpg',
      streamUrl:
          'https://archive.org/download/CosmosLaundromatFirstCycle/Cosmos%20Laundromat%20-%20First%20Cycle%20%281080p%29.mp4',
      trailerUrl:
          'https://www.youtube.com/results?search_query=Cosmos+Laundromat+Blender+Official',
      licenseLabel: 'Creative Commons BY 4.0 (Blender Foundation)',
      isFreeStreamable: true,
      platforms: [
        PlatformOffer(
          name: 'Blender Studio',
          url: 'https://studio.blender.org/films/cosmos-laundromat/',
          isFree: true,
        ),
      ],
    ),
    MediaItem(
      id: 'open_elephants_dream',
      titleEn: 'Elephants Dream',
      titleBn: 'এলিফ্যান্টস ড্রিম',
      category: 'open',
      mediaType: 'movie',
      year: 2006,
      runtime: '11m',
      rating: 7.1,
      genresEn: ['Sci-Fi', 'Mystery', 'Animation'],
      genresBn: ['সাই-ফাই', 'রহস্য', 'অ্যানিমেশন'],
      synopsisEn:
          'Two travelers, Proog and Emo, navigate an infinite surreal machine of giant gears and cables—each seeing a completely different reality inside it. The world’s first open-source animated film.',
      synopsisBn:
          'প্রুগ ও ইমো নামের দুই অভিযাত্রী বিশাল যন্ত্রপাতি, চাকা ও তারের এক রহস্যময় জগতে হেঁটে চলে—যেখানে দুজনেই সম্পূর্ণ ভিন্ন বাস্তবতা দেখে। বিশ্বের প্রথম ওপেন-সোর্স অ্যানিমেটেড শর্ট ফিল্ম।',
      cast: ['Tygo Gernandt', 'Cas Jansen', 'Bassam Kurdali (Dir.)'],
      posterAsset: 'assets/posters/elephants_dream.jpg',
      streamUrl:
          'https://archive.org/download/ElephantsDream/ed_1024_512kb.mp4',
      trailerUrl:
          'https://www.youtube.com/results?search_query=Elephants+Dream+Blender+Open+Movie',
      licenseLabel: 'Creative Commons BY 2.5 (Orange Open Movie)',
      isFreeStreamable: true,
      platforms: [
        PlatformOffer(
          name: 'Blender Open',
          url: 'https://orange.blender.org/',
          isFree: true,
        ),
      ],
    ),
    MediaItem(
      id: 'open_his_girl_friday',
      titleEn: 'His Girl Friday',
      titleBn: 'হিজ গার্ল ফ্রাইডে',
      category: 'hollywood',
      mediaType: 'movie',
      year: 1940,
      runtime: '1h 32m',
      rating: 7.9,
      genresEn: ['Classic', 'Comedy', 'Romance'],
      genresBn: ['ক্লাসিক', 'কমেডি', 'রোমান্স'],
      synopsisEn:
          'A sharp-tongued newspaper editor schemes to keep his star reporter ex-wife from remarrying by pulling her into one last sensational front-page story. A golden-age public-domain classic.',
      synopsisBn:
          'একজন চতুর পত্রিকা সম্পাদক তার প্রাক্তন স্ত্রী ও সেরা রিপোর্টারকে আবার বিয়ে করা থেকে আটকাতে তাকে আরেকটি উত্তেজনাপূর্ণ খবরের পেছনে লাগিয়ে দেয়। হলিউডের সোনালি যুগের পাবলিক-ডোমেইন ক্লাসিক সিনেমা।',
      cast: ['Cary Grant', 'Rosalind Russell', 'Howard Hawks (Dir.)'],
      posterAsset: 'assets/posters/his_girl_friday.jpg',
      streamUrl:
          'https://archive.org/download/his_girl_friday/his_girl_friday_512kb.mp4',
      trailerUrl:
          'https://www.youtube.com/results?search_query=His+Girl+Friday+1940+trailer',
      licenseLabel: 'Public Domain (Archive.org)',
      isFreeStreamable: true,
      platforms: [
        PlatformOffer(
          name: 'Internet Archive',
          url: 'https://archive.org/details/his_girl_friday',
          isFree: true,
        ),
      ],
    ),
    MediaItem(
      id: 'guide_dhaka_noir',
      titleEn: 'Bangla Thrillers & Crime',
      titleBn: 'বাংলা থ্রিলার ও ক্রাইম',
      category: 'bangla',
      mediaType: 'series',
      year: 2026,
      runtime: 'Guide',
      rating: 8.6,
      genresEn: ['Thriller', 'Mystery', 'Crime'],
      genresBn: ['থ্রিলার', 'রহস্য', 'ক্রাইম'],
      synopsisEn:
          'Discover top-rated modern Bangladeshi thrillers, detective mysteries, and midnight crime web series. Add a free TMDB API key in Settings to browse real titles, ratings, and cast lists live.',
      synopsisBn:
          'বাংলাদেশের জনপ্রিয় আধুনিক থ্রিলার, গোয়েন্দা রহস্য ও ক্রাইম ওয়েব সিরিজ খুঁজুন। সেটিংসে আপনার ফ্রি TMDB API Key যোগ করলে আসল সব বাংলা ও আন্তর্জাতিক মুভি-সিরিজের তালিকা, রেটিং ও ট্রেলার লাইভ দেখতে পারবেন।',
      cast: ['Chorki', 'Hoichoi', 'Bongo BD'],
      posterAsset: 'assets/posters/dhaka_noir.jpg',
      trailerUrl:
          'https://www.youtube.com/results?search_query=Bangla+thriller+web+series+official+trailer',
      isFreeStreamable: false,
      platforms: [
        PlatformOffer(
          name: 'Chorki',
          url: 'https://www.chorki.com/',
          isFree: false,
        ),
        PlatformOffer(
          name: 'Hoichoi',
          url: 'https://www.hoichoi.tv/',
          isFree: false,
        ),
        PlatformOffer(
          name: 'Bongo',
          url: 'https://bongobd.com/',
          isFree: true,
        ),
      ],
    ),
    MediaItem(
      id: 'guide_sundarbans',
      titleEn: 'Bangla Web Series Hub',
      titleBn: 'বাংলা ওয়েব সিরিজ গাইড',
      category: 'series',
      mediaType: 'series',
      year: 2026,
      runtime: 'Guide',
      rating: 8.4,
      genresEn: ['Drama', 'Adventure', 'Mystery'],
      genresBn: ['ড্রামা', 'অ্যাডভেঞ্চার', 'রহস্য'],
      synopsisEn:
          'A curated discovery hub pointing to legal Bangladeshi and Bengali OTT platforms where you can stream acclaimed dramas, documentaries, and original series safely in HD.',
      synopsisBn:
          'বাংলাদেশের ও কলকাতার জনপ্রিয় ও বৈধ OTT প্ল্যাটফর্মগুলোর ওয়েব সিরিজ, নাটক ও ডকুমেন্টারি সহজে খুঁজে পাওয়ার গাইড। সব লিংক নিরাপদ ও অফিসিয়াল প্ল্যাটফর্মে নিয়ে যাবে।',
      cast: ['Bongo BD', 'Chorki', 'Toffee', 'YouTube'],
      posterAsset: 'assets/posters/sundarbans.jpg',
      trailerUrl:
          'https://www.youtube.com/results?search_query=Bangla+new+web+series+trailer',
      isFreeStreamable: false,
      platforms: [
        PlatformOffer(
          name: 'Toffee',
          url: 'https://toffeelive.com/',
          isFree: true,
        ),
        PlatformOffer(
          name: 'Bongo',
          url: 'https://bongobd.com/',
          isFree: true,
        ),
        PlatformOffer(
          name: 'Chorki',
          url: 'https://www.chorki.com/',
          isFree: false,
        ),
      ],
    ),
    MediaItem(
      id: 'guide_comet_anime',
      titleEn: 'Anime & Fantasy Guide',
      titleBn: 'অ্যানিমে ও ফ্যান্টাসি গাইড',
      category: 'anime',
      mediaType: 'movie',
      year: 2025,
      runtime: 'Guide',
      rating: 8.9,
      genresEn: ['Anime', 'Fantasy', 'Sci-Fi'],
      genresBn: ['অ্যানিমে', 'ফ্যান্টাসি', 'সাই-ফাই'],
      synopsisEn:
          'Explore acclaimed theatrical anime movies and seasonal series legally available with English or Bangla subtitles on global streaming services and Muse Asia YouTube.',
      synopsisBn:
          'জনপ্রিয় অ্যানিমে মুভি ও সিরিজগুলো কোথায় বৈধভাবে দেখা যাবে (যেমন Crunchyroll, Netflix, বা YouTube-এ ফ্রি Muse Asia চ্যানেল) তার সহজ গাইড।',
      cast: ['Crunchyroll', 'Netflix', 'Muse Asia'],
      posterAsset: 'assets/posters/comet_anime.jpg',
      trailerUrl:
          'https://www.youtube.com/results?search_query=best+anime+movie+official+trailer',
      isFreeStreamable: false,
      platforms: [
        PlatformOffer(
          name: 'Crunchyroll',
          url: 'https://www.crunchyroll.com/',
          isFree: true,
        ),
        PlatformOffer(
          name: 'Muse Asia (YT)',
          url: 'https://www.youtube.com/@MuseAsia',
          isFree: true,
        ),
        PlatformOffer(
          name: 'Netflix',
          url: 'https://www.netflix.com/',
          isFree: false,
        ),
      ],
    ),
    MediaItem(
      id: 'guide_monsoon_drama',
      titleEn: 'South Asian Drama Guide',
      titleBn: 'দক্ষিণ এশীয় ড্রামা ও মুভি',
      category: 'hindi',
      mediaType: 'movie',
      year: 2026,
      runtime: 'Guide',
      rating: 8.2,
      genresEn: ['Romance', 'Drama', 'Music'],
      genresBn: ['রোমান্স', 'ড্রামা', 'মিউজিক'],
      synopsisEn:
          'Browse trending South Asian cinema, romantic dramas, and family entertainers legally on official platforms. Connect your TMDB API key in Settings for live releases and ratings.',
      synopsisBn:
          'হিন্দি, তামিল, বাংলাসহ দক্ষিণ এশিয়ার জনপ্রিয় রোমান্টিক ও ফ্যামিলি মুভিগুলো বৈধভাবে কোথায় পাওয়া যায় তা খুঁজুন। লাইভ রিলিজ ও রেটিংয়ের জন্য সেটিংসে TMDB API Key ব্যবহার করুন।',
      cast: ['Netflix', 'Prime Video', 'JioHotstar'],
      posterAsset: 'assets/posters/monsoon_drama.jpg',
      trailerUrl:
          'https://www.youtube.com/results?search_query=latest+south+asian+movie+official+trailer',
      isFreeStreamable: false,
      platforms: [
        PlatformOffer(
          name: 'Netflix',
          url: 'https://www.netflix.com/',
          isFree: false,
        ),
        PlatformOffer(
          name: 'Prime Video',
          url: 'https://www.primevideo.com/',
          isFree: false,
        ),
        PlatformOffer(
          name: 'YouTube Movies',
          url: 'https://www.youtube.com/feed/storefront',
          isFree: false,
        ),
      ],
    ),
  ];
}
