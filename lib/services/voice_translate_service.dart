import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/services/translation_service.dart';
import 'package:tapni_app/utils/microphone_helper.dart';

enum VoiceTranslateFailure { permissionDenied, unsupported, noSpeechHeard }

class VoiceTranslateResult {
  final String transcript;
  final String? translated;
  final VoiceTranslateFailure? failure;

  const VoiceTranslateResult({
    this.transcript = '',
    this.translated,
    this.failure,
  });

  bool get ok => failure == null && transcript.isNotEmpty;
}

/// Transcribes a voice note using the phone's own speech recognizer, then
/// translates the transcript. The recognizer only listens to the mic, so this
/// plays the note out loud while listening - quality depends on device
/// volume and background noise, and the phone must support speech
/// recognition for the spoken language.
class VoiceTranslateService {
  VoiceTranslateService._();

  static Future<VoiceTranslateResult> transcribeAndTranslate(
    ChatMediaPayload media, {
    required String targetCode,
    String sourceCode = TranslationService.autoCode,
  }) async {
    if (kIsWeb) {
      return const VoiceTranslateResult(
        failure: VoiceTranslateFailure.unsupported,
      );
    }
    final granted = await MicrophoneHelper.ensurePermission(
      openSettings: false,
    );
    if (!granted) {
      return const VoiceTranslateResult(
        failure: VoiceTranslateFailure.permissionDenied,
      );
    }

    final localPath = media.localPath;
    final hasLocal = localPath.isNotEmpty && File(localPath).existsSync();
    final isRemote =
        media.url.startsWith('http://') || media.url.startsWith('https://');
    if (!hasLocal && !isRemote) {
      return const VoiceTranslateResult(
        failure: VoiceTranslateFailure.unsupported,
      );
    }

    final recognizer = stt.SpeechToText();
    bool ready = false;
    try {
      ready = await recognizer.initialize();
    } catch (_) {
      ready = false;
    }
    if (!ready) {
      return const VoiceTranslateResult(
        failure: VoiceTranslateFailure.unsupported,
      );
    }

    final seconds = (media.durationSec ?? 30).clamp(5, 120);
    final player = AudioPlayer();
    final done = Completer<void>();
    final sub = player.onPlayerComplete.listen((_) {
      if (!done.isCompleted) done.complete();
    });

    String best = '';
    try {
      await recognizer.listen(
        onResult: (result) {
          if (result.recognizedWords.trim().isNotEmpty) {
            best = result.recognizedWords;
          }
        },
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          listenMode: stt.ListenMode.dictation,
          listenFor: Duration(seconds: seconds + 6),
          pauseFor: Duration(seconds: seconds + 6),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await player.play(
        hasLocal ? DeviceFileSource(localPath) : UrlSource(media.url),
      );
      await done.future.timeout(
        Duration(seconds: seconds + 10),
        onTimeout: () {},
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
    } catch (_) {
      // fall through with whatever was recognized so far
    } finally {
      await sub.cancel();
      await player.dispose();
      await recognizer.stop();
    }

    final transcript = best.trim();
    if (transcript.isEmpty) {
      return const VoiceTranslateResult(
        failure: VoiceTranslateFailure.noSpeechHeard,
      );
    }
    final translated = await TranslationService.translate(
      transcript,
      sourceCode: sourceCode,
      targetCode: targetCode,
    );
    return VoiceTranslateResult(transcript: transcript, translated: translated);
  }
}
