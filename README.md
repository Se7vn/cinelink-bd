# CineLink BD (সিনেলিংক বিডি)

A legal **Movie & TV Series Discovery Guide** and **Open Cinema / Personal Video Player** built with **Flutter** for Android, supporting both **বাংলা (Bangla)** and **English**.

> **Disclaimer:** CineLink BD is a legal discovery guide and personal media player. It does **not** host, scrape, or distribute pirated or copyrighted movies or series. Built-in streamable films are Creative Commons / Public Domain works, and custom link/local file playback is intended solely for your own or authorized legal videos.

## Features

- **Dark Cinema UI (Material 3):** Featured hero carousel, category chips, horizontal carousels, poster cards, and rating pills.
- **Bilingual (বাংলা / English):** Instant in-app language toggle saved locally.
- **Free Open Cinema:** Stream 6 verified Creative Commons / Public Domain films directly inside the app (*Sintel*, *Tears of Steel*, *Big Buck Bunny*, *Cosmos Laundromat*, *Elephants Dream*, *His Girl Friday*).
- **Legal OTT Discovery Guide:** Browse curated showcases with official platform links (Chorki, Hoichoi, Bongo, Toffee, Netflix, Prime Video, Crunchyroll, Muse Asia YouTube).
- **In-App Video Player:** Supports `MP4`, `HLS (.m3u8)`, and local Android video files with playback speed (`0.75x–2x`), `±10s` seek, fit/fill toggle, fullscreen landscape rotation, resume position, and fallback backup streams.
- **Watchlist & Watched Tracker:** Saved locally with `SharedPreferences`.
- **Optional TMDB API Integration:** Add your free TMDB v3 API key in **Library → Settings** to browse live trending movies/series, search titles, view posters/ratings, and open official YouTube trailers.

## Download APK

Download the latest release APK directly from the [Releases](https://github.com/Se7vn/cinelink-bd/releases) page.

## Build From Source

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## License

App source code is provided for personal and educational use. Open cinema artwork/streams retain their respective Creative Commons / Public Domain licenses.
