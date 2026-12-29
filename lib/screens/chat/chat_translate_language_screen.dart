import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_languages.dart';
import 'package:tapni_app/services/translation_service.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/chat_ui.dart';

class ChatTranslateLanguageScreen extends StatefulWidget {
  final String selected;
  final String title;
  final bool includeAutoDetect;

  const ChatTranslateLanguageScreen({
    super.key,
    required this.selected,
    this.title = 'Translate to',
    this.includeAutoDetect = false,
  });

  @override
  State<ChatTranslateLanguageScreen> createState() =>
      _ChatTranslateLanguageScreenState();
}

class _ChatTranslateLanguageScreenState
    extends State<ChatTranslateLanguageScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final languages = AppLanguages.all.where((l) {
      if (q.isEmpty) return true;
      return l.englishName.toLowerCase().contains(q) ||
          l.nativeName.toLowerCase().contains(q);
    }).toList();
    final showAutoDetect =
        widget.includeAutoDetect && 'detect language'.contains(q);

    return Scaffold(
      backgroundColor: WaUi.toolsScaffold,
      appBar: ChatAppBar(title: ChatAppBar.titleText(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search language',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: BarqodyChrome.fieldFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(WaUi.radiusLg),
                  borderSide: BorderSide.none,
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: languages.length + (showAutoDetect ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (showAutoDetect) {
                  if (i == 0) {
                    final isSelected =
                        widget.selected == TranslationService.autoCode;
                    return ListTile(
                      title: Text('Detect language', style: WaUi.body),
                      trailing: isSelected
                          ? Icon(Icons.check_rounded, color: WaUi.primaryText)
                          : null,
                      onTap: () => Navigator.of(
                        context,
                      ).pop(TranslationService.autoCode),
                    );
                  }
                  i -= 1;
                }
                final lang = languages[i];
                final isSelected = lang.code == widget.selected;
                return ListTile(
                  title: Text(lang.displayName, style: WaUi.body),
                  trailing: isSelected
                      ? Icon(Icons.check_rounded, color: WaUi.primaryText)
                      : null,
                  onTap: () => Navigator.of(context).pop(lang.code),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
