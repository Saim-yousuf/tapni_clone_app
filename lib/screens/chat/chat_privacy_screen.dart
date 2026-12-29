import 'package:flutter/material.dart';
import 'package:tapni_app/repository/chat_repo.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/chat_ui.dart';

class ChatPrivacyScreen extends StatefulWidget {
  const ChatPrivacyScreen({super.key});

  @override
  State<ChatPrivacyScreen> createState() => _ChatPrivacyScreenState();
}

class _ChatPrivacyScreenState extends State<ChatPrivacyScreen> {
  final _repo = ChatRepo();
  bool _loading = true;
  String _value = 'everyone';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await _repo.getSettings();
    if (!mounted) return;
    if (res.success && res.data is Map) {
      final v = (res.data as Map)['messagePrivacy']?.toString();
      if (v != null && v.isNotEmpty) _value = v;
    }
    setState(() => _loading = false);
  }

  Future<void> _set(String value) async {
    setState(() {
      _value = value;
      _saving = true;
    });
    final res = await _repo.updateSettings(messagePrivacy: value);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!res.success) {
      showAppToast(
        context,
        res.message ?? 'Could not save',
        kind: AppToastKind.error,
      );
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaUi.toolsScaffold,
      appBar: ChatAppBar(title: ChatAppBar.titleText('Who can message you')),
      body: _loading
          ? const ChatLoader()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                SizedBox(
                  height: 2,
                  child: _saving
                      ? const LinearProgressIndicator(
                          color: Colors.black,
                          backgroundColor: BarqodyChrome.fieldFill,
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                _tile('Everyone', 'everyone'),
                _tile('Contacts only', 'contacts'),
                _tile('Nobody', 'nobody'),
                const SizedBox(height: 8),
                Text(
                  'Contacts are people you saved in BarQody. Default is open to everyone.',
                  style: WaUi.caption.copyWith(height: 1.45),
                ),
              ],
            ),
    );
  }

  Widget _tile(String label, String value) {
    final selected = _value == value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ChatRowTile(
        title: label,
        trailing: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color: selected ? Colors.black : BarqodyChrome.secondaryText,
        ),
        onTap: () => _set(value),
      ),
    );
  }
}
