import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tapni_app/helper/image_helper.dart';
import 'package:tapni_app/repository/chat_repo.dart';
import 'package:tapni_app/utils/photos_helper.dart';

class ChatMediaUploadResult {
  final String url;
  final String fileName;
  final String mimeType;

  const ChatMediaUploadResult({
    required this.url,
    this.fileName = '',
    this.mimeType = '',
  });
}

class ChatPickedLocalMedia {
  final String path;
  final String fileName;
  final String mimeType;
  final int? durationSec;

  const ChatPickedLocalMedia({
    required this.path,
    this.fileName = '',
    this.mimeType = '',
    this.durationSec,
  });
}

class ChatMediaService {
  ChatMediaService._();

  static final _repo = ChatRepo();
  static final _picker = ImagePicker();
  static bool lastUploadRejected = false;

  static Future<ChatMediaUploadResult?> uploadDataUri(
    String dataUri, {
    String fileName = '',
    String mimeType = '',
    void Function(double progress)? onProgress,
  }) async {
    final res = await _repo.uploadMedia(
      onProgress: onProgress,
      dataUri: dataUri,
      fileName: fileName,
      mimeType: mimeType,
    );
    lastUploadRejected = !res.success && res.statusCode >= 400;
    if (!res.success || res.data is! Map) return null;
    final map = Map<String, dynamic>.from(res.data as Map);
    final url = map['url']?.toString() ?? '';
    if (url.isEmpty) return null;
    return ChatMediaUploadResult(
      url: url,
      fileName: map['fileName']?.toString() ?? fileName,
      mimeType: map['mimeType']?.toString() ?? mimeType,
    );
  }

  static Future<ChatPickedLocalMedia?> pickPhoto() async {
    if (kIsWeb) return null;
    if (!await PhotosHelper.ensurePickFromGallery()) return null;
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2048,
    );
    if (file == null) return null;
    return ChatPickedLocalMedia(
      path: file.path,
      fileName: file.name,
      mimeType: 'image/jpeg',
    );
  }

  static Future<ChatPickedLocalMedia?> takePhoto() async {
    if (kIsWeb) return null;
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 2048,
      );
      if (file == null) return null;
      return ChatPickedLocalMedia(
        path: file.path,
        fileName: file.name,
        mimeType: 'image/jpeg',
      );
    } catch (_) {
      return null;
    }
  }

  static Future<ChatPickedLocalMedia?> pickVideo() async {
    if (kIsWeb) return null;
    if (!await PhotosHelper.ensurePickFromGallery()) return null;
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) return null;
    return ChatPickedLocalMedia(
      path: file.path,
      fileName: file.name,
      mimeType: 'video/mp4',
    );
  }

  static Future<ChatPickedLocalMedia?> pickDocument() async {
    final picked = await pickDocumentFile();
    if (picked == null) return null;
    final name =
        picked.name ?? (picked.names.isNotEmpty ? picked.names.first : 'file');
    final path = picked.file?.path ?? '';
    if (path.isEmpty) return null;
    return ChatPickedLocalMedia(
      path: path,
      fileName: name,
      mimeType: picked.mimeType.isNotEmpty
          ? picked.mimeType
          : 'application/octet-stream',
    );
  }

  static Future<ChatPickedLocalMedia?> pickVoiceFile() async {
    final picked = await pickFile(
      allowedExtensions: const ['m4a', 'mp3', 'aac', 'wav', 'ogg'],
      anyFileType: true,
    );
    if (picked == null) return null;
    final path = picked.file?.path ?? '';
    if (path.isEmpty) return null;
    final name =
        picked.name ?? (picked.names.isNotEmpty ? picked.names.first : 'voice');
    return ChatPickedLocalMedia(
      path: path,
      fileName: name,
      mimeType: picked.mimeType.isNotEmpty ? picked.mimeType : 'audio/mpeg',
    );
  }

  static Future<ChatMediaUploadResult?> uploadFromPath({
    required String path,
    String fileName = '',
    String mimeType = '',
    bool compressAsImage = false,
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    final type = mimeType.isNotEmpty ? mimeType : 'application/octet-stream';
    final dataUri = compressAsImage || type.startsWith('image/')
        ? await fileToCompressedDataUri(file)
        : bytesToDataUri(await file.readAsBytes(), mimeType: type);
    return uploadDataUri(
      dataUri,
      onProgress: onProgress,
      fileName: fileName,
      mimeType: compressAsImage || type.startsWith('image/')
          ? 'image/jpeg'
          : type,
    );
  }

  static Future<ChatMediaUploadResult?> pickAndUploadPhoto() async {
    if (kIsWeb) return null;
    if (!await PhotosHelper.ensurePickFromGallery()) return null;
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2048,
    );
    if (file == null) return null;
    final dataUri = await fileToCompressedDataUri(File(file.path));
    return uploadDataUri(dataUri, fileName: file.name, mimeType: 'image/jpeg');
  }

  static Future<ChatMediaUploadResult?> pickAndUploadVideo() async {
    if (kIsWeb) return null;
    if (!await PhotosHelper.ensurePickFromGallery()) return null;
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) return null;
    final bytes = await File(file.path).readAsBytes();
    final dataUri = bytesToDataUri(bytes, mimeType: 'video/mp4');
    return uploadDataUri(dataUri, fileName: file.name, mimeType: 'video/mp4');
  }

  static Future<ChatMediaUploadResult?> pickAndUploadFile() async {
    final picked = await pickDocumentFile();
    if (picked == null) return null;
    final dataUri = await pickedToDataUri(picked);
    final name =
        picked.name ?? (picked.names.isNotEmpty ? picked.names.first : 'file');
    return uploadDataUri(dataUri, fileName: name, mimeType: picked.mimeType);
  }

  static Future<ChatMediaUploadResult?> pickAndUploadVoice() async {
    final picked = await pickFile(
      allowedExtensions: const ['m4a', 'mp3', 'aac', 'wav', 'ogg'],
      anyFileType: true,
    );
    if (picked == null) return null;
    final dataUri = await pickedToDataUri(picked);
    final name =
        picked.name ?? (picked.names.isNotEmpty ? picked.names.first : 'voice');
    return uploadDataUri(
      dataUri,
      fileName: name,
      mimeType: picked.mimeType.isNotEmpty ? picked.mimeType : 'audio/mpeg',
    );
  }
}
