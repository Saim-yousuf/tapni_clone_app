import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/screens/chat/chat_translate_language_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/chat_ui.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';

const _quickReactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

const _moreReactions = [
  '👍',
  '👎',
  '❤️',
  '🧡',
  '💛',
  '💚',
  '💙',
  '💜',
  '🖤',
  '💔',
  '😂',
  '🤣',
  '😅',
  '😊',
  '😍',
  '🥰',
  '😘',
  '😎',
  '🤩',
  '🥳',
  '😉',
  '🙂',
  '🤔',
  '🤨',
  '😐',
  '🙄',
  '😴',
  '😮',
  '😯',
  '😱',
  '😢',
  '😭',
  '😡',
  '🤬',
  '🥺',
  '😬',
  '🤗',
  '🤭',
  '🤫',
  '😇',
  '🙏',
  '👏',
  '🙌',
  '🤝',
  '👌',
  '✌️',
  '🤞',
  '💪',
  '👀',
  '🔥',
  '✨',
  '🎉',
  '💯',
  '✅',
  '❌',
  '⭐',
  '🌹',
  '🎂',
  '☕',
  '🍔',
];

const double _barHeight = 56;
const double _itemHeight = 48;
const double _gap = 8;

String? myReaction(ChatMessage message, String myUserId) {
  for (final r in message.reactions) {
    if (r.userId == myUserId) return r.emoji;
  }
  return null;
}

Future<String?> showChatMessageActions(
  BuildContext context, {
  required ChatMessage message,
  required bool isOutgoing,
  required Rect anchor,
  required Widget preview,
  String? selected,
  bool translateEnabled = false,
}) async {
  HapticFeedback.mediumImpact();
  final result = await showGeneralDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, animation, _) => _ActionsOverlay(
      animation: animation,
      message: message,
      isOutgoing: isOutgoing,
      anchor: anchor,
      preview: preview,
      selected: selected,
      translateEnabled: translateEnabled,
    ),
  );
  if (result != 'more' || !context.mounted) return result;
  final emoji = await showAppModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _EmojiSheet(),
  );
  return emoji == null ? null : 'react:$emoji';
}

class _ActionsOverlay extends StatelessWidget {
  final Animation<double> animation;
  final ChatMessage message;
  final bool isOutgoing;
  final Rect anchor;
  final Widget preview;
  final String? selected;
  final bool translateEnabled;

