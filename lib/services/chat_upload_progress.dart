import 'package:flutter/foundation.dart';

class ChatUploadProgress {
  ChatUploadProgress._();

  static final Map<String, ValueNotifier<double>> _values = {};

  static ValueNotifier<double> of(String localId) =>
      _values.putIfAbsent(localId, () => ValueNotifier<double>(0));

  static void clear(String localId) {
    _values[localId]?.value = 0;
  }
}
