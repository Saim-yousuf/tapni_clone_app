import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class UserDrawQuizScreen extends StatefulWidget {
  const UserDrawQuizScreen({super.key, required this.draw});

  final BusinessDraw draw;

  @override
  State<UserDrawQuizScreen> createState() => _UserDrawQuizScreenState();
}

class _UserDrawQuizScreenState extends State<UserDrawQuizScreen> {
  final _repo = DrawRepo();
  final _freeText = TextEditingController();
  String? _selectedId;
  bool _busy = false;

  @override
  void dispose() {
    _freeText.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final draw = widget.draw;
    final options = draw.quizOptions;
    setState(() => _busy = true);
    final res = await _repo.completeCondition(
      draw.id,
      conditionId: '__quiz__',
      payload: options.isNotEmpty
          ? {'optionId': _selectedId, 'answer': _selectedLabel(options)}
          : {'answer': _freeText.text.trim()},
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.success) {
      Navigator.pop(context, true);
    } else {
      showAppToast(
        context,
        res.message ?? context.l10n.drawsCouldNotUpdate,
        kind: AppToastKind.error,
      );
    }
  }

  String? _selectedLabel(List<DrawQuizOption> options) {
    if (_selectedId == null) return null;
    return options
        .where((o) => o.id == _selectedId)
        .map((o) => o.label)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draw = widget.draw;
    final options = draw.quizOptions;
    final canSubmit = options.isNotEmpty
        ? _selectedId != null
        : _freeText.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: l10n.drawsTypeEntryQuiz,
        onBack: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              draw.quizQuestion ?? l10n.drawsQuizDefault,
              style: DrawRef.h1,
            ),
            const SizedBox(height: 8),
            Text(l10n.drawsQuizPickOne, style: DrawRef.caption),
            const SizedBox(height: 20),
            if (options.isNotEmpty)
              for (final o in options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color:
                        _selectedId == o.id ? Colors.black : DrawRef.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _selectedId = o.id),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          o.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _selectedId == o.id
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
            else
              TextField(
                controller: _freeText,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.drawsQuizPickOne,
                ),
              ),
            const SizedBox(height: 24),
            DrawRefPrimaryButton(
              label: l10n.drawsSubmit,
              loading: _busy,
              onPressed: !_busy && canSubmit ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}