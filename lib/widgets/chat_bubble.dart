import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/services/chat_upload_progress.dart';
import 'package:tapni_app/services/voice_translate_service.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/chat_link_card.dart';
import 'package:tapni_app/widgets/chat_media_viewer.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:tapni_app/widgets/chat_video.dart';
import 'package:tapni_app/widgets/chat_wallpaper.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isOutgoing;
  final String? peerUserId;
  final VoidCallback? onCardTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onRetry;
  final VoidCallback? onReactionTap;
  final VoidCallback? onReplyTap;
  final VoidCallback? onChangeTranslateLanguage;
  final String? translatedText;
  final bool translating;
  final bool voiceTranslating;
  final VoiceTranslateResult? voiceTranslation;
  final String? peerName;
  final bool firstOfGroup;
  final String? stableId;

  static const double _corner = 18;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isOutgoing,
    this.peerUserId,
    this.onCardTap,
    this.onLongPress,
    this.onRetry,
    this.onReactionTap,
    this.onReplyTap,
    this.onChangeTranslateLanguage,
    this.translatedText,
    this.translating = false,
    this.voiceTranslating = false,
    this.voiceTranslation,
    this.peerName,
    this.firstOfGroup = true,
    this.stableId,
  });

  bool get _uploading =>
      isOutgoing &&
      message.delivery == ChatMessageDelivery.sending &&
      const ['image', 'video', 'file', 'voice'].contains(message.type);

  bool get _failed => message.delivery == ChatMessageDelivery.failed;

  static double mediaSide(BuildContext context) =>
      math.min(MediaQuery.sizeOf(context).width * 0.68, 300);

  Widget _ring(Color color, {double size = 40, double stroke = 2.4}) {
    return SizedBox(
      width: size,
      height: size,
      child: ValueListenableBuilder<double>(
        valueListenable: ChatUploadProgress.of(message.id),
        builder: (_, value, __) => CircularProgressIndicator(
          value: value > 0.02 && value < 0.98 ? value : null,
          strokeWidth: stroke,
          color: color,
          backgroundColor: color.withValues(alpha: 0.2),
        ),
      ),
    );
  }

  Widget _mediaStatus({required bool playable}) {
    if (_uploading) {
      return Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            _ring(Colors.white, size: 44, stroke: 3),
            const Icon(
              Icons.arrow_upward_rounded,
              color: Colors.white,
              size: 22,
            ),
          ],
        ),
      );
    }
    if (_failed && onRetry != null) {
      return GestureDetector(
        onTap: onRetry,
        child: const CircleAvatar(
          radius: 28,
          backgroundColor: Colors.black54,
          child: Icon(Icons.refresh_rounded, color: Colors.white, size: 30),
        ),
      );
    }
    if (!playable) return const SizedBox.shrink();
    return const CircleAvatar(
      radius: 28,
      backgroundColor: Colors.black54,
      child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
    );
  }

  String _timeLabel() {
    final at = message.createdAt?.toLocal();
    if (at == null) return '';
    final h = at.hour > 12 ? at.hour - 12 : (at.hour == 0 ? 12 : at.hour);
    final m = at.minute.toString().padLeft(2, '0');
    final ap = at.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ap';
  }

  double _maxWidth(BuildContext context) =>
      math.min(MediaQuery.sizeOf(context).width * 0.78, 420);

  BorderRadius get _radius => BorderRadius.only(
    topLeft: Radius.circular(!isOutgoing && firstOfGroup ? 4 : _corner),
    topRight: Radius.circular(isOutgoing && firstOfGroup ? 4 : _corner),
    bottomLeft: const Radius.circular(_corner),
    bottomRight: const Radius.circular(_corner),
  );

  Widget _surface(
    BuildContext context, {
    required Widget child,
    bool inlineMeta = false,
    EdgeInsets padding = const EdgeInsets.fromLTRB(12, 8, 12, 6),
  }) {
    final meta = _metaRow(onDark: isOutgoing);
    return Align(
      alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: _maxWidth(context)),
        padding: padding,
        decoration: BoxDecoration(
          color: isOutgoing ? WaUi.buttonDark : ChatWallpaper.bubbleFill,
          borderRadius: _radius,
        ),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_hasReply) _replyQuote(),
              if (inlineMeta)
                Stack(
                  children: [
                    child,
                    Positioned(right: 0, bottom: 0, child: meta),
                  ],
                )
              else ...[
                child,
                const SizedBox(height: 2),
                Align(alignment: Alignment.centerRight, child: meta),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool get _hasReply => message.replyTo?.messageId.isNotEmpty ?? false;

  Widget _replyQuote() {
    final reply = message.replyTo;
    if (reply == null) return const SizedBox.shrink();
    final mine = peerUserId != null && reply.senderId != peerUserId;
    final accent = isOutgoing ? Colors.white : Colors.black;
    return GestureDetector(
      onTap: onReplyTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: isOutgoing
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.black.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accent, width: 4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mine ? 'You' : (peerName ?? 'Reply'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WaUi.caption.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
              Text(
                reply.preview.isNotEmpty ? reply.preview : 'Message',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: WaUi.caption.copyWith(
                  fontSize: 13,
                  color: isOutgoing
                      ? Colors.white.withValues(alpha: 0.8)
                      : WaUi.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reactionsRow() {
    if (message.reactions.isEmpty) return const SizedBox.shrink();
    final emojis = {for (final r in message.reactions) r.emoji};
    final count = message.reactions.length;
    return Transform.translate(
      offset: const Offset(0, -6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: TweenAnimationBuilder<double>(
          key: ValueKey(emojis.join()),
          tween: Tween(begin: 0.6, end: 1),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: GestureDetector(
            onTap: onReactionTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: WaUi.surface,
                borderRadius: BorderRadius.circular(WaUi.radiusPill),
                border: Border.all(color: BarqodyChrome.divider, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(emojis.join(), style: const TextStyle(fontSize: 14)),
                  if (count > 1) ...[
                    const SizedBox(width: 4),
                    Text('$count', style: WaUi.caption),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _metaRow({bool onDark = false}) {
    final time = _timeLabel();
    final peerRead = peerUserId != null && peerUserId!.isNotEmpty
        ? message.isReadBy(peerUserId!)
        : false;
    final delivery = message.delivery;
    final clockColor = onDark
        ? Colors.white.withValues(alpha: 0.85)
        : WaUi.secondaryText;
    final tickColor = onDark
        ? Colors.white.withValues(alpha: 0.75)
        : WaUi.secondaryText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (time.isNotEmpty)
          Text(
            time,
            style: TextStyle(
              fontSize: 11,
              color: onDark
                  ? Colors.white.withValues(alpha: 0.75)
                  : WaUi.secondaryText,
            ),
          ),
        if (isOutgoing) ...[
          const SizedBox(width: 4),
          GestureDetector(
            onTap: delivery == ChatMessageDelivery.failed ? onRetry : null,
            child: _deliveryIcon(
              delivery: delivery,
              peerRead: peerRead,
              clockColor: clockColor,
              tickColor: tickColor,
            ),
          ),
        ],
      ],
    );
  }

  Widget _deliveryIcon({
    required ChatMessageDelivery? delivery,
    required bool peerRead,
    required Color clockColor,
    required Color tickColor,
  }) {
    if (delivery == ChatMessageDelivery.failed) {
      return Icon(Icons.error_outline_rounded, size: 16, color: clockColor);
    }
    if (_uploading) return const SizedBox.shrink();
    if (message.isAwaitingSend) {
      return Icon(Icons.schedule_rounded, size: 16, color: clockColor);
    }
    return Icon(
      peerRead ? Icons.done_all_rounded : Icons.done_rounded,
      size: 16,
      color: peerRead ? const Color(0xFF53BDEB) : tickColor,
    );
  }

  Widget _wrapMain(Widget child) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: isOutgoing
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [child, _reactionsRow()],
      ),
    );
  }

  Widget? _localImageWidget(BuildContext context, double width) {
    if (kIsWeb) return null;
    final path = message.media?.localPath ?? '';
    if (path.isEmpty) return null;
    final file = File(path);
    if (!file.existsSync()) return null;
    return Image.file(
      file,
      width: width,
      height: width,
      fit: BoxFit.cover,
      cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
      gaplessPlayback: true,
    );
  }

  Widget _mediaFooter({bool onDark = false}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      alignment: Alignment.centerRight,
      child: _metaRow(onDark: onDark),
    );
  }

  Widget _visualMedia(
    BuildContext context, {
    required Widget content,
    required VoidCallback onTap,
  }) {
    final width = mediaSide(context);
    final caption = message.text.trim();
    return _wrapMain(
      Align(
        alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: width + 6,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isOutgoing ? WaUi.buttonDark : ChatWallpaper.bubbleFill,
            borderRadius: _radius,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_hasReply)
                Padding(
                  padding: const EdgeInsets.fromLTRB(3, 3, 3, 0),
                  child: _replyQuote(),
                ),
              GestureDetector(
                onTap: onTap,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_corner - 3),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      content,
                      if (caption.isEmpty)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black45],
                              ),
                            ),
                            child: _mediaFooter(onDark: true),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (caption.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 6, 9, 3),
                  child: (translating || translatedText != null)
                      ? _captionWithTranslation(caption)
                      : _textWithMeta(caption),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textWithMeta(String text) {
    final spacer = (isOutgoing ? 78.0 : 58.0);
    return Stack(
      children: [
        Text.rich(
          TextSpan(
            text: text,
            children: [WidgetSpan(child: SizedBox(width: spacer, height: 14))],
          ),
          style: WaUi.body.copyWith(
            color: isOutgoing ? Colors.white : WaUi.primaryText,
            height: 1.35,
          ),
        ),
        Positioned(right: 0, bottom: 0, child: _metaRow(onDark: isOutgoing)),
      ],
    );
  }

  Widget _captionWithTranslation(String caption) {
    final color = isOutgoing ? Colors.white : WaUi.primaryText;
    return GestureDetector(
      onTap: translating ? null : onChangeTranslateLanguage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            caption,
            style: WaUi.body.copyWith(color: color, height: 1.35),
          ),
          _translationLines(color),
          const SizedBox(height: 4),
          Align(alignment: Alignment.centerRight, child: _metaRow(onDark: isOutgoing)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final type = message.type;
    final media = message.media;

    if (type == 'card' &&
        message.card != null &&
        message.card!.kind.isNotEmpty) {
      return _wrapMain(
        Column(
          crossAxisAlignment: isOutgoing
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            ChatLinkCard(
              card: message.card!,
              isOutgoing: isOutgoing,
              onTap: onCardTap,
              footer: _metaRow(),
            ),
            if (message.text.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: _textBubble(context),
              ),
          ],
        ),
      );
    }

    if (type == 'image' && media != null) {
      final side = mediaSide(context);
      final local = _localImageWidget(context, side);
      if (local != null || media.hasRemoteUrl) {
        Widget broken() => Container(
          width: side,
          height: side,
          color: ChatWallpaper.bubbleFill,
          child: const Icon(Icons.broken_image_outlined),
        );
        return _visualMedia(
          context,
          onTap: () => openChatImage(context, media),
          content: Stack(
            alignment: Alignment.center,
            children: [
              local ??
                  CachedNetworkImage(
                    imageUrl: media.url,
                    width: side,
                    height: side,
                    fit: BoxFit.cover,
                    memCacheWidth:
                        (side * MediaQuery.devicePixelRatioOf(context)).round(),
                    placeholder: (_, __) => Container(
                      width: side,
                      height: side,
                      color: ChatWallpaper.bubbleFill,
                      child: const ChatLoader(),
                    ),
                    errorWidget: (_, __, ___) => broken(),
                  ),
              _mediaStatus(playable: false),
            ],
          ),
        );
      }
    }

    if (type == 'video' && media != null) {
      final side = mediaSide(context);
      return _visualMedia(
        context,
        onTap: () => openChatVideo(
          context,
          media,
          title: isOutgoing ? 'You' : (peerName ?? ''),
          subtitle: _timeLabel(),
        ),
        content: SizedBox(
          width: side,
          height: side * 0.75,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: ChatVideoThumb(media: media)),
              _mediaStatus(playable: true),
              if ((media.durationSec ?? 0) > 0)
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      chatClock(media.durationSec!),
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (type == 'file' && media != null) {
      return _wrapMain(
        GestureDetector(
          onTap: () => openChatFile(context, media),
          child: _surface(
            context,
            child: _attachmentRow(
              icon: Icons.insert_drive_file_outlined,
              label: media.fileName.isNotEmpty ? media.fileName : 'File',
              ring: _uploading,
            ),
          ),
        ),
      );
    }

    if (type == 'voice') {
      final color = isOutgoing ? Colors.white : WaUi.primaryText;
      return _wrapMain(
        _surface(
          context,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ChatVoicePlayer(
                    key: ValueKey('voice-${stableId ?? message.id}'),
                    media: media,
                    seed: stableId ?? message.id,
                    color: color,
                    trackColor: isOutgoing
                        ? Colors.white.withValues(alpha: 0.16)
                        : Colors.black.withValues(alpha: 0.07),
                    overlay: _uploading
                        ? _ring(isOutgoing ? Colors.white : Colors.black)
                        : null,
                  ),
                  if (!_uploading && voiceTranslating) ...[
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: color.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ],
              ),
              if (voiceTranslation != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _voiceTranslationPanel(color),
                ),
            ],
          ),
        ),
      );
    }

    final label = message.text;
    if (translating || translatedText != null) {
      return _wrapMain(_textBubbleTranslated(context, label));
    }
    return _wrapMain(_textBubble(context, fallback: label));
  }

  /// WhatsApp-style: the translation sits inside the same bubble as the
  /// original text, separated by a thin divider, instead of a second
  /// floating card.
  Widget _textBubbleTranslated(BuildContext context, String original) {
    final color = isOutgoing ? Colors.white : WaUi.primaryText;
    return _surface(
      context,
      child: GestureDetector(
        onTap: translating ? null : onChangeTranslateLanguage,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              original,
              style: WaUi.body.copyWith(color: color, height: 1.35),
            ),
            _translationLines(color),
          ],
        ),
      ),
    );
  }

  /// Divider + "Translating…"/"Translated" + text, reused under a caption
  /// or a plain-text bubble so both look the same.
  Widget _translationLines(Color color) {
    final divider = (isOutgoing ? Colors.white : Colors.black).withValues(
      alpha: 0.14,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Container(height: 1, color: divider),
        const SizedBox(height: 8),
        if (translating)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 13,
                height: 13,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: color.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Translating...',
                style: WaUi.caption.copyWith(color: color.withValues(alpha: 0.75)),
              ),
            ],
          )
        else ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.translate_rounded,
                size: 13,
                color: color.withValues(alpha: 0.65),
              ),
              const SizedBox(width: 6),
              Text(
                'Translated',
                style: WaUi.caption.copyWith(color: color.withValues(alpha: 0.65)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            translatedText ?? '',
            style: WaUi.body.copyWith(color: color, height: 1.35),
          ),
        ],
      ],
    );
  }

  Widget _voiceTranslationPanel(Color color) {
    final result = voiceTranslation;
    if (result == null || result.failure != null) return const SizedBox.shrink();
    final divider = (isOutgoing ? Colors.white : Colors.black).withValues(
      alpha: 0.14,
    );
    return GestureDetector(
      onTap: onChangeTranslateLanguage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 1, color: divider),
          const SizedBox(height: 8),
          Text(
            result.transcript,
            style: WaUi.caption.copyWith(
              color: color.withValues(alpha: 0.75),
              fontStyle: FontStyle.italic,
            ),
          ),
          if ((result.translated ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.translate_rounded,
                  size: 13,
                  color: color.withValues(alpha: 0.65),
                ),
                const SizedBox(width: 6),
                Text(
                  'Translated',
                  style: WaUi.caption.copyWith(
                    color: color.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              result.translated!,
              style: WaUi.body.copyWith(color: color, height: 1.35),
            ),
          ],
        ],
      ),
    );
  }

  Widget _attachmentRow({
    required IconData icon,
    required String label,
    bool ring = false,
  }) {
    final color = isOutgoing ? Colors.white : WaUi.primaryText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isOutgoing
                ? Colors.white.withValues(alpha: 0.16)
                : Colors.black.withValues(alpha: 0.07),
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (ring) _ring(color),
              Icon(
                ring ? Icons.arrow_upward_rounded : icon,
                size: ring ? 20 : 22,
                color: color,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: WaUi.body.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _textBubble(BuildContext context, {String? fallback}) {
    return _surface(
      context,
      inlineMeta: true,
      child: Text.rich(
        TextSpan(
          text: fallback ?? message.text,
          children: [
            WidgetSpan(
              child: SizedBox(width: isOutgoing ? 78 : 58, height: 14),
            ),
          ],
        ),
        style: WaUi.body.copyWith(
          color: isOutgoing ? Colors.white : WaUi.primaryText,
          height: 1.35,
        ),
      ),
    );
  }
}
