import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/utils/api_endpoint.dart';
import 'package:tapni_app/utils/api_handler.dart';

class DrawRepo {
  List<T> _parseList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = data is Map ? (data['data'] ?? data) : data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    if (raw is Map) {
      final draws = raw['draws'];
      if (draws is List) {
        return draws
            .whereType<Map>()
            .map((e) => fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  Future<List<BusinessDraw>> fetchBusinessDraws({String? status}) async {
    final res = await ApiHandler.request(
      api: Api.draws.business,
      method: ApiMethod.get,
      authorization: true,
      queryParams: status != null ? {'status': status} : null,
    );
    if (!res.success) return [];
    return _parseList(res.data, BusinessDraw.fromJson);
  }

  Future<({
    BusinessDraw? draw,
    List<DrawRecentEntry> recentEntries,
  })> fetchBusinessDrawDetail(String id) async {
    final res = await ApiHandler.request(
      api: Api.draws.businessDraw(id),
      method: ApiMethod.get,
      authorization: true,
    );
    if (!res.success) {
      return (draw: null, recentEntries: const <DrawRecentEntry>[]);
    }
    final root = res.data is Map ? res.data as Map : <String, dynamic>{};
    final payload = root['data'] is Map ? root['data'] as Map : root;
    final drawJson = payload['draw'] is Map ? payload['draw'] : payload;
    if (drawJson is! Map) {
      return (draw: null, recentEntries: const <DrawRecentEntry>[]);
    }
    final recent = (payload['recentEntries'] as List? ?? [])
        .whereType<Map>()
        .map((e) => DrawRecentEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return (
      draw: BusinessDraw.fromJson(Map<String, dynamic>.from(drawJson)),
      recentEntries: recent,
    );
  }

  Future<BusinessDraw?> fetchBusinessDraw(String id) async {
    final detail = await fetchBusinessDrawDetail(id);
    return detail.draw;
  }

  Future<ApiResponse> createDraw(Map<String, dynamic> body) {
    return ApiHandler.request(
      api: Api.draws.business,
      method: ApiMethod.post,
      authorization: true,
      jsonBody: body,
    );
  }

  Future<ApiResponse> updateDraw(String id, Map<String, dynamic> body) {
    return ApiHandler.request(
      api: Api.draws.businessDraw(id),
      method: ApiMethod.put,
      authorization: true,
      jsonBody: body,
    );
  }

  Future<ApiResponse> publishDraw(String id) {
    return ApiHandler.request(
      api: Api.draws.publishDraw(id),
      method: ApiMethod.post,
      authorization: true,
    );
  }

  /// Regenerates signed QR for legacy active draws (server-side).
  Future<BusinessDraw?> refreshDrawQr(String id) async {
    final res = await ApiHandler.request(
      api: Api.draws.refreshDrawQr(id),
      method: ApiMethod.post,
      authorization: true,
    );
    if (!res.success) return null;
    if (res.data is! Map) return null;
    final root = Map<String, dynamic>.from(res.data as Map);
    final raw = root['data'];
  final payload = raw is Map ? Map<String, dynamic>.from(raw) : root;
    return BusinessDraw.fromJson(payload);
  }

  Future<ApiResponse> deleteDraw(String id) {
    return ApiHandler.request(
      api: Api.draws.deleteDraw(id),
      method: ApiMethod.delete,
      authorization: true,
    );
  }

  Future<ApiResponse> endDraw(String id) {
    return ApiHandler.request(
      api: Api.draws.endDraw(id),
      method: ApiMethod.post,
      authorization: true,
    );
  }

  Future<ApiResponse> pickWinners(
    String id, {
    String? matchWinner,
    int? matchScoreHome,
    int? matchScoreAway,
    List<String>? photoPickUserIds,
  }) {
    return ApiHandler.request(
      api: Api.draws.pickWinners(id),
      method: ApiMethod.post,
      authorization: true,
      jsonBody: {
        if (matchWinner != null) 'matchWinner': matchWinner,
        if (matchScoreHome != null) 'matchScoreHome': matchScoreHome,
        if (matchScoreAway != null) 'matchScoreAway': matchScoreAway,
        if (photoPickUserIds != null) 'photoPickUserIds': photoPickUserIds,
      },
    );
  }

  Future<ApiResponse> pickBackupWinner(String drawId, int rank) {
    return ApiHandler.request(
      api: Api.draws.backupWinner(drawId, rank),
      method: ApiMethod.post,
      authorization: true,
    );
  }

  Future<ApiResponse> reportDraw(String id, {String? reason}) {
    return ApiHandler.request(
      api: Api.draws.report(id),
      method: ApiMethod.post,
      authorization: true,
      jsonBody: reason != null && reason.isNotEmpty ? {'reason': reason} : null,
    );
  }

  Future<bool> fetchPurchaseAllowedForCountry(String countryKey) async {
    final res = await ApiHandler.request(
      api: Api.draws.countryConfig(countryKey),
      method: ApiMethod.get,
      authorization: false,
    );
    if (!res.success || res.data is! Map) return true;
    final root = res.data as Map;
    final data = root['data'] is Map ? root['data'] as Map : root;
    if (data['purchaseConditionAllowed'] == false) return false;
    return true;
  }

  Future<Map<String, dynamic>?> fetchDrawRules(String id) async {
    final res = await ApiHandler.request(
      api: Api.draws.drawRules(id),
      method: ApiMethod.get,
      authorization: true,
    );
    if (!res.success) return null;
    final root = res.data is Map ? res.data as Map : <String, dynamic>{};
    final data = root['data'];
    return data is Map ? Map<String, dynamic>.from(data) : null;
  }

  Future<List<DrawPhotoEntry>> fetchPhotoEntries(String drawId) async {
    final res = await ApiHandler.request(
      api: Api.draws.drawPhotos(drawId),
      method: ApiMethod.get,
      authorization: true,
    );
    if (!res.success) return [];
    return _parseList(res.data, DrawPhotoEntry.fromJson);
  }

  Future<ApiResponse> votePhoto(String entryId) {
    return ApiHandler.request(
      api: Api.draws.votePhotoEntry(entryId),
      method: ApiMethod.post,
      authorization: true,
    );
  }

  Future<ApiResponse> markWinnerClaimed(
    String drawId,
    int rank, {
    required String claimCode,
  }) {
    return ApiHandler.request(
      api: Api.draws.markWinnerClaimed(drawId, rank),
      method: ApiMethod.post,
      authorization: true,
      jsonBody: {'claimCode': claimCode.trim()},
    );
  }

  Future<ApiResponse> namePickerPick(String id, {String? names}) {
    return ApiHandler.request(
      api: Api.draws.namePickerPick(id),
      method: ApiMethod.post,
      authorization: true,
      jsonBody: names != null ? {'names': names} : null,
    );
  }

  Future<({List<ExploreDrawCard> draws, String? error})> fetchNearbyDraws({
    double? lat,
    double? lng,
    double radiusKm = 25,
  }) async {
    final res = await ApiHandler.request(
      api: Api.draws.nearby,
      method: ApiMethod.get,
      authorization: true,
      queryParams: {
        if (lat != null) 'lat': lat.toString(),
        if (lng != null) 'lng': lng.toString(),
        'radiusKm': radiusKm.toString(),
      },
    );
    if (!res.success) {
      return (
        draws: <ExploreDrawCard>[],
        error: res.message ?? 'Draws unavailable',
      );
    }
    return (
      draws: _parseList(res.data, ExploreDrawCard.fromJson),
      error: null,
    );
  }

  Future<({
    BusinessDraw? draw,
    DrawParticipation? participation,
    DrawWinner? myWin,
  })> fetchPublicDraw(String id) async {
    final res = await ApiHandler.request(
      api: Api.draws.publicDraw(id),
      method: ApiMethod.get,
      authorization: true,
    );
    if (!res.success) return (draw: null, participation: null, myWin: null);
    final root = res.data is Map ? res.data as Map : <String, dynamic>{};
    final payload = root['data'] is Map ? root['data'] as Map : root;
    final drawJson = payload['draw'];
    final partJson = payload['participation'];
    final winJson = payload['myWin'];
    return (
      draw: drawJson is Map
          ? BusinessDraw.fromJson(Map<String, dynamic>.from(drawJson))
          : null,
      participation: partJson is Map
          ? DrawParticipation.fromJson(Map<String, dynamic>.from(partJson))
          : null,
      myWin: winJson is Map
          ? DrawWinner.fromJson(Map<String, dynamic>.from(winJson))
          : null,
    );
  }

  Future<ApiResponse> completeCondition(
    String drawId, {
    required String conditionId,
    Map<String, dynamic>? payload,
  }) {
    return ApiHandler.request(
      api: Api.draws.completeCondition(drawId),
      method: ApiMethod.post,
      authorization: true,
      jsonBody: {
        'conditionId': conditionId,
        if (payload != null) 'payload': payload,
      },
    );
  }

  Future<({
    bool success,
    String? message,
    int? entryNumber,
    int? ticketCount,
    DateTime? endsAt,
  })> joinDraw(String drawId) async {
    final res = await ApiHandler.request(
      api: Api.draws.join(drawId),
      method: ApiMethod.post,
      authorization: true,
    );
    if (!res.success) {
      return (success: false, message: res.message, entryNumber: null, ticketCount: null, endsAt: null);
    }
    final root = res.data is Map ? res.data as Map : <String, dynamic>{};
    final data = root['data'] is Map
        ? Map<String, dynamic>.from(root['data'] as Map)
        : Map<String, dynamic>.from(root);
    final entryNumber = (data['entryNumber'] as num?)?.toInt();
    final ticketCount = (data['ticketCount'] as num?)?.toInt();
    final endsAt = DateTime.tryParse(data['endsAt']?.toString() ?? '');
    return (
      success: true,
      message: null,
      entryNumber: entryNumber,
      ticketCount: ticketCount,
      endsAt: endsAt,
    );
  }

  Future<List<MyDrawRow>> fetchMyDraws() async {
    final res = await ApiHandler.request(
      api: Api.draws.myDraws,
      method: ApiMethod.get,
      authorization: true,
    );
    if (!res.success) return [];
    return _parseList(res.data, MyDrawRow.fromJson);
  }

  Future<List<BusinessDraw>> fetchBusinessPublicDraws(String businessId) async {
    final res = await ApiHandler.request(
      api: Api.draws.businessPublic(businessId),
      method: ApiMethod.get,
      authorization: true,
    );
    if (!res.success) return [];
    return _parseList(res.data, BusinessDraw.fromJson);
  }
}