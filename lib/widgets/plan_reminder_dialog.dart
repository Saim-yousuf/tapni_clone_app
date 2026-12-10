import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/plan_state.dart';
import 'package:tapni_app/providers/auth_provider.dart';
import 'package:tapni_app/providers/subscription_provider.dart';
import 'package:tapni_app/utils/preference_helper.dart';
import 'package:tapni_app/utils/release_features.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/pro_upgrade_sheet.dart';

class PlanReminder {
  PlanReminder._();

  static final Map<String, String> _shownThisRun = {};
  static bool _busy = false;

  static Future<void> maybeShow(BuildContext context) async {
    if (!ReleaseFeatures.canUseBusinessPro || _busy) return;
    final userId = context.read<AuthProvider>().activeAccount?.userId ?? '';
    if (userId.isEmpty) return;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (_shownThisRun[userId] == today) return;
    _busy = true;
    try {
      final provider = context.read<SubscriptionProvider>();
      await provider.checkSubscriptionStatus();
      final plan = provider.planState;
      if (!context.mounted || plan == null || !plan.needsRenewal) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;

      final key = 'plan_reminder_$userId';
      if (plan.isExpiring &&
          SharedPrefHelper.getObject(key)?['day'] == today) {
        return;
      }
      _shownThisRun[userId] = today;
      SharedPrefHelper.putObject(key, {'day': today});

      final renew = await showDialog<bool>(
        context: context,
        builder: (_) => PlanReminderDialog(plan: plan),
      );
      if (renew == true && context.mounted) SubcriptionSheet.show(context);
    } finally {
      _busy = false;
    }
  }
}

class PlanReminderDialog extends StatelessWidget {
  const PlanReminderDialog({super.key, required this.plan});

  final PlanState plan;

  static const Color _gold = Color(0xFFF2C66D);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      plan.message,
                      textAlign: TextAlign.center,
                      style: WaUi.body.copyWith(fontSize: 14, height: 1.45),
                    ),
                    const SizedBox(height: 16),
                    for (final point in plan.points) _point(point),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Renew plan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        foregroundColor: WaUi.secondaryText,
                      ),
                      child: const Text('Later'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111111), Color(0xFF2E2A24)],
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _gold.withValues(alpha: 0.14),
              border: Border.all(color: _gold.withValues(alpha: 0.5)),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: _gold,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'BARQODY BUSINESS',
            style: TextStyle(
              color: _gold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            plan.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.2,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  Widget _point(String text) {
    final off = plan.isExpired && !text.contains('safe');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(
            off ? Icons.pause_circle_outline_rounded : Icons.check_circle_rounded,
            size: 19,
            color: off ? const Color(0xFFB45309) : const Color(0xFF1B6B3F),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: WaUi.body.copyWith(fontSize: 13.5)),
          ),
        ],
      ),
    );
  }
}
