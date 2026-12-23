class DrawPrize {
  final int rank;
  final String label;

  const DrawPrize({required this.rank, required this.label});

  factory DrawPrize.fromJson(Map<String, dynamic> json) => DrawPrize(
        rank: (json['rank'] as num?)?.toInt() ?? 1,
        label: json['label']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {'rank': rank, 'label': label};
}

class DrawCondition {
  final String id;
  final String kind;
  final String label;
  final String detail;
  final bool required;
  final int bonusEntries;
  final int maxBonus;
  final Map<String, dynamic>? meta;

  const DrawCondition({
    required this.id,
    required this.kind,
    this.label = '',
    this.detail = '',
    this.required = true,
    this.bonusEntries = 0,
    this.maxBonus = 0,
    this.meta,
  });

  factory DrawCondition.fromJson(Map<String, dynamic> json) => DrawCondition(
        id: json['id']?.toString() ?? '',
        kind: json['kind']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        detail: json['detail']?.toString() ?? '',
        required: json['required'] != false,
        bonusEntries: (json['bonusEntries'] as num?)?.toInt() ?? 0,
        maxBonus: (json['maxBonus'] as num?)?.toInt() ?? 0,
        meta: json['meta'] is Map
            ? Map<String, dynamic>.from(json['meta'] as Map)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'label': label,
        'detail': detail,
        'required': required,
        'bonusEntries': bonusEntries,
        'maxBonus': maxBonus,
        if (meta != null) 'meta': meta,
      };
}

class DrawWinner {
  final int rank;
  final int entryNumber;
  final String claimCode;
  final String claimStatus;
  final DateTime? claimDeadline;
  final String? userId;
  final String? userName;
  final String? userPhone;
  final String? userPhoto;

  const DrawWinner({
    required this.rank,
    required this.entryNumber,
    this.claimCode = '',
    this.claimStatus = 'waiting',
    this.claimDeadline,
    this.userId,
    this.userName,
    this.userPhone,
    this.userPhoto,
  });

  factory DrawWinner.fromJson(Map<String, dynamic> json) => DrawWinner(
        rank: (json['rank'] as num?)?.toInt() ?? 1,
        entryNumber: (json['entryNumber'] as num?)?.toInt() ?? 0,
        claimCode: json['claimCode']?.toString() ?? '',
        claimStatus: json['claimStatus']?.toString() ?? 'waiting',
        claimDeadline: DateTime.tryParse(json['claimDeadline']?.toString() ?? ''),
        userId: json['userId']?.toString() ??
            json['user']?.toString() ??
            (json['user'] is Map ? json['user']['id']?.toString() : null),
        userName: json['user'] is Map
            ? (json['user']['name']?.toString().trim().isNotEmpty == true
                ? json['user']['name']?.toString()
                : json['user']['username']?.toString())
            : null,
        userPhone: json['user'] is Map ? json['user']['phone']?.toString() : null,
        userPhoto: json['user'] is Map
            ? json['user']['profilePhoto']?.toString()
            : null,
      );
}

class BusinessDraw {
  final String id;
  final String type;
  final String status;
  final String title;
  final String? coverImage;
  final String description;
  final List<DrawPrize> prizes;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int winnerCount;
  final int maxEntries;
  final String audience;
  final String audienceCity;
  final List<DrawCondition> conditions;
  final bool rulesLocked;
  final String winnerMode;
  final String qrPayload;
  final int joinedCount;
  final int totalEntries;
  final int newFollowers;
  final int shopVisits;
  final List<DrawWinner> winners;
  final String? businessId;
  final String? businessName;
  final String? businessUsername;
  final String? businessPhoto;
  final String? businessCover;
  final String? voteQuestion;
  final List<Map<String, dynamic>> voteOptions;
  final String? quizQuestion;
  final String? quizAnswer;
  final List<DrawQuizOption> quizOptions;
  final String? matchTitle;
  final DateTime? matchStartsAt;
  final List<String> matchTeams;
  final bool matchCollectScore;

  const BusinessDraw({
    required this.id,
    required this.type,
    required this.status,
    required this.title,
    this.coverImage,
    this.description = '',
    this.prizes = const [],
    this.startsAt,
    this.endsAt,
    this.winnerCount = 1,
    this.maxEntries = 0,
    this.audience = 'everyone',
    this.audienceCity = '',
    this.conditions = const [],
    this.rulesLocked = false,
    this.winnerMode = 'random',
    this.qrPayload = '',
    this.joinedCount = 0,
    this.totalEntries = 0,
    this.newFollowers = 0,
    this.shopVisits = 0,
    this.winners = const [],
    this.businessId,
    this.businessName,
    this.businessUsername,
    this.businessPhoto,
    this.businessCover,
    this.voteQuestion,
    this.voteOptions = const [],
    this.quizQuestion,
    this.quizAnswer,
    this.quizOptions = const [],
    this.matchTitle,
    this.matchStartsAt,
    this.matchTeams = const [],
    this.matchCollectScore = false,
  });

  factory BusinessDraw.fromJson(Map<String, dynamic> json) {
    DateTime? dt(dynamic v) => DateTime.tryParse(v?.toString() ?? '');

    final business = json['business'];
    final stats = json['stats'] is Map ? json['stats'] as Map : const {};

    return BusinessDraw(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      status: json['status']?.toString() ?? 'draft',
      title: json['title']?.toString() ?? '',
      coverImage: json['coverImage']?.toString(),
      description: json['description']?.toString() ?? '',
      prizes: (json['prizes'] as List? ?? [])
          .whereType<Map>()
          .map((e) => DrawPrize.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      startsAt: dt(json['startsAt']),
      endsAt: dt(json['endsAt']),
      winnerCount: (json['winnerCount'] as num?)?.toInt() ?? 1,
      maxEntries: (json['maxEntries'] as num?)?.toInt() ?? 0,
      audience: json['audience']?.toString() ?? 'everyone',
      audienceCity: json['audienceCity']?.toString() ?? '',
      conditions: (json['conditions'] as List? ?? [])
          .whereType<Map>()
          .map((e) => DrawCondition.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      rulesLocked: json['rulesLocked'] == true || json['rulesLockedAt'] != null,
      winnerMode: json['winnerMode']?.toString() ?? 'random',
      qrPayload: json['qrPayload']?.toString() ?? '',
      joinedCount: (stats['joinedCount'] as num?)?.toInt() ??
          (json['joinedCount'] as num?)?.toInt() ??
          0,
      totalEntries: (stats['totalEntries'] as num?)?.toInt() ??
          (json['totalEntries'] as num?)?.toInt() ??
          0,
      newFollowers: (stats['newFollowers'] as num?)?.toInt() ?? 0,
      shopVisits: (stats['shopVisits'] as num?)?.toInt() ?? 0,
      winners: (json['winners'] as List? ?? [])
          .whereType<Map>()
          .map((e) => DrawWinner.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      businessId: business is Map
          ? business['id']?.toString()
          : json['businessId']?.toString(),
      businessName: business is Map
          ? business['businessName']?.toString() ?? business['name']?.toString()
          : json['businessName']?.toString(),
      businessUsername:
          business is Map ? business['username']?.toString() : null,
      businessPhoto:
          business is Map ? business['profilePhoto']?.toString() : null,
      businessCover:
          business is Map ? business['coverPhoto']?.toString() : null,
      voteQuestion: json['voteQuestion']?.toString(),
      voteOptions: (json['voteOptions'] as List? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
      quizQuestion: json['quizQuestion']?.toString(),
      quizAnswer: json['quizAnswer']?.toString(),
      quizOptions: (json['quizOptions'] as List? ?? [])
          .whereType<Map>()
          .map((e) => DrawQuizOption.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      matchTitle: json['matchTitle']?.toString(),
      matchStartsAt: dt(json['matchStartsAt']),
      matchTeams: (json['matchTeams'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      matchCollectScore: json['matchCollectScore'] == true,
    );
  }

  bool get isActive => status == 'active';
  bool get isEnded => status == 'ended' || winners.isNotEmpty;
}

class ExploreDrawCard {
  final String id;
  final String title;
  final String businessId;
  final String businessName;
  final String businessUsername;
  final String? businessPhoto;
  final String? businessCover;
  final int joinedCount;
  final DateTime? endsAt;
  final String? coverImage;
  final double? distanceKm;

  const ExploreDrawCard({
    required this.id,
    required this.title,
    this.businessId = '',
    this.businessName = '',
    this.businessUsername = '',
    this.businessPhoto,
    this.businessCover,
    this.joinedCount = 0,
    this.endsAt,
    this.coverImage,
    this.distanceKm,
  });

  factory ExploreDrawCard.fromJson(Map<String, dynamic> json) {
    DateTime? ends;
    final rawEnds = json['endsAt'];
    if (rawEnds != null) {
      ends = DateTime.tryParse('$rawEnds')?.toLocal();
    }
    return ExploreDrawCard(
      id: json['id']?.toString() ?? '',
      title: '${json['title'] ?? ''}'.trim(),
      businessId: json['businessId']?.toString() ?? '',
      businessName: '${json['businessName'] ?? ''}'.trim(),
      businessUsername: '${json['businessUsername'] ?? ''}'.trim(),
      businessPhoto: json['businessPhoto']?.toString(),
      businessCover: json['businessCover']?.toString(),
      joinedCount: (json['joinedCount'] as num?)?.toInt() ??
          (json['stats'] is Map
              ? ((json['stats'] as Map)['joinedCount'] as num?)?.toInt() ?? 0
              : 0),
      endsAt: ends,
      coverImage: json['coverImage']?.toString(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }
}

class DrawParticipation {
  final int entryNumber;
  final int ticketCount;
  final List<String> completedConditions;
  final Map<String, dynamic>? progress;
  final bool? canJoin;
  final bool viewerIsCreator;
  final String? joinBlockedReason;

  const DrawParticipation({
    required this.entryNumber,
    required this.ticketCount,
    this.completedConditions = const [],
    this.progress,
    this.canJoin,
    this.viewerIsCreator = false,
    this.joinBlockedReason,
  });

  factory DrawParticipation.fromJson(Map<String, dynamic> json) =>
      DrawParticipation(
        entryNumber: (json['entryNumber'] as num?)?.toInt() ?? 0,
        ticketCount: (json['ticketCount'] as num?)?.toInt() ?? 0,
        completedConditions: (json['completedConditions'] as List? ?? [])
            .map((e) => e.toString())
            .toList(),
        progress: json['progress'] is Map
            ? Map<String, dynamic>.from(json['progress'] as Map)
            : null,
        canJoin: json['canJoin'] == null ? null : json['canJoin'] == true,
        viewerIsCreator: json['viewerIsCreator'] == true,
        joinBlockedReason: json['joinBlockedReason']?.toString(),
      );

  bool get hasJoined => entryNumber > 0;
}

class DrawRecentEntry {
  final int entryNumber;
  final int ticketCount;
  final DateTime? joinedAt;
  final String userName;
  final String? userPhoto;

  const DrawRecentEntry({
    required this.entryNumber,
    required this.ticketCount,
    this.joinedAt,
    this.userName = '',
    this.userPhoto,
  });

  factory DrawRecentEntry.fromJson(Map<String, dynamic> json) => DrawRecentEntry(
        entryNumber: (json['entryNumber'] as num?)?.toInt() ?? 0,
        ticketCount: (json['ticketCount'] as num?)?.toInt() ?? 1,
        joinedAt: DateTime.tryParse(json['joinedAt']?.toString() ?? ''),
        userName: json['user'] is Map
            ? (json['user']['name']?.toString() ?? '')
            : '',
        userPhoto: json['user'] is Map
            ? json['user']['profilePhoto']?.toString()
            : null,
      );
}

class DrawQuizOption {
  final String id;
  final String label;

  const DrawQuizOption({required this.id, required this.label});

  factory DrawQuizOption.fromJson(Map<String, dynamic> json) => DrawQuizOption(
        id: json['id']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
      );
}

class DrawPhotoEntry {
  final String id;
  final String photoUrl;
  final int votes;
  final String userName;
  final String userId;
  final int entryNumber;

  const DrawPhotoEntry({
    required this.id,
    required this.photoUrl,
    this.votes = 0,
    this.userName = '',
    this.userId = '',
    this.entryNumber = 0,
  });

  factory DrawPhotoEntry.fromJson(Map<String, dynamic> json) => DrawPhotoEntry(
        id: json['id']?.toString() ?? '',
        photoUrl: json['photoUrl']?.toString() ?? '',
        votes: (json['votes'] as num?)?.toInt() ?? 0,
        userName: json['user'] is Map
            ? (json['user']['name']?.toString() ?? '')
            : '',
        userId: json['user'] is Map
            ? (json['user']['id']?.toString() ?? '')
            : '',
        entryNumber: (json['entryNumber'] as num?)?.toInt() ?? 0,
      );
}

class MyDrawRow {
  final String drawId;
  final String title;
  final String businessName;
  final String? coverImage;
  final int entryNumber;
  final int ticketCount;
  final DateTime? endsAt;
  final String status;
  final String type;
  final bool won;
  final int? winRank;
  final String? claimCode;
  final String? claimStatus;
  final Map<String, dynamic>? progress;

  const MyDrawRow({
    required this.drawId,
    required this.title,
    required this.businessName,
    this.coverImage,
    required this.entryNumber,
    required this.ticketCount,
    this.endsAt,
    this.status = '',
    this.type = '',
    this.won = false,
    this.winRank,
    this.claimCode,
    this.claimStatus,
    this.progress,
  });

  factory MyDrawRow.fromJson(Map<String, dynamic> json) => MyDrawRow(
        drawId: json['drawId']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        businessName: json['businessName']?.toString() ?? '',
        coverImage: json['coverImage']?.toString(),
        entryNumber: (json['entryNumber'] as num?)?.toInt() ?? 0,
        ticketCount: (json['ticketCount'] as num?)?.toInt() ?? 0,
        endsAt: DateTime.tryParse(json['endsAt']?.toString() ?? ''),
        status: json['status']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        won: json['won'] == true,
        winRank: (json['winRank'] as num?)?.toInt(),
        claimCode: json['claimCode']?.toString(),
        claimStatus: json['claimStatus']?.toString(),
        progress: json['progress'] is Map
            ? Map<String, dynamic>.from(json['progress'] as Map)
            : null,
      );
}