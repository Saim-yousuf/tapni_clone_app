import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/utils/draw_catalog.dart';

class DrawCreateDefaults {
  static Map<String, dynamic> bodyForType({
    required String type,
    required String title,
    required List<DrawPrize> prizes,
    required DateTime startsAt,
    required DateTime endsAt,
    required int winnerCount,
    required int maxEntries,
    required String audience,
    required String audienceCity,
    required List<DrawCondition> conditions,
    String? coverImage,
    String? quizQuestion,
    String? quizAnswer,
    String? matchTitle,
    DateTime? matchStartsAt,
    List<String>? matchTeams,
    bool matchCollectScore = false,
    String? voteQuestion,
    List<Map<String, dynamic>>? voteOptions,
    bool voteIncludesInDraw = true,
    String? namePickerSource,
    int namePickerWinnerCount = 1,
    bool namePickerDedupe = true,
    double purchaseMinAmount = 0,
    bool allowPurchaseCondition = true,
    bool publish = false,
  }) {
    final effectiveConditions =
        conditions.isNotEmpty ? conditions : defaultConditions(type);
    return {
      'type': type,
      'title': title,
      if (coverImage != null && coverImage.isNotEmpty) 'coverImage': coverImage,
      'prizes': prizes.map((p) => p.toJson()).toList(),
      'startsAt': startsAt.toUtc().toIso8601String(),
      'endsAt': endsAt.toUtc().toIso8601String(),
      'winnerCount': winnerCount,
      'maxEntries': maxEntries,
      'audience': audience,
      'audienceCity': audienceCity,
      'conditions': effectiveConditions.map((c) => c.toJson()).toList(),
      'publish': publish,
      'allowPurchaseCondition': allowPurchaseCondition,
      if (purchaseMinAmount > 0) 'purchaseMinAmount': purchaseMinAmount,
      if (type == 'quiz') ...{
        'quizQuestion': quizQuestion ?? '',
        'quizAnswer': quizAnswer ?? '',
      },
      if (type == 'match_predict') ...{
        'matchTitle': matchTitle ?? title,
        if (matchStartsAt != null)
          'matchStartsAt': matchStartsAt.toUtc().toIso8601String(),
        'matchTeams': matchTeams ?? const ['Team A', 'Team B'],
        'matchCollectScore': matchCollectScore,
      },
      if (type == 'vote_poll') ...{
        'voteQuestion': voteQuestion ?? title,
        'voteOptions': voteOptions ?? defaultVoteOptions(),
        'voteIncludesInDraw': voteIncludesInDraw,
      },
      if (type == 'name_picker') ...{
        'namePickerSource': namePickerSource ?? '',
        'namePickerWinnerCount': namePickerWinnerCount,
        'namePickerDedupe': namePickerDedupe,
      },
    };
  }

  static List<DrawCondition> defaultConditions(String type) {
    switch (type) {
      case 'shop_visit':
        return const [
          DrawCondition(
            id: 'qr',
            kind: 'qr_scan',
            label: 'Scan QR at the shop',
            detail: 'Printed poster',
            required: true,
          ),
        ];
      case 'buyer_draw':
        return const [
          DrawCondition(
            id: 'order',
            kind: 'order_booking',
            label: 'Place an order',
            detail: 'Use your account order',
            required: true,
          ),
        ];
      case 'social_giveaway':
      default:
        return const [
          DrawCondition(
            id: 'follow',
            kind: 'follow_barqody',
            label: 'Follow on BarQody',
            required: true,
          ),
        ];
    }
  }

  static List<Map<String, dynamic>> defaultVoteOptions() => [
        {'id': 'opt_1', 'label': 'Option 1', 'votes': 0},
        {'id': 'opt_2', 'label': 'Option 2', 'votes': 0},
        {'id': 'opt_3', 'label': 'Option 3', 'votes': 0},
      ];

  static String typeLabel(String id) => drawTypeLabel(id);
}