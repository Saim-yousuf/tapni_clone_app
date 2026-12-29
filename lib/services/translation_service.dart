import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Free, no-key message translation via Google Translate's public web
/// endpoint (same one translate.google.com itself calls). Chosen over
/// MyMemory because its language auto-detection handles Roman-script
/// text (Roman Urdu, Hinglish, …) far better.
class TranslationService {
  TranslationService._();

  static const _enabledKey = 'chat_translate_enabled';
  static const _sourceKey = 'chat_translate_source_lang';
  static const _targetKey = 'chat_translate_target_lang';

  /// Sentinel for "detect the message's language automatically", like
  /// WhatsApp's default "Translate from" option.
  static const autoCode = 'auto';
  static const defaultTargetCode = 'en';

  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? false;
  }

  static Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
  }

  static Future<String> sourceLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sourceKey) ?? autoCode;
  }

  static Future<bool> hasSourceLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_sourceKey);
  }

  static Future<void> setSourceLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sourceKey, code);
  }

  static Future<String> targetLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_targetKey) ?? defaultTargetCode;
  }

  static Future<bool> hasTargetLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_targetKey);
  }

  static Future<void> setTargetLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_targetKey, code);
  }

  static Future<String?> translate(
    String text, {
    required String targetCode,
    String sourceCode = autoCode,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
      'client': 'gtx',
      'sl': sourceCode == autoCode ? autoCode : _googleCode(sourceCode),
      'tl': _googleCode(targetCode),
      'dt': 't',
      'q': trimmed,
    });
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body);
      if (body is! List || body.isEmpty || body[0] is! List) return null;
      final buffer = StringBuffer();
      for (final segment in body[0] as List) {
        if (segment is List && segment.isNotEmpty && segment[0] is String) {
          buffer.write(segment[0] as String);
        }
      }
      final translated = buffer.toString().trim();
      return translated.isEmpty ? null : translated;
    } catch (_) {
      return null;
    }
  }

  static String _googleCode(String code) {
    final hyphenated = code.replaceAll('_', '-');
    if (hyphenated.startsWith('zh-') || hyphenated.startsWith('pt-')) {
      return hyphenated;
    }
    final base = hyphenated.split('-').first;
    const unsupported = {'fil': 'tl', 'prs': 'fa'};
    return unsupported[base] ?? base;
  }
}
