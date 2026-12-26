import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../models/media_item.dart';
import '../state/app_controller.dart';
import 'video_player_screen.dart';

class PlayerHubScreen extends StatefulWidget {
  const PlayerHubScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<PlayerHubScreen> createState() => _PlayerHubScreenState();
}

class _PlayerHubScreenState extends State<PlayerHubScreen> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _urlCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  void _launchPlayer({
    required String id,
    required String title,
    required String url,
    required bool isLocal,
    String? subtitle,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          controller: widget.controller,
          mediaId: id,
          title: title,
          subtitle: subtitle,
          videoUrl: url,
          isLocalFile: isLocal,
        ),
      ),
    );
  }

  Future<void> _submitUrl() async {
    final s = widget.controller.s;
    final rawUrl = _urlCtrl.text.trim();
    final uri = Uri.tryParse(rawUrl);
    if (uri == null ||
        (!rawUrl.startsWith('http://') && !rawUrl.startsWith('https://'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.invalidUrlError)),
      );
      return;
    }

    final saved = await widget.controller.addCustomStream(
      title: _titleCtrl.text.trim(),
      url: rawUrl,
      isLocalFile: false,
    );
    _titleCtrl.clear();
    _urlCtrl.clear();
    if (!mounted) return;
    _launchPlayer(
      id: saved.id,
      title: saved.title,
      url: saved.url,
      isLocal: false,
      subtitle: rawUrl.toLowerCase().contains('.m3u8') ? 'HLS Stream' : 'MP4',
    );
  }

  Future<void> _pickLocalVideo() async {
    final files = await FilePicker.pickFiles(type: FileType.video);
    if (files.isEmpty) return;
    final file = files.first;
    final path = file.path;
    if (path == null || path.isEmpty) return;

    final saved = await widget.controller.addCustomStream(
      title: file.name,
      url: path,
      isLocalFile: true,
    );
    if (!mounted) return;
    _launchPlayer(
      id: saved.id,
      title: saved.title,
      url: saved.url,
      isLocal: true,
      subtitle: widget.controller.s.localBadge,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final s = ctrl.s;
        final streams = ctrl.customStreams;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: [
              Text(
                s.playerHubTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.customBannerSub,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),

              // Add URL card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF141821),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF252D3D)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.link_rounded,
                          color: Color(0xFFE11D48),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          s.addStreamTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _titleCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDeco(s.videoTitleHint),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _urlCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      keyboardType: TextInputType.url,
                      decoration: _inputDeco(s.videoUrlHint),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE11D48),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _submitUrl,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          s.playAndSave,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Pick local video button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFF141821),
                    side: const BorderSide(color: Color(0xFF334155)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _pickLocalVideo,
                  icon: const Icon(
                    Icons.folder_open_rounded,
                    color: Color(0xFFF59E0B),
                  ),
                  label: Text(
                    s.pickLocalVideo,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              // Quick sample open streams
              const SizedBox(height: 22),
              Text(
                s.quickSamples,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ctrl.openCinemaItems.take(4).map((item) {
                  return ActionChip(
                    backgroundColor: const Color(0xFF141821),
                    side: const BorderSide(color: Color(0xFF283244)),
                    avatar: const Icon(
                      Icons.play_circle_fill_rounded,
                      color: Color(0xFFE11D48),
                      size: 18,
                    ),
                    label: Text(
                      item.title(ctrl.isBangla),
                      style: const TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 12,
                      ),
                    ),
                    onPressed: () {
                      if (item.streamUrl == null) return;
                      _launchPlayer(
                        id: item.id,
                        title: item.title(ctrl.isBangla),
                        url: item.streamUrl!,
                        isLocal: false,
                        subtitle: item.licenseLabel,
                      );
                    },
                  );
                }).toList(),
              ),

              // Saved streams list
              const SizedBox(height: 24),
              Text(
                s.savedStreams,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (streams.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141821),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF252D3D)),
                  ),
                  child: Text(
                    s.noSavedStreams,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                )
              else
                ...streams.map((stream) => _SavedStreamTile(
                      stream: stream,
                      s: s,
                      onPlay: () => _launchPlayer(
                        id: stream.id,
                        title: stream.title,
                        url: stream.url,
                        isLocal: stream.isLocalFile,
                        subtitle: stream.isLocalFile
                            ? s.localBadge
                            : (stream.url.toLowerCase().contains('.m3u8')
                                ? s.hlsBadge
                                : s.mp4Badge),
                      ),
                      onDelete: () => ctrl.deleteCustomStream(stream.id),
                    )),
            ],
          ),
        );
      },
    );
  }

  InputDecoration _inputDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
      filled: true,
      fillColor: const Color(0xFF0D1017),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
    );
  }
}

class _SavedStreamTile extends StatelessWidget {
  const _SavedStreamTile({
    required this.stream,
    required this.s,
    required this.onPlay,
    required this.onDelete,
  });

  final CustomStreamItem stream;
  final AppStrings s;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final badge = stream.isLocalFile
        ? s.localBadge
        : (stream.url.toLowerCase().contains('.m3u8')
            ? s.hlsBadge
            : s.mp4Badge);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF141821),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF252D3D)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: const Color(0x28E11D48),
          child: Icon(
            stream.isLocalFile
                ? Icons.video_file_rounded
                : Icons.play_arrow_rounded,
            color: const Color(0xFFE11D48),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                stream.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  color: Color(0xFFF59E0B),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          stream.url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
        ),
        onTap: onPlay,
        trailing: IconButton(
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: Color(0xFF94A3B8),
            size: 20,
          ),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