  const _ActionsOverlay({
    required this.animation,
    required this.message,
    required this.isOutgoing,
    required this.anchor,
    required this.preview,
    required this.selected,
    required this.translateEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final canCopy = message.type == 'text' && message.text.trim().isNotEmpty;
    final isVoice = message.type == 'voice' && message.media != null;
    final canTranslate =
        translateEnabled && (message.text.trim().isNotEmpty || isVoice);
    final sent = !message.isLocal;
    final menuHeight = _itemHeight * (2 + (canCopy ? 1 : 0) + (canTranslate ? 1 : 0));
    final top = media.padding.top + _gap;
    final bottom = media.size.height - media.padding.bottom - _gap;
    final barSpace = sent ? _barHeight + _gap : 0.0;
    final room = bottom - top - barSpace - menuHeight - _gap;
    final bubbleHeight = math.min(anchor.height, math.max(0.0, room));
    final groupHeight = barSpace + bubbleHeight + _gap + menuHeight;
    final y = math.max(
      top,
      math.min(anchor.top - barSpace, bottom - groupHeight),
    );
    final side = isOutgoing ? Alignment.centerRight : Alignment.centerLeft;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutBack,
    );

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
          Positioned(
            top: y,
            left: anchor.left,
            width: anchor.width,
            child: Column(
              crossAxisAlignment: isOutgoing
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (sent) ...[
                  ScaleTransition(
                    scale: curved,
                    alignment: isOutgoing
                        ? Alignment.bottomRight
                        : Alignment.bottomLeft,
                    child: _reactionBar(context),
                  ),
                  const SizedBox(height: _gap),
                ],
                SizedBox(
                  height: bubbleHeight,
                  width: anchor.width,
                  child: IgnorePointer(
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.topCenter,
                        minHeight: 0,
                        maxHeight: double.infinity,
                        child: preview,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: _gap),
                Align(
                  alignment: side,
                  child: FadeTransition(
                    opacity: animation,
                    child: _menu(context, canCopy, canTranslate),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reactionBar(BuildContext context) {
    return Container(
      height: _barHeight,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: WaUi.surface,
        borderRadius: BorderRadius.circular(_barHeight / 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in _quickReactions)
              _barButton(
                selected: e == selected,
                onTap: () => Navigator.of(
                  context,
                ).pop(e == selected ? 'react:' : 'react:$e'),
                child: Text(e, style: const TextStyle(fontSize: 26)),
              ),
            _barButton(
              selected: false,
              onTap: () => Navigator.of(context).pop('more'),
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: BarqodyChrome.fieldFill,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barButton({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return InkResponse(
      onTap: onTap,
      radius: 24,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? BarqodyChrome.fieldFill : null,
          shape: BoxShape.circle,
        ),
        child: child,
      ),
    );
  }

  Widget _menu(BuildContext context, bool canCopy, bool canTranslate) {
    return Material(
      color: WaUi.surface,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 220,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _item(Icons.reply_rounded, 'Reply', () {
              Navigator.of(context).pop('reply');
            }),
            if (canCopy)
              _item(Icons.copy_rounded, 'Copy', () async {
                await Clipboard.setData(ClipboardData(text: message.text));
                if (context.mounted) Navigator.of(context).pop('copy');
              }),
            if (canTranslate)
              _item(Icons.translate_rounded, 'Translate', () {
                Navigator.of(context).pop('translate');
              }),
            _item(Icons.forward_rounded, 'Forward', () {
              Navigator.of(context).pop('forward');
            }),
          ],
        ),
      ),
    );
  }

  Widget _item(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: _itemHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: WaUi.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Icon(icon, size: 20, color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetShell extends StatelessWidget {
  final Widget child;

  const _SheetShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: WaUi.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BarqodyChrome.sheetRadius),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SheetHandleThen(
          afterHandleGap: 16,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _EmojiSheet extends StatelessWidget {
  const _EmojiSheet();

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      child: SizedBox(
        height: 280,
        child: GridView.count(
          crossAxisCount: 7,
          children: [
            for (final e in _moreReactions)
              InkResponse(
                onTap: () => Navigator.of(context).pop(e),
                child: Center(
                  child: Text(e, style: const TextStyle(fontSize: 28)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Future<bool> showChatReactions(
  BuildContext context, {
  required ChatMessage message,
  required String myUserId,
  required String peerName,
}) async {
  final remove = await showAppModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final count = message.reactions.length;
      return _SheetShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              count == 1 ? '1 reaction' : '$count reactions',
              style: WaUi.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (final r in message.reactions)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ChatRowTile(
                  title: r.userId == myUserId ? 'You' : peerName,
                  subtitle: r.userId == myUserId ? 'Tap to remove' : '',
                  leading: Text(r.emoji, style: const TextStyle(fontSize: 26)),
                  trailing: null,
                  onTap: r.userId == myUserId
                      ? () => Navigator.of(ctx).pop(true)
                      : () {},
                ),
              ),
          ],
        ),
      );
    },
  );
  return remove == true;
}

/// Opens a language picker and returns the chosen [AppLanguage.code], or
/// null if the user dismissed it without picking one.
Future<String?> pickChatTranslateLanguage(
  BuildContext context, {
  required String selected,
}) {
  return Navigator.of(context).push<String>(
    AppPageRoute(
      builder: (_) => ChatTranslateLanguageScreen(selected: selected),
    ),
  );
}

