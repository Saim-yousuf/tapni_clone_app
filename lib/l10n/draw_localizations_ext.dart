import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/models/draw_models.dart';

extension DrawCatalogL10n on AppLocalizations {
  String drawTypeTitle(String id) {
    switch (id) {
      case 'social_giveaway':
        return drawsTypeSocialGiveaway;
      case 'shop_visit':
        return drawsTypeShopVisit;
      case 'buyer_draw':
        return drawsTypeBuyerDraw;
      case 'match_predict':
        return drawsTypeMatchPredict;
      case 'quiz':
        return drawsTypeQuiz;
      case 'vote_poll':
        return drawsTypeVotePoll;
      case 'photo_contest':
        return drawsTypePhotoContest;
      case 'name_picker':
        return drawsTypeNamePicker;
      default:
        return drawsTypeFallback;
    }
  }

  String drawTypeSubtitle(String id) {
    switch (id) {
      case 'social_giveaway':
        return drawsTypeSocialGiveawaySub;
      case 'shop_visit':
        return drawsTypeShopVisitSub;
      case 'buyer_draw':
        return drawsTypeBuyerDrawSub;
      case 'match_predict':
        return drawsTypeMatchPredictSub;
      case 'quiz':
        return drawsTypeQuizSub;
      case 'vote_poll':
        return drawsTypeVotePollSub;
      case 'photo_contest':
        return drawsTypePhotoContestSub;
      case 'name_picker':
        return drawsTypeNamePickerSub;
      default:
        return '';
    }
  }

  String prizeLabel(int rank) {
    if (rank == 1) return drawsPrizeFirst;
    return drawsPrizeNth(_ordinal(rank));
  }

  String drawsCreatePreviewWinnersLine(int count, {String? drawType}) {
    final n = count == 1 ? '1 winner' : '$count winners';
    switch (drawType) {
      case 'quiz':
        return '$n · correct quiz answers enter the draw';
      case 'vote_poll':
        return '$n · voters can enter (or poll decides)';
      case 'match_predict':
        return '$n · correct match picks enter the draw';
      case 'photo_contest':
        return '$n · chosen from photo entries';
      case 'name_picker':
        return '$n · picked from your name list';
      default:
        return '$n · picked fairly at random';
    }
  }

  String drawsCardSubtitleJoined(String business, int joined, String free) {
    final j = joined == 1 ? '1 joined' : '$joined joined';
    return '$business · $j · $free';
  }

  String get drawsBonusChances => 'Bonus chances';

  String get drawsEndEarlyConfirm =>
      'End this draw now? No new entries will be accepted.';

  String get drawsDoneLabel => 'Done';

  String get drawsScanToJoin => 'Scan to join';

  String get drawsCopyLink => 'Copy link';

  String get drawsInviteFriendsChances => 'Invite friends for more chances';

  String get drawsInviteFriends => 'Invite friends';

  String get drawsChecklistTitle => 'To join';

  String drawsProgressLabel(int done, int total) {
    if (total <= 0) return 'Ready to join';
    return '$done of $total done';
  }

  String drawsJoinButtonLabel({required bool canJoin, required int stepsLeft}) {
    if (canJoin) return drawsJoinDraw;
    if (stepsLeft <= 0) return drawsJoinDraw;
    return stepsLeft == 1
        ? 'Complete 1 more step'
        : 'Complete $stepsLeft more steps';
  }

  String get drawsHubNoEndDate => 'No end date';

  String get drawsCreatePreviewIntro =>
      'This is what customers see on Explore and your share link.';

  String get drawsCreateBasicsSection => 'Basics';

  String get drawsCreateBasicsSubtitle =>
      'Title, prizes, schedule and limits.';

  String drawsHubEntriesLine(int entries, String time) {
    final e = entries == 1 ? '1 entry' : '$entries entries';
    return '$e · $time';
  }

  String get drawsMatchPredictClosesNote =>
      'Answers close when the match starts. Correct answers enter the draw.';

  String get drawsSubmitMyPick => 'Submit my pick';

  String get drawsScoreOptional => 'Score (optional)';

