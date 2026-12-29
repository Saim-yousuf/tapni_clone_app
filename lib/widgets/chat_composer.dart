import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';

class ChatComposer extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;
  final VoidCallback? onAttach;
  final VoidCallback? onCamera;
  final Future<void> Function()? onVoiceHoldStart;
  final Future<void> Function()? onVoiceHoldEnd;
  final Future<void> Function()? onVoiceHoldCancel;
  final bool recordingVoice;
  final ChatMessage? replyTo;
  final String replyName;
  final VoidCallback? onClearReply;

  const ChatComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSend,
    this.onAttach,
    this.onCamera,
    this.onVoiceHoldStart,
    this.onVoiceHoldEnd,
    this.onVoiceHoldCancel,
    this.recordingVoice = false,
    this.replyTo,
    this.replyName = 'Reply',
    this.onClearReply,
  });

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  static const double _size = 48;
  static const Color _recordingRed = Color(0xFFE53935);

  bool _hasText = false;
  bool _locked = false;
  bool _cancelled = false;
  double _slide = 0;
  int _seconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.trim().isNotEmpty;
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant ChatComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.recordingVoice == oldWidget.recordingVoice) return;
    _timer?.cancel();
    _seconds = 0;
    _slide = 0;
    if (widget.recordingVoice) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    } else {
      _locked = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _cancelRecording() {
    _cancelled = true;
    widget.onVoiceHoldCancel?.call();
  }

  void _onHoldMove(Offset offset) {
    if (_cancelled || _locked) return;
    if (offset.dx < -110) {
      HapticFeedback.mediumImpact();
      _cancelRecording();
      return;
    }
    if (offset.dy < -80 && widget.recordingVoice) {
      HapticFeedback.mediumImpact();
      setState(() {
        _locked = true;
        _slide = 0;
      });
      return;
    }
    setState(() => _slide = offset.dx < 0 ? offset.dx : 0);
  }

  Widget _recordingPill() {
    return Container(
      height: _size,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_size / 2),
        color: BarqodyChrome.fieldFill,
      ),
      child: Row(
        children: [
          if (_locked)
            GestureDetector(
              onTap: _cancelRecording,
              child: const Icon(
                Icons.delete_outline_rounded,
                color: _recordingRed,
                size: 24,
              ),
            )
          else
            const Icon(Icons.mic_rounded, color: _recordingRed, size: 22),
          const SizedBox(width: 8),
          Text(
            '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}',
            style: WaUi.body.copyWith(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Transform.translate(
              offset: Offset(_slide / 2, 0),
              child: Text(
                _locked ? 'Recording locked' : '‹ Slide to cancel',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WaUi.body.copyWith(color: BarqodyChrome.secondaryText),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onTextChanged() {
    final next = widget.controller.text.trim().isNotEmpty;
    if (next == _hasText) return;
    setState(() => _hasText = next);
  }

  @override
  Widget build(BuildContext context) {
    final showSend = _hasText;
    final canVoice = widget.onVoiceHoldStart != null && !showSend;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: WaUi.surface,
        border: Border(top: BorderSide(color: BarqodyChrome.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.replyTo != null) _replyBar(),
            Padding(
              key: const ValueKey('chat-composer-row'),
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: widget.recordingVoice
                        ? _recordingPill()
                        : _input(showSend),
                  ),
                  const SizedBox(width: 8),
                  if (showSend)
                    _circle(
                      icon: Icons.send_rounded,
                      color: WaUi.buttonDark,
                      onTap: widget.onSend,
                    )
                  else if (widget.recordingVoice && _locked)
                    _circle(
                      icon: Icons.send_rounded,
                      color: WaUi.buttonDark,
                      onTap: () => widget.onVoiceHoldEnd?.call(),
                    )
                  else if (canVoice)
                    _micButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _micButton() {
    final recording = widget.recordingVoice;
    return GestureDetector(
      onTap: () => showAppToast(
        context,
        'Hold to record a voice message',
        kind: AppToastKind.info,
      ),
      onLongPressStart: (_) {
        _cancelled = false;
        HapticFeedback.mediumImpact();
        widget.onVoiceHoldStart?.call();
      },
      onLongPressMoveUpdate: (d) => _onHoldMove(d.offsetFromOrigin),
      onLongPressEnd: (_) {
        if (_cancelled || _locked) return;
        widget.onVoiceHoldEnd?.call();
      },
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (recording)
            Positioned(
              bottom: _size + 28,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: WaUi.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: BarqodyChrome.divider),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 20),
                    Icon(Icons.keyboard_arrow_up_rounded, size: 20),
                  ],
                ),
              ),
            ),
          AnimatedScale(
            scale: recording ? 1.3 : 1,
            duration: const Duration(milliseconds: 150),
            child: _circle(
              icon: Icons.mic_rounded,
              color: recording ? _recordingRed : WaUi.buttonDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle({
    required IconData icon,
    required Color color,
    Color iconColor = Colors.white,
    double iconSize = 22,
    VoidCallback? onTap,
  }) {
    final child = SizedBox(
      width: _size,
      height: _size,
      child: Icon(icon, color: iconColor, size: iconSize),
    );
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: onTap == null
          ? child
          : InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: child,
            ),
    );
  }

  Widget _input(bool showSend) {
    return Container(
      constraints: const BoxConstraints(minHeight: _size, maxHeight: 132),
      padding: const EdgeInsets.only(left: 18, right: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_size / 2),
        color: BarqodyChrome.fieldFill,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              maxLines: 5,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Message',
                hintStyle: WaUi.body.copyWith(
                  color: BarqodyChrome.secondaryText,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              style: WaUi.body.copyWith(fontSize: 16),
              onSubmitted: (_) {
                if (showSend) widget.onSend();
              },
            ),
          ),
          _inputIcon(Icons.attach_file_rounded, widget.onAttach),
          if (!showSend)
            _inputIcon(Icons.photo_camera_outlined, widget.onCamera),
        ],
      ),
    );
  }

  Widget _replyBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: BarqodyChrome.fieldFill,
        borderRadius: BorderRadius.circular(WaUi.radiusMd),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.replyName,
                  style: WaUi.caption.copyWith(
                    fontSize: 12,
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  widget.replyTo!.previewLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WaUi.caption.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: widget.onClearReply,
            icon: const Icon(Icons.close_rounded, size: 20),
            color: WaUi.secondaryText,
          ),
        ],
      ),
    );
  }

  Widget _inputIcon(IconData icon, VoidCallback? onTap) {
    return SizedBox(
      height: _size,
      width: 42,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: Icon(icon, size: 24, color: BarqodyChrome.secondaryText),
      ),
    );
  }
}
