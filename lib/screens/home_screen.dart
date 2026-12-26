import 'package:material_ui/material_ui.dart';
import '../models/media_item.dart';
import '../state/app_controller.dart';
import '../widgets/media_poster_card.dart';
import 'detail_screen.dart';
import 'video_player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onJumpToPlayer,
    required this.onJumpToExplore,
  });

  final AppController controller;
  final VoidCallback onJumpToPlayer;
  final VoidCallback onJumpToExplore;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _heroController = PageController(viewportFraction: 0.92);
  int _heroIndex = 0;
  String _selectedCat = 'all';

  static const _categories = [
    'all',
    'open',
    'bangla',
    'series',
    'anime',
    'hindi',
    'hollywood',
  ];

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  void _openDetail(MediaItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          controller: widget.controller,
          item: item,
        ),
      ),
    );
  }

  void _playItem(MediaItem item) {
    if (!item.isFreeStreamable || item.streamUrl == null) {
      _openDetail(item);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          controller: widget.controller,
          mediaId: item.id,
          title: item.title(widget.controller.isBangla),
          subtitle: item.licenseLabel,
          videoUrl: item.streamUrl!,
          backupUrl: item.backupStreamUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final s = ctrl.s;
        final isBn = ctrl.isBangla;

        final heroItems = ctrl.openCinemaItems.take(4).toList();
        final filtered = _selectedCat == 'all'
            ? ctrl.allKnownItems
            : ctrl.allKnownItems
                .where((e) => e.category == _selectedCat)
                .toList();

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: const Color(0xF00A0C10),
              surfaceTintColor: Colors.transparent,
              titleSpacing: 16,
              title: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE11D48),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.appName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      Text(
                        s.tagline,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFF141821),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(52, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: Color(0xFF283244)),
                      ),
                    ),
                    onPressed: ctrl.toggleLanguage,
                    child: Text(
                      isBn ? 'EN' : 'বাং',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Category chips
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final cat = _categories[i];
                    final selected = _selectedCat == cat;
                    return ChoiceChip(
                      label: Text(s.categoryLabel(cat)),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: const Color(0xFFE11D48),
                      backgroundColor: const Color(0xFF141821),
                      side: BorderSide(
                        color: selected
                            ? const Color(0xFFE11D48)
                            : const Color(0xFF252D3D),
                      ),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : const Color(0xFFCBD5E1),
                        fontSize: 12.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) => setState(() => _selectedCat = cat),
                    );
                  },
                ),
              ),
            ),

            // Featured Hero Banner Carousel
            if (_selectedCat == 'all')
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 230,
                      child: PageView.builder(
                        controller: _heroController,
                        itemCount: heroItems.length,
                        onPageChanged: (idx) =>
                            setState(() => _heroIndex = idx),
                        itemBuilder: (context, i) {
                          final item = heroItems[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: _HeroBannerCard(
                              item: item,
                              isBangla: isBn,
                              inWatchlist: ctrl.isInWatchlist(item.id),
                              onPlay: () => _playItem(item),
                              onInfo: () => _openDetail(item),
                              onToggleList: () => ctrl.toggleWatchlist(item.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        heroItems.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: _heroIndex == i ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _heroIndex == i
                                ? const Color(0xFFE11D48)
                                : const Color(0xFF334155),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Filtered view when a specific category is picked
            if (_selectedCat != 'all') ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Text(
                    s.categoryLabel(_selectedCat),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        s.noResults,
                        style: const TextStyle(color: Color(0xFF94A3B8)),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.56,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 14,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final item = filtered[i];
                        return MediaPosterCard(
                          item: item,
                          isBangla: isBn,
                          inWatchlist: ctrl.isInWatchlist(item.id),
                          onTap: () => _openDetail(item),
                        );
                      },
                      childCount: filtered.length,
                    ),
                  ),
                ),
            ] else ...[
              // Continue Watching row
              if (ctrl.continueWatchingItems.isNotEmpty)
                SliverToBoxAdapter(
                  child: _SectionRow(
                    title: s.continueWatching,
                    items: ctrl.continueWatchingItems,
                    controller: ctrl,
                    showProgress: true,
                    onTapItem: _playItem,
                  ),
                ),

              // Free Open Cinema row
              SliverToBoxAdapter(
                child: _SectionRow(
                  title: s.openCinemaTitle,
                  items: ctrl.openCinemaItems,
                  controller: ctrl,
                  onTapItem: _openDetail,
                  actionLabel: s.seeAll,
                  onAction: widget.onJumpToExplore,
                ),
              ),

              // Personal Legal Player Promo Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: widget.onJumpToPlayer,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A1F2B), Color(0xFF28121A)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF3E222D)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE11D48),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.add_link_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.customBannerTitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  s.customBannerSub,
                                  style: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 12,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFFF8FAFC),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // TMDB Live Trending Row (if loaded)
              if (ctrl.tmdbTrending.isNotEmpty)
                SliverToBoxAdapter(
                  child: _SectionRow(
                    title: s.tmdbTrendingTitle,
                    items: ctrl.tmdbTrending,
                    controller: ctrl,
                    onTapItem: _openDetail,
                  ),
                ),

              // Legal Discovery Guide Row
              SliverToBoxAdapter(
                child: _SectionRow(
                  title: s.guideShowcaseTitle,
                  items: ctrl.guideShowcaseItems,
                  controller: ctrl,
                  onTapItem: _openDetail,
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        );
      },
    );
  }
}

class _HeroBannerCard extends StatelessWidget {
  const _HeroBannerCard({
    required this.item,
    required this.isBangla,
    required this.inWatchlist,
    required this.onPlay,
    required this.onInfo,
    required this.onToggleList,
  });

  final MediaItem item;
  final bool isBangla;
  final bool inWatchlist;
  final VoidCallback onPlay;
  final VoidCallback onInfo;
  final VoidCallback onToggleList;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(isBangla);
    return GestureDetector(
      onTap: onInfo,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF283244)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MediaPosterImage(item: item, fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xE80A0C10), Color(0x880A0C10), Color(0x220A0C10)],
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xD90A0C10)],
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
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE11D48),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          s.freeBadge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${item.rating} • ${item.year} • ${item.runtime}',
                        style: const TextStyle(
                          color: Color(0xFFE2E8F0),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.title(isBangla),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.synopsis(isBangla),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE11D48),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: onPlay,
                        icon: const Icon(Icons.play_arrow_rounded, size: 19),
                        label: Text(
                          s.watchNow,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xAA1E293B),
                          foregroundColor: inWatchlist
                              ? const Color(0xFFE11D48)
                              : Colors.white,
                        ),
                        onPressed: onToggleList,
                        icon: Icon(
                          inWatchlist
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_add_outlined,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.title,
    required this.items,
    required this.controller,
    required this.onTapItem,
    this.actionLabel,
    this.onAction,
    this.showProgress = false,
  });

  final String title;
  final List<MediaItem> items;
  final AppController controller;
  final ValueChanged<MediaItem> onTapItem;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null)
                TextButton(
                  onPressed: onAction,
                  child: Text(
                    actionLabel!,
                    style: const TextStyle(
                      color: Color(0xFFE11D48),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 256,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final item = items[i];
              final posSec = controller.savedPositionSeconds(item.id);
              final frac = showProgress && posSec > 0
                  ? (posSec / 600).clamp(0.08, 0.95)
                  : null;
              return MediaPosterCard(
                item: item,
                isBangla: controller.isBangla,
                inWatchlist: controller.isInWatchlist(item.id),
                progressFraction: frac,
                onTap: () => onTapItem(item),
              );
            },
          ),
        ),
      ],
    );
  }
}
