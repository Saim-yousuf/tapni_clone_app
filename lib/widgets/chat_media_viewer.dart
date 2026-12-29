import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:tapni_app/widgets/chat_video.dart';
import 'package:url_launcher/url_launcher.dart';

String _localFile(ChatMediaPayload media) {
  if (kIsWeb || media.localPath.isEmpty) return '';
  return File(media.localPath).existsSync() ? media.localPath : '';
}

bool _isLink(String url) =>
    url.startsWith('http://') || url.startsWith('https://');

void openChatImage(BuildContext context, ChatMediaPayload media) {
  final path = _localFile(media);
  if (path.isEmpty && !_isLink(media.url)) return;
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChatViewerScaffold(
        child: InteractiveViewer(
          maxScale: 4,
          child: Center(
            child: path.isNotEmpty
                ? Image.file(File(path), fit: BoxFit.contain)
                : Image.network(
                    media.url,
                    fit: BoxFit.contain,
                    loadingBuilder: (_, child, progress) =>
                        progress == null ? child : const ChatLoader(),
                  ),
          ),
        ),
      ),
    ),
  );
}

void openChatVideo(
  BuildContext context,
  ChatMediaPayload media, {
  String title = '',
  String subtitle = '',
}) {
  final path = _localFile(media);
  if (path.isEmpty && !_isLink(media.url)) {
    showAppToast(context, 'Could not play video', kind: AppToastKind.error);
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChatVideoScreen(
        path: path,
        url: media.url,
        title: title,
        subtitle: subtitle,
      ),
    ),
  );
}

