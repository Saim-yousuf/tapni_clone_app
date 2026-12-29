import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/chat_media_viewer.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:video_player/video_player.dart';

String chatClock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

String? chatVideoPoster(String url) {
  if (!url.contains('res.cloudinary.com') || !url.contains('/video/upload/')) {
    return null;
  }
  final framed = url.replaceFirst(
    '/video/upload/',
    '/video/upload/so_0,w_600,q_auto/',
  );
  final dot = framed.lastIndexOf('.');
  final slash = framed.lastIndexOf('/');
  return dot > slash ? '${framed.substring(0, dot)}.jpg' : '$framed.jpg';
}

class ChatVideoThumb extends StatefulWidget {
  final ChatMediaPayload media;

  const ChatVideoThumb({super.key, required this.media});

  @override
  State<ChatVideoThumb> createState() => _ChatVideoThumbState();
}

class _ChatVideoThumbState extends State<ChatVideoThumb> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    final path = widget.media.localPath;
    if (kIsWeb || path.isEmpty || !File(path).existsSync()) return;
    final controller = VideoPlayerController.file(File(path));
    _controller = controller;
    controller
        .initialize()
        .then((_) {
          if (mounted) setState(() {});
        })
        .catchError((_) {});
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const plain = ColoredBox(color: Color(0xFF1C1C1E));
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      final size = controller.value.size;
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: VideoPlayer(controller),
          ),
        ),
      );
    }
    final poster = chatVideoPoster(widget.media.url);
    if (poster == null) return plain;
    return CachedNetworkImage(
      imageUrl: poster,
      fit: BoxFit.cover,
      memCacheWidth: 600,
      placeholder: (_, __) => plain,
      errorWidget: (_, __, ___) => plain,
    );
  }
}

class ChatVideoPreview extends StatelessWidget {
  final String path;
  final ValueChanged<int> onDuration;

  const ChatVideoPreview({
    super.key,
    required this.path,
    required this.onDuration,
  });

  @override
  Widget build(BuildContext context) =>
      _ChatPlayer(path: path, autoPlay: false, onDuration: onDuration);
}

class ChatVideoScreen extends StatelessWidget {
  final String path;
  final String url;
  final String title;
  final String subtitle;

  const ChatVideoScreen({
    super.key,
    required this.path,
    required this.url,
    this.title = '',
    this.subtitle = '',
  });

  @override
  Widget build(BuildContext context) {
    return ChatViewerScaffold(
      child: Stack(
        children: [
          Positioned.fill(
            child: _ChatPlayer(path: path, url: url, autoPlay: true),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 96,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 72,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title.isNotEmpty)
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WaUi.body.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: WaUi.caption.copyWith(color: Colors.white70),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatPlayer extends StatefulWidget {
  final String path;
  final String url;
  final bool autoPlay;
  final ValueChanged<int>? onDuration;

  const _ChatPlayer({
    required this.path,
    this.url = '',
    required this.autoPlay,
    this.onDuration,
  });

  @override
  State<_ChatPlayer> createState() => _ChatPlayerState();
}

class _ChatPlayerState extends State<_ChatPlayer> {
  late final VideoPlayerController _controller;
  Timer? _hide;
  bool _controls = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.path.isNotEmpty
        ? VideoPlayerController.file(File(widget.path))
        : VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller.addListener(_refresh);
    _controller
        .initialize()
        .then((_) {
          if (!mounted) return;
          widget.onDuration?.call(_controller.value.duration.inSeconds);
          if (widget.autoPlay) _play();
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _play() {
    final value = _controller.value;
    if (value.position >= value.duration) _controller.seekTo(Duration.zero);
    _controller.play();
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 2), () {
      if (mounted && _controller.value.isPlaying) {
        setState(() => _controls = false);
      }
    });
  }

  void _toggle() {
    if (_controller.value.isPlaying) {
      _hide?.cancel();
      _controller.pause();
      setState(() => _controls = true);
    } else {
      _play();
    }
  }

  void _tapVideo() {
    setState(() => _controls = !_controls);
  }

  @override
  void dispose() {
    _hide?.cancel();
    _controller.removeListener(_refresh);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.value;
    if (_failed) {
      return Center(
        child: Text(
          'Could not play video',
          style: WaUi.body.copyWith(color: Colors.white),
        ),
      );
    }
    if (!value.isInitialized) return const ChatLoader(color: Colors.white);
    final showControls = _controls || !value.isPlaying;
    final time = WaUi.caption.copyWith(color: Colors.white);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tapVideo,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: value.aspectRatio,
              child: VideoPlayer(_controller),
            ),
          ),
          if (value.isBuffering && value.isPlaying)
            const ChatLoader(color: Colors.white),
          if (showControls)
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
                fixedSize: const Size(68, 68),
              ),
              iconSize: 40,
              onPressed: _toggle,
              icon: Icon(
                value.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
          if (showControls)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ColoredBox(
                color: Colors.black45,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Text(chatClock(value.position.inSeconds), style: time),
                      const SizedBox(width: 12),
                      Expanded(
                        child: VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          colors: const VideoProgressColors(
                            playedColor: Colors.white,
                            bufferedColor: Colors.white38,
                            backgroundColor: Colors.white24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(chatClock(value.duration.inSeconds), style: time),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
