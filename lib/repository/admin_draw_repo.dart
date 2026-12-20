import 'package:tapni_app/utils/api_endpoint.dart';
import 'package:tapni_app/utils/api_handler.dart';
import 'package:tapni_app/utils/admin_session.dart';

class AdminReportedDraw {
  const AdminReportedDraw({
    required this.id,
    required this.title,
    required this.status,
    required this.reportCount,
    required this.adminStopped,
    required this.businessName,
    this.endsAt,
  });

  final String id;
  final String title;
  final String status;
  final int reportCount;
  final bool adminStopped;
  final String businessName;
  final DateTime? endsAt;

  factory AdminReportedDraw.fromJson(Map<String, dynamic> json) =>
      AdminReportedDraw(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        reportCount: (json['reportCount'] as num?)?.toInt() ?? 0,
        adminStopped: json['adminStopped'] == true,
        businessName: json['businessName']?.toString() ?? '',
        endsAt: DateTime.tryParse(json['endsAt']?.toString() ?? ''),
      );
}

class AdminDrawRepo {
  Future<ApiResponse> login(String email, String password) {
    return ApiHandler.request(
      api: Api.admin.login,
      method: ApiMethod.post,
      jsonBody: {'email': email, 'password': password},
    );
  }

  Future<List<AdminReportedDraw>> fetchReported() async {
    final token = await AdminSession.token;
    if (token == null || token.isEmpty) return [];
    final res = await ApiHandler.request(
      api: Api.admin.reportedDraws,
      method: ApiMethod.get,
      authToken: token,
    );
    if (!res.success) return [];
    final raw = res.data is Map ? res.data['data'] : res.data;
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => AdminReportedDraw.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<ApiResponse> stopDraw(String id) async {
    final token = await AdminSession.token;
    return ApiHandler.request(
      api: Api.admin.stopDraw(id),
      method: ApiMethod.post,
      authToken: token,
    );
  }

  Future<ApiResponse> clearReports(String id) async {
    final token = await AdminSession.token;
    return ApiHandler.request(
      api: Api.admin.clearDrawReports(id),
      method: ApiMethod.post,
      authToken: token,
    );
  }
}