Future<void> openChatFile(BuildContext context, ChatMediaPayload media) async {
  var opened = false;
  if (_isLink(media.url)) {
    try {
      opened = await launchUrl(
        Uri.parse(media.url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
  }
  if (!opened && context.mounted) {
    showAppToast(context, 'Could not open file', kind: AppToastKind.error);
  }
}

class ChatViewerScaffold extends StatelessWidget {
  final Widget child;

  const ChatViewerScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.black),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(child: child),
              Positioned(
                top: 8,
                left: 12,
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final int seed;
  final double progress;
  final Color color;
  final Color trackColor;

  const _WavePainter({
    required this.seed,
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const bars = 30;
    final random = math.Random(seed);
    final step = size.width / bars;
    final paint = Paint()
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < bars; i++) {
      final height = 5 + random.nextDouble() * (size.height - 8);
      final x = step * i + step / 2;
      paint.color = (i + 0.5) / bars <= progress ? color : trackColor;
      canvas.drawLine(
        Offset(x, (size.height - height) / 2),
        Offset(x, (size.height + height) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.progress != progress || old.color != color || old.seed != seed;
}

class ChatMediaDraft {
  final String caption;
  final int? durationSec;

  const ChatMediaDraft({this.caption = '', this.durationSec});
}

Future<ChatMediaDraft?> showChatMediaPreview(
  BuildContext context, {
  required String path,
  required bool isVideo,
}) {
  return Navigator.of(context).push<ChatMediaDraft>(
    MaterialPageRoute(
      builder: (_) => _SendPreviewScreen(path: path, isVideo: isVideo),
    ),
  );
}

class _SendPreviewScreen extends StatefulWidget {
  final String path;
  final bool isVideo;

  const _SendPreviewScreen({required this.path, required this.isVideo});

  @override
  State<_SendPreviewScreen> createState() => _SendPreviewScreenState();
}

class _SendPreviewScreenState extends State<_SendPreviewScreen> {
  final _caption = TextEditingController();
  int? _durationSec;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChatViewerScaffold(
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 56),
              child: Center(
                child: widget.isVideo
                    ? ChatVideoPreview(
                        path: widget.path,
                        onDuration: (seconds) => _durationSec = seconds,
                      )
                    : Image.file(File(widget.path), fit: BoxFit.contain),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _caption,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    cursorColor: Colors.white,
                    style: WaUi.body.copyWith(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Add a caption…',
                      hintStyle: WaUi.body.copyWith(color: Colors.white60),
                      filled: true,
                      fillColor: Colors.white12,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      border: _fieldBorder,
                      enabledBorder: _fieldBorder,
                      focusedBorder: _fieldBorder,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    fixedSize: const Size(48, 48),
                  ),
                  onPressed: () => Navigator.of(context).pop(
                    ChatMediaDraft(
                      caption: _caption.text.trim(),
                      durationSec: _durationSec,
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(24)),
    borderSide: BorderSide.none,
  );
}

class ChatVoicePlayer extends StatefulWidget {
  final ChatMediaPayload? media;
  final Color color;
  final Color trackColor;
  final String seed;
  final Widget? overlay;

  const ChatVoicePlayer({
    super.key,
    required this.media,
    this.seed = '',
    required this.color,
    required this.trackColor,
    this.overlay,
  });

  @override
  State<ChatVoicePlayer> createState() => _ChatVoicePlayerState();
}

class _ChatVoicePlayerState extends State<ChatVoicePlayer> {
  static _ChatVoicePlayerState? _current;

  AudioPlayer? _player;
  final List<StreamSubscription<Object?>> _subs = [];
  Duration _position = Duration.zero;
  Duration _total = Duration.zero;
  bool _playing = false;
  double _speed = 1;

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer();
    _subs.addAll([
      player.onPositionChanged.listen((p) {
        if (mounted && player.state == PlayerState.playing) {
          setState(() => _position = p);
        }
      }),
      player.onDurationChanged.listen((d) {
        if (mounted) setState(() => _total = d);
      }),
      player.onPlayerStateChanged.listen((s) {
        if (mounted) setState(() => _playing = s == PlayerState.playing);
      }),
      player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _position = Duration.zero);
      }),
    ]);
    return _player = player;
  }

  Future<void> _toggle() async {
    final media = widget.media;
    if (media == null) return;
    final path = _localFile(media);
    if (path.isEmpty && !_isLink(media.url)) {
      showAppToast(context, 'Could not play audio', kind: AppToastKind.error);
      return;
    }
    try {
      final player = _ensurePlayer();
      if (_playing) {
        await player.pause();
        return;
      }
      if (_current != this) await _current?._player?.pause();
      _current = this;
      if (player.state == PlayerState.paused) {
        await player.resume();
      } else {
        await player.play(
          path.isNotEmpty ? DeviceFileSource(path) : UrlSource(media.url),
        );
        await player.setPlaybackRate(_speed);
      }
    } catch (_) {
      if (mounted) {
        showAppToast(context, 'Could not play audio', kind: AppToastKind.error);
      }
    }
  }

  @override
  void dispose() {
    if (_current == this) _current = null;
    for (final sub in _subs) {
      sub.cancel();
    }
    _player?.dispose();
    super.dispose();
  }

  Future<void> _cycleSpeed() async {
    final next = _speed == 1
        ? 1.5
        : _speed == 1.5
        ? 2.0
        : 1.0;
    setState(() => _speed = next);
    await _player?.setPlaybackRate(next);
  }

  void _seek(double fraction, int totalMs) {
    if (totalMs <= 0) return;
    final to = Duration(
      milliseconds: (totalMs * fraction.clamp(0.0, 1.0)).round(),
    );
    setState(() => _position = to);
    _player?.seek(to);
  }

  @override
  Widget build(BuildContext context) {
    final seconds = widget.media?.durationSec ?? _total.inSeconds;
    final total = _total.inMilliseconds > 0
        ? _total.inMilliseconds
        : seconds * 1000;
    final progress = total > 0
        ? (_position.inMilliseconds / total).clamp(0.0, 1.0)
        : 0.0;
    final screen = MediaQuery.sizeOf(context).width;
    final waveWidth = (math.min(screen * 0.78, 420) - 190)
        .clamp(60.0, 140.0)
        .toDouble();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _toggle,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: widget.trackColor,
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ?widget.overlay,
                Icon(
                  widget.overlay != null
                      ? Icons.arrow_upward_rounded
                      : _playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: widget.overlay != null ? 20 : 24,
                  color: widget.color,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _seek(d.localPosition.dx / waveWidth, total),
          child: CustomPaint(
            size: Size(waveWidth, 28),
            painter: _WavePainter(
              seed: widget.seed.hashCode,
              progress: progress,
              color: widget.color,
              trackColor: widget.color.withValues(alpha: 0.3),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 34,
          child: Text(
            chatClock(
              _position > Duration.zero ? _position.inSeconds : seconds,
            ),
            maxLines: 1,
            softWrap: false,
            style: WaUi.caption.copyWith(
              color: widget.color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: _cycleSpeed,
          child: Container(
            width: 34,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.trackColor,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              '${_speed == _speed.roundToDouble() ? _speed.round() : _speed}x',
              maxLines: 1,
              softWrap: false,
              style: WaUi.caption.copyWith(
                color: widget.color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
