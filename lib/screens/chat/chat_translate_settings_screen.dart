import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_languages.dart';
import 'package:tapni_app/screens/chat/chat_translate_language_screen.dart';
import 'package:tapni_app/services/translation_service.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/chat_ui.dart';

/// WhatsApp-style "Translate messages" settings: an on/off switch plus a
/// "Translate from" and "Translate to" language pair. Turning the switch on
/// without a "to" language picked first prompts for one.
class ChatTranslateSettingsScreen extends StatefulWidget {
  const ChatTranslateSettingsScreen({super.key});

  @override
  State<ChatTranslateSettingsScreen> createState() =>
      _ChatTranslateSettingsScreenState();
}

class _ChatTranslateSettingsScreenState
    extends State<ChatTranslateSettingsScreen> {
  bool _loading = true;
  bool _enabled = false;
  bool _configured = false;
  String _source = TranslationService.autoCode;
  String _target = TranslationService.defaultTargetCode;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final enabled = await TranslationService.isEnabled();
    final source = await TranslationService.sourceLanguage();
    final target = await TranslationService.targetLanguage();
    final configured =
        await TranslationService.hasSourceLanguage() &&
        await TranslationService.hasTargetLanguage();
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      _source = source;
      _target = target;
      _configured = configured;
      _loading = false;
    });
  }

  String _label(String code, {required bool allowAuto}) {
    if (allowAuto && code == TranslationService.autoCode) {
      return 'Detect language';
    }
    return AppLanguages.findByCode(code)?.displayName ?? 'English';
  }

  Future<String?> _pickSource() async {
    final picked = await Navigator.of(context).push<String>(
      AppPageRoute(
        builder: (_) => ChatTranslateLanguageScreen(
          selected: _source,
          title: 'Translate from',
          includeAutoDetect: true,
        ),
      ),
    );
    if (picked == null) return null;
    await TranslationService.setSourceLanguage(picked);
    if (mounted) setState(() => _source = picked);
    return picked;
  }

  Future<String?> _pickTarget() async {
    final picked = await Navigator.of(context).push<String>(
      AppPageRoute(
        builder: (_) =>
            ChatTranslateLanguageScreen(selected: _target, title: 'Translate to'),
      ),
    );
    if (picked == null) return null;
    await TranslationService.setTargetLanguage(picked);
    if (mounted) setState(() => _target = picked);
    return picked;
  }

  Future<void> _refreshConfigured() async {
    final configured =
        await TranslationService.hasSourceLanguage() &&
        await TranslationService.hasTargetLanguage();
    if (mounted) setState(() => _configured = configured);
  }

  /// WhatsApp only lets you flip the switch on once a "from" and "to"
  /// language are set — tapping it while unconfigured starts that flow
  /// instead of just enabling.
  Future<void> _setEnabled(bool value) async {
    if (!value) {
      await TranslationService.setEnabled(false);
      if (mounted) setState(() => _enabled = false);
      return;
    }
    if (!_configured) {
      if (await _pickSource() == null || !mounted) return;
      if (await _pickTarget() == null || !mounted) return;
      await _refreshConfigured();
      if (!_configured) return;
    }
    await TranslationService.setEnabled(true);
    if (mounted) setState(() => _enabled = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaUi.toolsScaffold,
      appBar: ChatAppBar(title: ChatAppBar.titleText('Translate messages')),
      body: _loading
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: BarqodyChrome.fieldFill,
                    borderRadius: BorderRadius.circular(WaUi.radiusLg),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Translate messages',
                        style: WaUi.body.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Switch(
                        value: _enabled,
                        activeThumbColor: Colors.white,
                        activeTrackColor: Colors.black,
                        onChanged: _setEnabled,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Translate from', style: WaUi.sectionHeader),
                const SizedBox(height: 8),
                ChatRowTile(
                  title: _label(_source, allowAuto: true),
                  leading: const Icon(Icons.translate_rounded),
                  onTap: () async {
                    await _pickSource();
                    await _refreshConfigured();
                  },
                ),
                const SizedBox(height: 16),
                Text('Translate to', style: WaUi.sectionHeader),
                const SizedBox(height: 8),
                ChatRowTile(
                  title: _label(_target, allowAuto: false),
                  leading: const Icon(Icons.g_translate_rounded),
                  onTap: () async {
                    await _pickTarget();
                    await _refreshConfigured();
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'When on, a Translate option shows up on messages and voice notes in every chat.',
                  style: WaUi.caption,
                ),
              ],
            ),
    );
  }
}
