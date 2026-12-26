import 'package:material_ui/material_ui.dart';
import '../models/media_item.dart';
import '../state/app_controller.dart';
import '../widgets/media_poster_card.dart';
import 'detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _typeFilter = 'all'; // all, free, guide
  double _minRating = 0;
  bool _searchLiveTmdb = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final s = ctrl.s;
        final isBn = ctrl.isBangla;

        final baseList = _searchLiveTmdb && ctrl.hasTmdbKey
            ? (_query.trim().isNotEmpty
                ? ctrl.tmdbSearchResults
                : ctrl.tmdbTrending)
            : ctrl.allKnownItems;

        final q = _query.trim().toLowerCase();
        final results = baseList.where((item) {
          if (_typeFilter == 'free' && !item.isFreeStreamable) return false;
          if (_typeFilter == 'guide' && item.isFreeStreamable) return false;
          if (item.rating < _minRating) return false;
          if (q.isEmpty) return true;
          return item.titleEn.toLowerCase().contains(q) ||
              item.titleBn.toLowerCase().contains(q) ||
              item.genresEn.any((g) => g.toLowerCase().contains(q)) ||
              item.genresBn.any((g) => g.toLowerCase().contains(q));
        }).toList();

        return SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.navExplore,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchCtrl,
                        style: const TextStyle(color: Colors.white),
                        onChanged: (v) => setState(() => _query = v),
                        onSubmitted: (v) {
                          if (_searchLiveTmdb && ctrl.hasTmdbKey) {
                            ctrl.searchTmdb(v);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: s.searchHint,
                          hintStyle: const TextStyle(color: Color(0xFF64748B)),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFF94A3B8),
                          ),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _query = '');
                                    if (ctrl.hasTmdbKey) ctrl.searchTmdb('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: const Color(0xFF141821),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xFF252D3D)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xFF252D3D)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xFFE11D48)),
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _filterChip('all', s.filterAll),
                          _filterChip('free', s.filterFreeOnly),
                          _filterChip('guide', s.filterGuideOnly),
                          ChoiceChip(
                            label: Text(
                              'TMDB',
                              style: TextStyle(
                                color: _searchLiveTmdb
                                    ? Colors.white
                                    : const Color(0xFFF59E0B),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            selected: _searchLiveTmdb,
                            showCheckmark: false,
                            selectedColor: const Color(0xFFE11D48),
                            backgroundColor: const Color(0xFF141821),
                            side: BorderSide(
                              color: _searchLiveTmdb
                                  ? const Color(0xFFE11D48)
                                  : const Color(0xFF475569),
                            ),
                            onSelected: (val) {
                              if (!ctrl.hasTmdbKey) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(s.tmdbNotConfigured)),
                                );
                                return;
                              }
                              setState(() => _searchLiveTmdb = val);
                              if (val && _query.trim().isNotEmpty) {
                                ctrl.searchTmdb(_query);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '${s.minRating}: ${_minRating == 0 ? s.filterAll : _minRating.toStringAsFixed(1)}',
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: _minRating,
                              min: 0,
                              max: 9,
                              divisions: 9,
                              activeColor: const Color(0xFFF59E0B),
                              inactiveColor: const Color(0xFF252D3D),
                              onChanged: (v) => setState(() => _minRating = v),
                            ),
                          ),
                          if (_searchLiveTmdb && ctrl.hasTmdbKey)
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFE11D48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                              ),
                              onPressed: () => ctrl.searchTmdb(_query),
                              child: Text(
                                s.searchTmdbBtn,
                                style: const TextStyle(fontSize: 11.5),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (ctrl.loadingTmdb)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFE11D48),
                      ),
                    ),
                  ),
                )
              else if (results.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 48,
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.movie_filter_outlined,
                          color: Color(0xFF475569),
                          size: 46,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          s.noResults,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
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
                        final item = results[i];
                        return MediaPosterCard(
                          item: item,
                          isBangla: isBn,
                          inWatchlist: ctrl.isInWatchlist(item.id),
                          onTap: () => _openDetail(item),
                        );
                      },
                      childCount: results.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _filterChip(String value, String label) {
    final selected = _typeFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: const Color(0xFFE11D48),
      backgroundColor: const Color(0xFF141821),
      side: BorderSide(
        color: selected ? const Color(0xFFE11D48) : const Color(0xFF252D3D),
      ),
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFFCBD5E1),
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      onSelected: (_) => setState(() => _typeFilter = value),
    );
  }
}
