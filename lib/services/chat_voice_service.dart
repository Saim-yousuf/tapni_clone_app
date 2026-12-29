import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:tapni_app/services/chat_media_service.dart';
import 'package:tapni_app/utils/microphone_helper.dart';

class ChatVoiceRecording {
  final String path;
  final int durationSec;

  const ChatVoiceRecording({required this.path, required this.durationSec});
}

class ChatVoiceService {
  ChatVoiceService._();

  static final AudioRecorder _recorder = AudioRecorder();
  static DateTime? _startedAt;
  static String? _activePath;

  static Future<bool> ensureMicPermission({bool openSettings = true}) {
    return MicrophoneHelper.ensurePermission(openSettings: openSettings);
  }

  static Future<bool> startRecording() async {
    if (kIsWeb) return false;
    if (!await ensureMicPermission(openSettings: true)) return false;
    if (await _recorder.isRecording()) return true;

    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/bq_voice_${DateTime.now().microsecondsSinceEpoch}.m4a';
    const config = RecordConfig(
      encoder: AudioEncoder.aacLc,
      bitRate: 128000,
      sampleRate: 44100,
    );
    await _recorder.start(config, path: path);
    _activePath = path;
    _startedAt = DateTime.now();
    return true;
  }

  static Future<ChatVoiceRecording?> stopRecording() async {
    if (kIsWeb) return null;
    if (!await _recorder.isRecording()) return null;
    final path = await _recorder.stop();
    final filePath = path ?? _activePath;
    final started = _startedAt;
    _startedAt = null;
    _activePath = null;
    if (filePath == null || filePath.isEmpty) return null;
    final file = File(filePath);
    if (!await file.exists()) return null;
    final durationSec = started == null
        ? 1
        : DateTime.now().difference(started).inSeconds.clamp(1, 3600);
    return ChatVoiceRecording(path: filePath, durationSec: durationSec);
  }

  static Future<void> cancelRecording() async {
    if (kIsWeb) return;
    if (await _recorder.isRecording()) {
      final path = await _recorder.stop();
      final filePath = path ?? _activePath;
      if (filePath != null && filePath.isNotEmpty) {
        final file = File(filePath);
        if (await file.exists()) await file.delete();
      }
    }
    _startedAt = null;
    _activePath = null;
  }

  static Future<ChatMediaUploadResult?> uploadRecording(
    ChatVoiceRecording recording,
  ) async {
    if (kIsWeb) return null;
    final bytes = await File(recording.path).readAsBytes();
    final dataUri = 'data:audio/mp4;base64,${base64Encode(bytes)}';
    return ChatMediaService.uploadDataUri(
      dataUri,
      fileName: 'voice.m4a',
      mimeType: 'audio/mp4',
    );
  }
}
