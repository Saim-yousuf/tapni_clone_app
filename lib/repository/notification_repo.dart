import 'package:tapni_app/utils/api_endpoint.dart';
import 'package:tapni_app/utils/api_handler.dart';

class NotificationRepo {
  Future<ApiResponse> list({DateTime? before}) {
    return ApiHandler.request(
      api: Api.notifications.list,
      method: ApiMethod.get,
      authorization: true,
      queryParams: {
        if (before != null) 'before': before.toUtc().toIso8601String(),
      },
    );
  }

  Future<ApiResponse> markRead(String id) {
    return ApiHandler.request(
      api: Api.notifications.read(id),
      method: ApiMethod.post,
      authorization: true,
    );
  }

  Future<ApiResponse> markAllRead() {
    return ApiHandler.request(
      api: Api.notifications.readAll,
      method: ApiMethod.post,
      authorization: true,
    );
  }

  Future<ApiResponse> remove(String id) {
    return ApiHandler.request(
      api: Api.notifications.item(id),
      method: ApiMethod.delete,
      authorization: true,
    );
  }

  Future<ApiResponse> setDailyReminders(bool enabled) {
    return ApiHandler.request(
      api: Api.notifications.settings,
      method: ApiMethod.put,
      authorization: true,
      jsonBody: {'dailyReminders': enabled},
    );
  }
}
