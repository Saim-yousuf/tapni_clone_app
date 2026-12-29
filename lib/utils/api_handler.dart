import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:tapni_app/helper/log_helper.dart';
import 'package:tapni_app/providers/connectivity_provider.dart';
import 'package:tapni_app/services/device_session_guard.dart';
import 'package:tapni_app/utils/api_error_messages.dart';
import 'package:tapni_app/utils/preference_helper.dart';

enum ApiMethod { get, post, put, delete, multipartPost, multipartPut }

class ApiHandler {
  static Future<ApiResponse> request({
    required ApiMethod method,
    required String api,
    Map<String, String>? body,
    Map<String, dynamic>? jsonBody,
    Map<String, String?>? queryParams,
    List<File>? multiFile,
    List<String>? multiField,
    dynamic file,
    String? field,
    bool authorization = false,
    bool multiFileAdd = false,
    String? tokenKey,
    String? authToken,
    Map<String, String>? headers,
    void Function(double progress)? onSendProgress,
  }) async {
    try {
      headers = {
        'Content-Type': 'application/json',
        if (authorization)
          'Authorization':
              "Bearer ${authToken ?? SharedPrefHelper.getString(tokenKey ?? SharedPrefHelper.utils.authorizedToken)}",
        ...?headers,
      };

      final uri = Uri.parse(api).replace(
        queryParameters: {...(Uri.parse(api).queryParameters), ...?queryParams},
      );

      PrintLog.logMessage("API: $uri");
      PrintLog.logMessage("Headers: $headers");
      if (jsonBody != null && onSendProgress == null) {
        PrintLog.logMessage("JSON Body: $jsonBody");
      }
      if (body != null) PrintLog.logMessage("Form Body: $body");

      http.Response response;

      String? encodedBody;
      final payload = jsonBody ?? body;
      if (payload != null) {
        encodedBody = jsonEncode(payload);
      }

      switch (method) {
        case ApiMethod.get:
          response = await http.get(uri, headers: headers);
          break;

        case ApiMethod.post:
          if (onSendProgress != null && encodedBody != null) {
            response = await _postWithProgress(
              uri,
              headers,
              utf8.encode(encodedBody),
              onSendProgress,
            );
            break;
          }
          response = await http.post(
            uri,
            headers: headers,
            body: encodedBody,
          );
          break;

        case ApiMethod.put:
          response = await http.put(
            uri,
            headers: headers,
            body: encodedBody,
          );
          break;

        case ApiMethod.delete:
          response = await http.delete(
            uri,
            headers: headers,
            body: encodedBody,
          );
          break;

        case ApiMethod.multipartPost:
        case ApiMethod.multipartPut:
          final request =
              http.MultipartRequest(
                  method == ApiMethod.multipartPost ? "POST" : "PUT",
                  uri,
                )
                ..headers.addAll(headers)
                ..fields.addAll(body ?? {});

          if (file != null) {
            request.files.add(
              file is File
                  ? await http.MultipartFile.fromPath(field!, file.path)
                  : http.MultipartFile.fromBytes(field!, file as List<int>),
            );
          }

          if (multiFile != null && multiField != null) {
            for (var i = 0; i < multiFile.length; i++) {
              final fileStream = http.ByteStream(multiFile[i].openRead());
              final fileLength = await multiFile[i].length();
              final fileName = multiFileAdd
                  ? '${multiField[i]}[]'
                  : multiField[i];
              request.files.add(
                http.MultipartFile(
                  fileName,
                  fileStream,
                  fileLength,
                  filename: multiFile[i].path.split('/').last,
                ),
              );
            }
          }

          final streamedResponse = await request.send();
          response = await http.Response.fromStream(streamedResponse);
          break;
      }

      PrintLog.logMessage("Response Code: ${response.statusCode}");
      PrintLog.logMessage("Response Body: ${response.body}");

      // Any HTTP response means we are reachable — clear false offline state.
      ConnectivityProvider.instance?.reportApiReachable();

      return _handleResponse(
        response,
        activeSession:
            authToken == null ||
            authToken ==
                SharedPrefHelper.getString(
                  SharedPrefHelper.utils.authorizedToken,
                ),
      );
    } catch (e) {
      PrintLog.logMessage("Request failed: $e");
      return ApiResponse<dynamic>(
        success: false,
        statusCode: 0,
        message: ApiErrorMessages.forException(e),
      );
    }
  }

  static Future<http.Response> _postWithProgress(
    Uri uri,
    Map<String, String> headers,
    List<int> bytes,
    void Function(double progress) onSendProgress,
  ) async {
    final client = http.Client();
    try {
      final request = _ProgressRequest(uri, bytes, onSendProgress)
        ..headers.addAll(headers);
      return await http.Response.fromStream(await client.send(request));
    } finally {
      client.close();
    }
  }

  static ApiResponse<dynamic> _handleResponse(
    http.Response response, {
    bool activeSession = true,
  }) {
    final statusCode = response.statusCode;
    dynamic decoded;

    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        return ApiResponse<dynamic>(
          success: false,
          statusCode: statusCode,
          message: statusCode >= 400
              ? 'Request failed ($statusCode)'
              : 'Invalid server response',
        );
      }
    }

    final apiResponse = ApiResponse.fromJson(statusCode, decoded);

    if (statusCode == 401 && activeSession) {
      final message = (apiResponse.message ?? '').toLowerCase();
      if (message.contains('device session') ||
          message.contains('logged out')) {
        Future.microtask(() {
          DeviceSessionGuard.instance.handleApiUnauthorized();
        });
      }
    }

    return apiResponse;
  }
}

class _ProgressRequest extends http.BaseRequest {
  _ProgressRequest(Uri url, this.bytes, this.onProgress) : super('POST', url) {
    contentLength = bytes.length;
  }

  final List<int> bytes;
  final void Function(double progress) onProgress;

  @override
  http.ByteStream finalize() {
    super.finalize();
    return http.ByteStream(_chunks());
  }

  Stream<List<int>> _chunks() async* {
    const size = 16 * 1024;
    for (var start = 0; start < bytes.length; start += size) {
      final end = start + size < bytes.length ? start + size : bytes.length;
      yield bytes.sublist(start, end);
      onProgress(end / bytes.length);
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => "ApiException($statusCode): $message";
}

class ApiResponse<T> {
  final bool success;
  final int statusCode;
  final String? message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.statusCode,
    this.message,
    this.data,
  });

  factory ApiResponse.fromJson(int statusCode, dynamic json) {
    final success = statusCode >= 200 && statusCode < 300;

    return ApiResponse<T>(
      success: success,
      statusCode: statusCode,
      message: json is Map && json['message'] != null
          ? json['message'].toString()
          : json is Map && json['error'] != null
          ? json['error'].toString()
          : (success ? null : "Unexpected error occurred"),
      data: json as T?,
    );
  }
}
