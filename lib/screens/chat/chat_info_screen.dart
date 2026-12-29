import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/l10n/app_languages.dart';
import 'package:tapni_app/models/chat_thread_summary.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/repository/chat_repo.dart';
import 'package:tapni_app/screens/chat/chat_privacy_screen.dart';
import 'package:tapni_app/screens/chat/chat_translate_settings_screen.dart';
import 'package:tapni_app/screens/scanned_profile_screen.dart';
import 'package:tapni_app/services/translation_service.dart';
import 'package:tapni_app/utils/app_motion.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/auth_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/chat_ui.dart';

class ChatInfoScreen extends StatefulWidget {
  final String threadId;
  final ChatPeerSummary peer;

  const ChatInfoScreen({super.key, required this.threadId, required this.peer});

  @override
  State<ChatInfoScreen> createState() => _ChatInfoScreenState();
}

class _ChatInfoScreenState extends State<ChatInfoScreen> {
  bool _translateEnabled = false;
  String _translateTarget = TranslationService.defaultTargetCode;

  @override
  void initState() {
    super.initState();
    _loadTranslateSettings();
  }

  Future<void> _loadTranslateSettings() async {
    final enabled = await TranslationService.isEnabled();
    final target = await TranslationService.targetLanguage();
    if (mounted) {
      setState(() {
        _translateEnabled = enabled;
        _translateTarget = target;
      });
    }
  }

  Future<void> _openTranslateSettings(BuildContext context) async {
    await Navigator.of(
      context,
    ).push(AppPageRoute(builder: (_) => const ChatTranslateSettingsScreen()));
    _loadTranslateSettings();
  }

  Future<void> _block(BuildContext context) async {
    final ok = await showAppDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => Dialog(
        backgroundColor: WaUi.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BarqodyChrome.modalRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Block this user?',
                textAlign: TextAlign.center,
                style: WaUi.toolsTitleOf(size: 20, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'They will not be able to message you on BarQody.',
                textAlign: TextAlign.center,
                style: WaUi.caption.copyWith(height: 1.4),
              ),
              const SizedBox(height: 24),
              PillButton(
                label: 'Block',
                onPressed: () => Navigator.pop(ctx, true),
              ),
              const SizedBox(height: 12),
              PillButton(
                label: 'Cancel',
                filled: false,
                onPressed: () => Navigator.pop(ctx, false),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final res = await ChatRepo().blockUser(widget.peer.id);
    if (!context.mounted) return;
    showAppToast(
      context,
      res.success ? 'Blocked' : (res.message ?? 'Could not block'),
      kind: res.success ? AppToastKind.success : AppToastKind.error,
    );
    if (res.success) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.watch<ChatProvider>().messagesFor(widget.threadId);
    final media = messages.where((m) => m.type == 'image').toList();
    final peer = widget.peer;
    final translateTargetName =
        AppLanguages.findByCode(_translateTarget)?.displayName ?? 'English';
    final translateSubtitle = _translateEnabled
        ? 'On · $translateTargetName'
        : 'Off';

    return Scaffold(
      backgroundColor: WaUi.toolsScaffold,
      appBar: ChatAppBar(title: ChatAppBar.titleText('Chat info')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Center(child: ChatAvatar(photoUrl: peer.profilePhoto, size: 96)),
          const SizedBox(height: 12),
          Text(
            peer.displayName,
            textAlign: TextAlign.center,
            style: WaUi.toolsTitleOf(size: 20, weight: FontWeight.w700),
          ),
          if (peer.username.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '@${peer.username}',
              textAlign: TextAlign.center,
              style: WaUi.caption,
            ),
            const SizedBox(height: 20),
            AuthPrimaryPillButton(
              label: 'View profile',
              onPressed: () {
                Navigator.of(context).push(
                  AppPageRoute(
                    builder: (_) =>
                        ScannedProfileScreen(username: peer.username),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 28),
          if (media.isNotEmpty) ...[
            Text('Photos', style: WaUi.sectionHeader),
            const SizedBox(height: 10),
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: media.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final url = media[i].media?.url ?? '';
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(WaUi.radiusMd),
                    child: Image.network(
                      url,
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(
                        width: 88,
                        height: 88,
                        child: ColoredBox(
                          color: BarqodyChrome.fieldFill,
                          child: Icon(
                            Icons.image_outlined,
                            color: WaUi.secondaryText,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
          ChatRowTile(
            title: 'Who can message you',
            leading: const Icon(Icons.lock_outline_rounded),
            onTap: () {
              Navigator.of(
                context,
              ).push(AppPageRoute(builder: (_) => const ChatPrivacyScreen()));
            },
          ),
          const SizedBox(height: 8),
          ChatRowTile(
            title: 'Translate messages',
            subtitle: translateSubtitle,
            leading: const Icon(Icons.translate_rounded),
            onTap: () => _openTranslateSettings(context),
          ),
          const SizedBox(height: 8),
          ChatRowTile(
            title: 'Block ${peer.displayName}',
            titleColor: const Color(0xFFC62828),
            leading: const Icon(Icons.block_rounded, color: Color(0xFFC62828)),
            trailing: null,
            onTap: () => _block(context),
          ),
        ],
      ),
    );
  }
}
