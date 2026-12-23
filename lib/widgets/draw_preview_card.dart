import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/widgets/draw_countdown.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

/// Publish preview and marketing card aligned with BarQody Draws plan (page 7).
class DrawPublishPreviewCard extends StatelessWidget {
  const DrawPublishPreviewCard({
    super.key,
    required this.title,
    required this.businessName,
  this.startsAt,
    required this.endsAt,
    this.coverImage,
    this.coverBase64,
    this.prizes = const [],
    this.winnerCount = 1,
    this.drawType,
    this.typePreviewLines = const [],
    this.requiredLabels = const [],
    this.bonusLabels = const [],
    this.fairnessNote,
    this.lockNote,
  });

  final String title;
  final String businessName;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? coverImage;
  final String? coverBase64;
  final List<DrawPrize> prizes;
  final int winnerCount;
  final String? drawType;
  final List<String> typePreviewLines;
  final List<String> requiredLabels;
  final List<String> bonusLabels;
  final String? fairnessNote;
  final String? lockNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typeLabel =
        drawType != null ? l10n.drawTypeTitle(drawType!) : null;

    return Container(
      decoration: DrawRef.cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _coverArea(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (typeLabel != null) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: DrawRef.fieldBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      typeLabel,
                      style: DrawRef.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(title, style: DrawRef.h1.copyWith(fontSize: 20)),
                const SizedBox(height: 4),
                Text(businessName, style: DrawRef.caption),
                if (startsAt != null || endsAt != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: DrawRef.fieldBg,
                      borderRadius: BorderRadius.circular(DrawRef.radius),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (startsAt != null)
                          Text(
                            'Starts ${drawRefShortDate(startsAt!, withTime: true)}',
                            style: DrawRef.label,
                          ),
                        if (startsAt != null && endsAt != null)
                          const SizedBox(height: 4),
                        if (endsAt != null)
                          Text(
                            'Ends ${drawRefShortDate(endsAt!, withTime: true)}',
                            style: DrawRef.label,
                          ),
                      ],
                    ),
                  ),
                ],
                if (prizes.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Prizes', style: DrawRef.label),
                  const SizedBox(height: 6),
                  for (final p in prizes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '${l10n.prizeLabel(p.rank)}: ${p.label}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                ],
                if (typePreviewLines.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final line in typePreviewLines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(line, style: const TextStyle(fontSize: 14)),
                    ),
                ],
                const SizedBox(height: 12),
                Text(
                  context.l10n.drawsCreatePreviewWinnersLine(
                    winnerCount,
                    drawType: drawType,
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (requiredLabels.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(l10n.drawsCreateRequired, style: DrawRef.label),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final t in requiredLabels) _entryChip(t),
                    ],
                  ),
                ],
                if (bonusLabels.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(l10n.drawsBonusChances, style: DrawRef.label),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final t in bonusLabels) _entryChip(t, muted: true),
                    ],
                  ),
                ],
                if (fairnessNote != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    fairnessNote!,
                    style: DrawRef.caption,
                  ),
                ],
                if (lockNote != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    lockNote!,
                    style: const TextStyle(fontSize: 13, color: Colors.black45),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _entryChip(String label, {bool muted = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: muted ? Colors.white : DrawRef.fieldBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DrawRef.fieldBorder),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: muted ? DrawRef.muted : Colors.black87,
        ),
      ),
    );
  }

  Widget _coverArea() {
    final image = _buildCoverImage();
    return Builder(
      builder: (context) => SizedBox(
        height: 140,
        child: Stack(
          fit: StackFit.expand,
          children: [
            image ??
                Container(
                  color: const Color(0xFFF4F4F4),
                  alignment: Alignment.center,
                  child: const Icon(Icons.celebration_outlined, size: 48),
                ),
            Positioned(
              left: 12,
              top: 12,
              child: DrawEndsBadge(endsAt: endsAt),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _buildCoverImage() {
    if (coverBase64 != null && coverBase64!.startsWith('data:')) {
      try {
        final raw = coverBase64!.split(',').last;
        final bytes = base64Decode(raw);
        return Image.memory(bytes, fit: BoxFit.cover);
      } catch (_) {
        return null;
      }
    }
    if (coverImage != null && coverImage!.isNotEmpty) {
      return Image.network(coverImage!, fit: BoxFit.cover);
    }
    return null;
  }
}

class DrawHubListTile extends StatelessWidget {
  const DrawHubListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.coverImage,
    this.icon,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? coverImage;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DrawRef.page,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DrawRef.radius),
        side: const BorderSide(color: DrawRef.fieldBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: coverImage != null && coverImage!.isNotEmpty
                    ? Image.network(
                        coverImage!,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _iconBox(),
                      )
                    : _iconBox(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: DrawRef.caption,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBox() {
    return Container(
      width: 52,
      height: 52,
      color: const Color(0xFFF4F4F4),
      alignment: Alignment.center,
      child: Icon(icon ?? Icons.celebration_outlined, color: Colors.black45),
    );
  }
}

class DrawStatGrid extends StatelessWidget {
  const DrawStatGrid({super.key, required this.stats});

  final List<({String value, String label})> stats;

  @override
  Widget build(BuildContext context) {
    final columns = stats.length == 3 ? 3 : 2;
    return Column(
      children: [
        for (var i = 0; i < stats.length; i += columns)
          Padding(
            padding: EdgeInsets.only(
              bottom: i + columns < stats.length ? 8 : 0,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + columns && j < stats.length; j++) ...[
                    if (j > i) const SizedBox(width: 8),
                    Expanded(child: _cell(stats[j])),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _cell(({String value, String label}) s) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: DrawRef.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            s.label,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}