import 'package:tapni_app/widgets/draw_ui_kit.dart';
import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';

/// Full-line countdown for detail screens, e.g. "3 days 04 h left".
class DrawCountdownHero extends StatelessWidget {
  const DrawCountdownHero({
    super.key,
    required this.endsAt,
    required this.l10n,
    this.colorSeed = '',
  });

  final DateTime? endsAt;
  final AppLocalizations l10n;
  final String colorSeed;

  @override
  Widget build(BuildContext context) {
    final ends = endsAt;
    if (ends == null) {
      return _box(Icons.all_inclusive_rounded, l10n.drawsOpenUntilEnded);
    }
    final diff = ends.difference(DateTime.now());
    if (diff.isNegative) {
      return _box(Icons.event_busy_outlined, l10n.drawsHasEnded);
    }
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final mins = diff.inMinutes % 60;
    final label = days >= 1
        ? l10n.drawsDaysHoursLeft(days, hours)
        : l10n.drawsHoursMinutesLeft(diff.inHours, mins);
    return _box(Icons.schedule_rounded, label);
  }

  Widget _box(IconData icon, String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: DrawCardColors.of(colorSeed),
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.card_giftcard_rounded,
              size: 28,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: Colors.white70),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Badge on cover images: "ENDS IN 3 DAYS" (Draws plan page 5 / 7).
class DrawEndsBadge extends StatelessWidget {
  const DrawEndsBadge({
    super.key,
    required this.endsAt,
    this.l10n,
    this.compact = true,
    this.status,
  });

  final DateTime? endsAt;
  final AppLocalizations? l10n;
  final bool compact;
  final String? status;

  @override
  Widget build(BuildContext context) {
    final strings = l10n ?? context.l10n;
    final label = _label(strings);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  String _label(AppLocalizations strings) {
    if (status == 'ended') return strings.drawsCountdownEnded;
    final ends = endsAt;
    if (ends == null) return strings.drawsCountdownOpen;
    final diff = ends.difference(DateTime.now());
    if (diff.isNegative) return strings.drawsCountdownEnded;
    if (diff.inDays >= 1) {
      return strings.drawsCountdownEndsInDays(diff.inDays);
    }
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    if (h < 1) return strings.drawsCountdownEndsSoon;
    return strings.drawsCountdownEndsInHm(h, m);
  }
}

class DrawCountdownLabel extends StatelessWidget {
  const DrawCountdownLabel({
    super.key,
    required this.endsAt,
    required this.l10n,
  });

  final DateTime? endsAt;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ends = endsAt;
    if (ends == null) {
      return Text(
        l10n.drawsCountdownOpen,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
      );
    }
    final diff = ends.difference(DateTime.now());
    if (diff.isNegative) {
      return Text(
        l10n.drawsCountdownEnded,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
      );
    }
    if (diff.inDays >= 1) {
      return Text(
        l10n.drawsCountdownEndsInDays(diff.inDays),
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
      );
    }
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    if (h < 1) {
      return Text(
        l10n.drawsCountdownEndsSoon,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
      );
    }
    return Text(
      l10n.drawsCountdownEndsInHm(h, m),
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
    );
  }
}