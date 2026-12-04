import 'package:flutter_test/flutter_test.dart';
import 'package:recufacile_ci/services/security_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('un code PIN est vérifié et retiré correctement', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final security = SecurityService(prefs);

    expect(security.hasPin, isFalse);
    expect(await security.verifyPin('1234'), isFalse);

    await security.setPin('1234');
    expect(security.hasPin, isTrue);
    expect(await security.verifyPin('1234'), isTrue);
    expect(await security.verifyPin('4321'), isFalse);

    await security.removePin();
    expect(security.hasPin, isFalse);
  });
}