  String get drawsVoteEveryoneNote =>
      'Everyone who voted is in the draw.';

  String get drawsQuizPickOne => 'Choose one answer';

  String get drawsPredictionsClosed => 'Predictions are closed';

  String get drawsTypeEntryMatch => 'Submit your match pick';

  String get drawsTypeEntryQuiz => 'Answer the quiz';

  String get drawsTypeEntryVote => 'Cast your vote';

  String get drawsVoted => 'Voted';

  String drawsYourPickMyDraws(String teamShort, int entry) =>
      'Your pick: $teamShort · #${entry.toString().padLeft(4, '0')}';

  String drawsYouVotedMyDraws(int entry) =>
      'You voted · #${entry.toString().padLeft(4, '0')}';

  String drawsYouAnsweredQuiz(int entry) =>
      'Quiz answered · #${entry.toString().padLeft(4, '0')}';

  String get drawsYourEntryNumberLabel => 'Your entry number';

  String drawsEntriesResultOn(int entries, String date) =>
      '$entries ${entries == 1 ? 'entry' : 'entries'} · result on $date';

  String get drawsExploreEmpty => 'No draws near you right now';

  String get drawsNoActiveDraws => 'No active draws';

  String get drawsResultScreenTitle => 'Result';

  String get drawsWinnersPickedRandom =>
      'Winners were picked at random by BarQody';

  String get drawsPrizePassedToBackup =>
      'This prize was not claimed in time and went to a backup winner.';

  String get drawsPrizeClaimedSuccess => 'Prize claimed';

  String get drawsThankYouReport => 'Thanks — we received your report';

  String get drawsReportSpam => 'Spam';

  String get drawsReportMisleading => 'Misleading';

  String get drawsReportInappropriate => 'Inappropriate';

  String get drawsReportOther => 'Other';

  String get drawsReportTitle => 'Report this draw';

  String get drawsRulesLockedNotice =>
      'After the first entry, prizes and conditions cannot be changed.';

  String get drawsMaxEntriesNoLimit => 'No limit';

  String get drawsClaimPrize => 'Claim prize';

  String get drawsWinNotificationTitle => 'You won the draw!';

  String drawsWinnersPickedTitle(int count) =>
      '$count ${count == 1 ? 'winner' : 'winners'} picked';

  String drawsWinnersPickedSubtitle(int entries) =>
      'From $entries ${entries == 1 ? 'entry' : 'entries'}, chosen by BarQody';

  String _ordinal(int n) {
    if (n == 1) return '1st';
    if (n == 2) return '2nd';
    if (n == 3) return '3rd';
    return '${n}th';
  }
}

extension MyDrawRowL10n on MyDrawRow {
  String listSubtitle(AppLocalizations l10n) {
    if (won && claimCode != null && claimCode!.isNotEmpty) {
      return l10n.drawsListWonClaim(claimCode!);
    }
    final ends = endsAt;
    if (ends != null) {
      final diff = ends.difference(DateTime.now());
      if (diff.isNegative) return l10n.drawsListEnded(entryNumber);
      if (diff.inDays >= 1) {
        return l10n.drawsListDaysLeft(diff.inDays, entryNumber);
      }
      return l10n.drawsListEndsInHours(diff.inHours, entryNumber);
    }
    if (type == 'quiz' && progress?['quizAnswered'] == true) {
      return l10n.drawsYouAnsweredQuiz(entryNumber);
    }
    if (type == 'vote_poll' && progress?['voteOptionId'] != null) {
      return l10n.drawsYouVotedMyDraws(entryNumber);
    }
    if (type == 'match_predict' && progress?['team'] != null) {
      final raw = progress!['team'].toString().trim();
      final short = raw.length <= 4
          ? raw.toUpperCase()
          : raw
              .split(RegExp(r'\s+'))
              .where((w) => w.isNotEmpty)
              .map((w) => w[0])
              .join()
              .toUpperCase();
      return l10n.drawsYourPickMyDraws(short, entryNumber);
    }
    return l10n.drawsListDefault(
      businessName,
      entryNumber.toString().padLeft(4, '0'),
    );
  }
}