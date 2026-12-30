import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/repository/reward_repo.dart';
import 'package:tapni_app/screens/loyalty_program/business/add_stamp_screen.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/app_toast.dart';

/// Enrolls [customerId] in [program], then opens [AddStampScreen].
/// Returns `true` when enroll succeeded (stamp screen may still be open/closed).
Future<bool> enrollCustomerAndOpenStamp({
  required BuildContext context,
  required RewardProgram program,
  required String customerId,
  String? customerName,
  String? customerUsername,
  String? customerPhoto,
}) async {
  if (customerId.trim().isEmpty) {
    showAppToast(
      context,
      context.l10n.profileNotFound,
      kind: AppToastKind.info,
    );
    return false;
  }

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        const Center(child: CircularProgressIndicator(color: Colors.black)),
  );

  final repo = RewardRepo();
  final res = await repo.enrollCustomer(program.id, customerId);
  if (!context.mounted) return false;

  RewardEnrollment? enriched;
  if (res.success && res.data != null) {
    final raw = res.data is Map ? res.data['data'] ?? res.data : res.data;
    final map = raw is Map
        ? Map<String, dynamic>.from(raw)
        : <String, dynamic>{};
    final enrollment = RewardEnrollment.fromJson(map);
    enriched = RewardEnrollment(
      id: enrollment.id,
      program: program,
      programId: program.id,
      stamps: enrollment.stamps,
      status: enrollment.status,
      customerName: customerName ?? enrollment.customerName,
      customerUsername: customerUsername ?? enrollment.customerUsername,
      customerPhoto: customerPhoto ?? enrollment.customerPhoto,
      enrolledByLabel: enrollment.enrolledByLabel,
    );
  } else if ((res.message ?? '').toLowerCase().contains('already enrolled')) {
    final list = await repo.getProgramEnrollments(program.id);
    if (!context.mounted) return false;
    final data = list.data;
    final rows = data is List
        ? data
        : (data is Map ? data['data'] as List? ?? const [] : const []);
    for (final raw in rows.whereType<Map>()) {
      final e = RewardEnrollment.fromJson(Map<String, dynamic>.from(raw));
      if (e.customerId == customerId) {
        enriched = RewardEnrollment(
          id: e.id,
          program: program,
          programId: program.id,
          stamps: e.stamps,
          status: e.status,
          customerId: e.customerId,
          customerName: customerName ?? e.customerName,
          customerUsername: customerUsername ?? e.customerUsername,
          customerPhoto: customerPhoto ?? e.customerPhoto,
          enrolledByLabel: e.enrolledByLabel,
        );
        break;
      }
    }
    if (enriched != null) {
      showAppToast(
        context,
        'Already enrolled. Opening their card.',
        kind: AppToastKind.info,
      );
    }
  }
  Navigator.of(context).pop(); // loading

  if (enriched == null) {
    showAppToast(
      context,
      res.message ?? context.l10n.failedToEnrollCustomer,
      kind: AppToastKind.error,
    );
    return false;
  }
  final target = enriched;

  await Navigator.of(context).push(
    AppPageRoute(
      builder: (_) => AddStampScreen(
        enrollment: target,
        customerName: target.customerName,
        customerUsername: target.customerUsername,
        customerPhoto: target.customerPhoto,
      ),
    ),
  );
  return true;
}
