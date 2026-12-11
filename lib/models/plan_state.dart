import 'package:intl/intl.dart';

class PlanState {
  const PlanState({
    required this.state,
    this.daysLeft = 0,
    this.graceDaysLeft = 0,
    this.endDate,
  });

  final String state;
  final int daysLeft;
  final int graceDaysLeft;
  final DateTime? endDate;

  bool get isExpiring => state == 'expiring';
  bool get isGrace => state == 'grace';
  bool get isExpired => state == 'expired';
  bool get needsRenewal => isExpiring || isGrace || isExpired;

  static String _days(int n) => '$n ${n == 1 ? 'day' : 'days'}';

  String get title {
    if (isExpiring) return 'Your plan ends in ${_days(daysLeft)}';
    if (isGrace) return 'Your plan has ended';
    return 'Renew your plan';
  }

  String get message {
    if (isExpiring) {
      return 'Renew now to keep your business running. The days you have left are added to the new plan.';
    }
    if (isGrace) {
      return 'Everything still works for ${_days(graceDaysLeft)}. Renew before then so orders do not stop.';
    }
    return 'New orders and bookings are paused. Renew to start receiving them again.';
  }

  String get shortMessage {
    if (isExpiring) return 'Renew early, your days are kept.';
    if (isGrace) return 'Orders stop in ${_days(graceDaysLeft)}. Tap to renew.';
    return 'Orders are paused. Tap to renew.';
  }

  String get summary {
    if (needsRenewal) return shortMessage;
    final end = endDate?.toLocal();
    if (end == null) return 'Active';
    return 'Active until ${DateFormat('d MMM yyyy').format(end)}';
  }

  List<String> get points => isExpired
      ? const [
          'New orders and bookings are off',
          'Your business is hidden from Explore',
          'Your data and past orders are safe',
        ]
      : const [
          'Keep receiving orders and bookings',
          'Stay visible on Explore',
          'Keep all your business tools',
        ];

  static PlanState? fromJson(Object? json) {
    if (json is! Map) return null;
    return PlanState(
      state: json['state']?.toString() ?? 'none',
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
      graceDaysLeft: (json['graceDaysLeft'] as num?)?.toInt() ?? 0,
      endDate: DateTime.tryParse(json['endDate']?.toString() ?? ''),
    );
  }
}
