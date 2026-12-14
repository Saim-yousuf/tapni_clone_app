import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapni_app/services/account_storage.dart';
import 'package:tapni_app/utils/preference_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an account without a session id does not inherit the previous one',
      () async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefHelper.getInstance();

    await AccountStorage.upsertAndActivate(
      userId: 'first',
      name: 'First',
      email: '',
      token: 'token-1',
      deviceSessionId: 'session-1',
    );
    await AccountStorage.upsertAndActivate(
      userId: 'second',
      name: 'Second',
      email: '',
      token: 'token-2',
    );

    expect(
      SharedPrefHelper.getString(SharedPrefHelper.utils.activeDeviceSessionId),
      isEmpty,
    );
  });
}
