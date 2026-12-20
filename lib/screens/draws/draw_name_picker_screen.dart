import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';

class DrawNamePickerScreen extends StatefulWidget {
  const DrawNamePickerScreen({super.key, required this.drawId});

  final String drawId;

  @override
  State<DrawNamePickerScreen> createState() => _DrawNamePickerScreenState();
}

class _DrawNamePickerScreenState extends State<DrawNamePickerScreen> {
  final _repo = DrawRepo();
  final _names = TextEditingController();
  bool _busy = false;
  String? _winner;
  Timer? _spin;

  @override
  void dispose() {
    _spin?.cancel();
    _names.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    if (_busy) return;
    final l10n = context.l10n;
    setState(() => _busy = true);
    final lines = _names.text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length < 2) {
      setState(() => _busy = false);
      showAppToast(
        context,
        l10n.drawsNamePickerMinNames,
        kind: AppToastKind.warning,
      );
      return;
    }
    final random = Random();
    _spin?.cancel();
    var ticks = 0;
    _spin = Timer.periodic(const Duration(milliseconds: 80), (t) {
      ticks += 1;
      setState(() => _winner = lines[random.nextInt(lines.length)]);
      if (ticks > 28) {
        t.cancel();
        _finishPick(lines);
      }
    });
  }

  Future<void> _finishPick(List<String> lines) async {
    final res = await _repo.namePickerPick(
      widget.drawId,
      names: lines.join('\n'),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.success) {
      final data = res.data is Map ? res.data['data'] ?? res.data : res.data;
      final winners = data is Map ? data['winners'] as List? : null;
      if (winners != null && winners.isNotEmpty) {
        final first = winners.first;
        if (first is Map) {
          setState(() => _winner = first['name']?.toString());
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            BarqodyTitleBar(
              title: l10n.drawsNamePickerTitle,
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _names,
                        maxLines: null,
                        expands: true,
                        decoration: InputDecoration(
                          hintText: l10n.drawsNamePickerPasteHint,
                        ),
                      ),
                    ),
                    if (_winner != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _winner!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy ? null : _pick,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(
                        _busy
                            ? l10n.drawsNamePickerPicking
                            : l10n.drawsNamePickerPickWinner,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}