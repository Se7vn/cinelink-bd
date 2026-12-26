import 'package:material_ui/material_ui.dart';
import '../models/media_item.dart';

class MediaPosterImage extends StatelessWidget {
  const MediaPosterImage({
    super.key,
    required this.item,
    this.fit = BoxFit.cover,
  });

  final MediaItem item;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (item.posterAsset != null) {
      return Image.asset(
        item.posterAsset!,
        fit: fit,
        errorBuilder: (_, _, _) => _fallbackBox(),
      );
    }
    if (item.posterNetworkUrl != null && item.posterNetworkUrl!.isNotEmpty) {
      return Image.network(
        item.posterNetworkUrl!,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            color: const Color(0xFF141821),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFFE11D48),
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => _fallbackBox(),
      );
    }
    return _fallbackBox();
  }

  Widget _fallbackBox() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E2433), Color(0xFF0E1118)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.movie_rounded, color: Color(0xFF64748B), size: 36),
      ),
    );
  }
}

class MediaPosterCard extends StatelessWidget {
  const MediaPosterCard({
    super.key,
    required this.item,
    required this.isBangla,
    required this.inWatchlist,
    required this.onTap,
    this.width = 138,
    this.progressFraction,
  });

  final MediaItem item;
  final bool isBangla;
  final bool inWatchlist;
  final VoidCallback onTap;
  final double width;
  final double? progressFraction;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(isBangla);
    return SizedBox(
      width: width,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF252D3D),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MediaPosterImage(item: item),
                    // Subtle bottom scrim
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.55, 1.0],
                            colors: [Colors.transparent, Color(0xCC07090D)],
                          ),
                        ),
                      ),
                    ),
                    // Top-left FREE or GUIDE badge
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: item.isFreeStreamable
                              ? const Color(0xFFE11D48)
                              : const Color(0xD90F172A),
                          borderRadius: BorderRadius.circular(6),
                          border: item.isFreeStreamable
                              ? null
                              : Border.all(color: const Color(0xFF475569)),
                        ),
                        child: Text(
                          item.isFreeStreamable ? s.freeBadge : s.guideBadge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                    // Top-right rating pill
                    if (item.rating > 0)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xCC0A0C10),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFF59E0B),
                                size: 12,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                item.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Watchlist indicator at bottom-right
                    if (inWatchlist)
                      const Positioned(
                        bottom: 8,
                        right: 8,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: Color(0xFFE11D48),
                          child: Icon(
                            Icons.bookmark_rounded,
                            color: Colors.white,
                            size: 13,
                          ),
                        ),
                      ),
                    if (item.isFreeStreamable && progressFraction == null)
                      const Positioned(
                        bottom: 8,
                        left: 8,
                        child: Icon(
                          Icons.play_circle_fill_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    if (progressFraction != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: LinearProgressIndicator(
                          value: progressFraction!.clamp(0.05, 1.0),
                          minHeight: 3.5,
                          backgroundColor: const Color(0x66FFFFFF),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFE11D48),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title(isBangla),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFF8FAFC),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${item.year > 0 ? item.year : ''} • ${item.genres(isBangla).first}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
