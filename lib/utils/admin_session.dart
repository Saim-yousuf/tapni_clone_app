import 'package:tapni_app/utils/preference_helper.dart';

class AdminSession {
  static const _tokenKey = 'admin_jwt_token';

  static Future<String?> get token async =>
      SharedPrefHelper.getString(_tokenKey);

  static Future<void> saveToken(String value) =>
      SharedPrefHelper.putString(_tokenKey, value);

  static Future<void> clear() async {
    await SharedPrefHelper.remove(_tokenKey);
  }

  static Future<bool> get isSignedIn async {
    final t = await token;
    return t != null && t.isNotEmpty;
  }
}