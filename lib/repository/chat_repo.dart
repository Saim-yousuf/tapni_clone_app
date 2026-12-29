import 'package:tapni_app/utils/api_endpoint.dart';
import 'package:tapni_app/utils/api_handler.dart';

class ChatRepo {
  Future<ApiResponse> listThreads() {
    return ApiHandler.request(
      api: Api.chat.threads,
      method: ApiMethod.get,
      authorization: true,
    );
  }

  Future<ApiResponse> openThread({required String recipientId}) {
    return ApiHandler.request(
      api: Api.chat.threads,
      method: ApiMethod.post,
      authorization: true,
      jsonBody: {'recipientId': recipientId},
    );
  }

  Future<ApiResponse> listMessages({
    required String threadId,
    String? before,
    String? after,
    int limit = 40,
  }) {
    return ApiHandler.request(
      api: Api.chat.messages(threadId),
      method: ApiMethod.get,
      authorization: true,
      queryParams: {
        if (before != null && before.isNotEmpty) 'before': before,
        if (after != null && after.isNotEmpty) 'after': after,
        'limit': '$limit',
      },
    );
  }

  Future<ApiResponse> sendMessage({
    required String threadId,
    required String type,
    String text = '',
    Map<String, dynamic>? card,
    Map<String, dynamic>? media,
    String? replyToId,
  }) {
    return ApiHandler.request(
      api: Api.chat.messages(threadId),
      method: ApiMethod.post,
      authorization: true,
      jsonBody: {
        'type': type,
        if (text.isNotEmpty) 'text': text,
        if (card != null) 'card': card,
        if (media != null) 'media': media,
        if (replyToId != null && replyToId.isNotEmpty) 'replyToId': replyToId,
      },
    );
  }

  Future<ApiResponse> react({
    required String threadId,
    required String messageId,
    required String emoji,
  }) {
    return ApiHandler.request(
      api: Api.chat.react(threadId, messageId),
      method: ApiMethod.post,
      authorization: true,
      jsonBody: {'emoji': emoji},
    );
  }

  Future<ApiResponse> markRead({required String threadId}) {
    return ApiHandler.request(
      api: Api.chat.read(threadId),
      method: ApiMethod.post,
      authorization: true,
    );
  }

  Future<ApiResponse> uploadMedia({
    required String dataUri,
    String fileName = '',
    String mimeType = '',
    void Function(double progress)? onProgress,
  }) {
    return ApiHandler.request(
      api: Api.chat.upload,
      onSendProgress: onProgress ?? (_) {},
      method: ApiMethod.post,
      authorization: true,
      jsonBody: {
        'dataUri': dataUri,
        if (fileName.isNotEmpty) 'fileName': fileName,
        if (mimeType.isNotEmpty) 'mimeType': mimeType,
      },
    );
  }

  Future<ApiResponse> getSettings() {
    return ApiHandler.request(
      api: Api.chat.settings,
      method: ApiMethod.get,
      authorization: true,
    );
  }

  Future<ApiResponse> updateSettings({required String messagePrivacy}) {
    return ApiHandler.request(
      api: Api.chat.settings,
      method: ApiMethod.put,
      authorization: true,
      jsonBody: {'messagePrivacy': messagePrivacy},
    );
  }

  Future<ApiResponse> blockUser(String userId) {
    return ApiHandler.request(
      api: Api.chat.block(userId),
      method: ApiMethod.post,
      authorization: true,
    );
  }

  Future<ApiResponse> unblockUser(String userId) {
    return ApiHandler.request(
      api: Api.chat.block(userId),
      method: ApiMethod.delete,
      authorization: true,
    );
  }
}