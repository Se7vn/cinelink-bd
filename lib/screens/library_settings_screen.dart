import 'package:material_ui/material_ui.dart';
import '../models/media_item.dart';
import '../state/app_controller.dart';
import '../widgets/media_poster_card.dart';
import 'detail_screen.dart';

class LibrarySettingsScreen extends StatefulWidget {
  const LibrarySettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<LibrarySettingsScreen> createState() => _LibrarySettingsScreenState();
}

class _LibrarySettingsScreenState extends State<LibrarySettingsScreen> {
  late final TextEditingController _tmdbCtrl;
  bool _savingTmdb = false;

  @override
  void initState() {
    super.initState();
    _tmdbCtrl = TextEditingController(text: widget.controller.tmdbApiKey);
  }

  @override
  void dispose() {
    _tmdbCtrl.dispose();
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

        final allItems = ctrl.allKnownItems;
        final watchlistItems =
            allItems.where((e) => ctrl.isInWatchlist(e.id)).toList();
        final watchedItems =
            allItems.where((e) => ctrl.isWatched(e.id)).toList();

        return DefaultTabController(
          length: 3,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Text(
                    s.libraryTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TabBar(
                  indicatorColor: const Color(0xFFE11D48),
                  labelColor: Colors.white,
                  unselectedLabelColor: const Color(0xFF94A3B8),
                  dividerColor: const Color(0xFF1E2533),
                  tabs: [
                    Tab(text: '${s.tabWatchlist} (${watchlistItems.length})'),
                    Tab(text: '${s.tabWatched} (${watchedItems.length})'),
                    Tab(text: s.tabSettings),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildGridTab(
                        watchlistItems,
                        s.emptyWatchlist,
                        ctrl,
                        isBn,
                      ),
                      _buildGridTab(
                        watchedItems,
                        s.emptyWatched,
                        ctrl,
                        isBn,
                      ),
                      _buildSettingsTab(ctrl, s, isBn),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridTab(
    List<MediaItem> items,
    String emptyMsg,
    AppController ctrl,
    bool isBn,
  ) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bookmark_border_rounded,
                color: Color(0xFF475569),
                size: 46,
              ),
              const SizedBox(height: 12),
              Text(
                emptyMsg,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.56,
        crossAxisSpacing: 10,
        mainAxisSpacing: 14,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return MediaPosterCard(
          item: item,
          isBangla: isBn,
          inWatchlist: ctrl.isInWatchlist(item.id),
          onTap: () => _openDetail(item),
        );
      },
    );
  }

  Widget _buildSettingsTab(AppController ctrl, AppStrings s, bool isBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Language toggle card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF141821),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF252D3D)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.languageSetting,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('বাংলা')),
                      selected: isBn,
                      showCheckmark: false,
                      selectedColor: const Color(0xFFE11D48),
                      backgroundColor: const Color(0xFF0D1017),
                      side: BorderSide(
                        color: isBn
                            ? const Color(0xFFE11D48)
                            : const Color(0xFF252D3D),
                      ),
                      labelStyle: TextStyle(
                        color: isBn ? Colors.white : const Color(0xFFCBD5E1),
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => ctrl.setLanguage(true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('English')),
                      selected: !isBn,
                      showCheckmark: false,
                      selectedColor: const Color(0xFFE11D48),
                      backgroundColor: const Color(0xFF0D1017),
                      side: BorderSide(
                        color: !isBn
                            ? const Color(0xFFE11D48)
                            : const Color(0xFF252D3D),
                      ),
                      labelStyle: TextStyle(
                        color: !isBn ? Colors.white : const Color(0xFFCBD5E1),
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => ctrl.setLanguage(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // TMDB API Key card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF141821),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF252D3D)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.api_rounded,
                    color: Color(0xFFF59E0B),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.tmdbSectionTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.tmdbKeyDesc,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _tmdbCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: s.tmdbKeyHint,
                  hintStyle: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF0D1017),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF252D3D)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF252D3D)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE11D48)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE11D48),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _savingTmdb
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              setState(() => _savingTmdb = true);
                              final ok =
                                  await ctrl.saveAndLoadTmdbKey(_tmdbCtrl.text);
                              if (!mounted) return;
                              setState(() => _savingTmdb = false);
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _tmdbCtrl.text.trim().isEmpty
                                        ? s.clear
                                        : (ok
                                            ? s.tmdbSavedMsg
                                            : s.tmdbErrorMsg),
                                  ),
                                ),
                              );
                            },
                      child: _savingTmdb
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(s.tmdbSaveLoad),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFCBD5E1),
                      side: const BorderSide(color: Color(0xFF334155)),
                    ),
                    onPressed: () {
                      _tmdbCtrl.clear();
                      ctrl.saveAndLoadTmdbKey('');
                    },
                    child: Text(s.clear),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Legal Disclaimer
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF141821),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF252D3D)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_rounded,
                    color: Color(0xFF22C55E),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    s.legalDisclaimerTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.legalDisclaimerBody,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFFB7185),
            side: const BorderSide(color: Color(0xFF4C1D2A)),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await ctrl.resetLocalData();
            if (!mounted) return;
            messenger.showSnackBar(
              SnackBar(content: Text(s.resetDone)),
            );
          },
          icon: const Icon(Icons.restore_rounded, size: 18),
          label: Text(s.resetData),
        ),
        const SizedBox(height: 24),
        const Center(
          child: Text(
            'CineLink BD v1.0.0',
            style: TextStyle(color: Color(0xFF475569), fontSize: 12),
          ),
        ),
      ],
    );
  }
}
