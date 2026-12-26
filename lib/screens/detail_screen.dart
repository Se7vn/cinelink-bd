import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/media_item.dart';
import '../state/app_controller.dart';
import '../widgets/media_poster_card.dart';
import 'video_player_screen.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    required this.controller,
    required this.item,
  });

  final AppController controller;
  final MediaItem item;

  Future<void> _openExternal(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(controller.s.trailerOpenError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.s;
        final isBn = controller.isBangla;
        final inList = controller.isInWatchlist(item.id);
        final watched = controller.isWatched(item.id);

        return Scaffold(
          backgroundColor: const Color(0xFF0A0C10),
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 340,
                pinned: true,
                backgroundColor: const Color(0xFF0A0C10),
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: const Color(0xAA0A0C10),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (item.backdropNetworkUrl != null)
                        Image.network(
                          item.backdropNetworkUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              MediaPosterImage(item: item),
                        )
                      else
                        MediaPosterImage(item: item),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.0, 0.45, 1.0],
                            colors: [
                              Color(0x660A0C10),
                              Colors.transparent,
                              Color(0xFF0A0C10),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.isFreeStreamable
                                        ? const Color(0xFFE11D48)
                                        : const Color(0xFF1E293B),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item.isFreeStreamable
                                        ? s.freeBadge
                                        : s.guideBadge,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (item.rating > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xCC141821),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: const Color(0xFF334155),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 13,
                                          color: Color(0xFFF59E0B),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          item.rating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (item.year > 0)
                                  _metaBadge('${item.year}'),
                                _metaBadge(item.runtime),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.title(isBn),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Primary Actions
                      if (item.isFreeStreamable && item.streamUrl != null) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE11D48),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => VideoPlayerScreen(
                                    controller: controller,
                                    mediaId: item.id,
                                    title: item.title(isBn),
                                    subtitle: item.licenseLabel,
                                    videoUrl: item.streamUrl!,
                                    backupUrl: item.backupStreamUrl,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.play_arrow_rounded, size: 24),
                            label: Text(
                              s.watchNow,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Color(0xFF334155)),
                                backgroundColor: const Color(0xFF141821),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () async {
                                final url =
                                    await controller.resolveTrailerUrl(item);
                                if (url != null && context.mounted) {
                                  await _openExternal(context, url);
                                }
                              },
                              icon: const Icon(
                                Icons.ondemand_video_rounded,
                                size: 18,
                                color: Color(0xFFF59E0B),
                              ),
                              label: Text(s.trailer),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                    inList ? Colors.white : const Color(0xFFE2E8F0),
                                backgroundColor: inList
                                    ? const Color(0x33E11D48)
                                    : const Color(0xFF141821),
                                side: BorderSide(
                                  color: inList
                                      ? const Color(0xFFE11D48)
                                      : const Color(0xFF334155),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () =>
                                  controller.toggleWatchlist(item.id),
                              icon: Icon(
                                inList
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 18,
                                color: inList
                                    ? const Color(0xFFE11D48)
                                    : Colors.white,
                              ),
                              label: Text(inList ? s.saved : s.watchlist),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: watched
                                ? const Color(0xFF22C55E)
                                : const Color(0xFF94A3B8),
                            backgroundColor: const Color(0xFF141821),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => controller.toggleWatched(item.id),
                          icon: Icon(
                            watched
                                ? Icons.check_circle_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 18,
                          ),
                          label: Text(watched ? s.watched : s.markWatched),
                        ),
                      ),

                      // Genres
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: item
                            .genres(isBn)
                            .map(
                              (g) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF141821),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF252D3D),
                                  ),
                                ),
                                child: Text(
                                  g,
                                  style: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),

                      // Synopsis
                      const SizedBox(height: 20),
                      Text(
                        s.overview,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.synopsis(isBn),
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),

                      // Guide notice / License
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141821),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF252D3D)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              item.isFreeStreamable
                                  ? Icons.verified_rounded
                                  : Icons.info_outline_rounded,
                              color: item.isFreeStreamable
                                  ? const Color(0xFF22C55E)
                                  : const Color(0xFFF59E0B),
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.isFreeStreamable
                                    ? '${s.licenseTitle}: ${item.licenseLabel ?? "Open Source"}'
                                    : s.guideNote,
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 12,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Cast
                      if (item.cast.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          s.castTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: item.cast
                              .map(
                                (c) => Chip(
                                  backgroundColor: const Color(0xFF141821),
                                  side: const BorderSide(
                                    color: Color(0xFF252D3D),
                                  ),
                                  label: Text(
                                    c,
                                    style: const TextStyle(
                                      color: Color(0xFFE2E8F0),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],

                      // Where to watch legally
                      if (item.platforms.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          s.whereToWatch,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: item.platforms.map((offer) {
                            return InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => _openExternal(context, offer.url),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF141821),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: offer.isFree
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFF334155),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      offer.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.open_in_new_rounded,
                                      size: 14,
                                      color: offer.isFree
                                          ? const Color(0xFF22C55E)
                                          : const Color(0xFF94A3B8),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _metaBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xCC141821),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFE2E8F0),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
