import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/core/config/app_config.dart';

void main() {
  test('config: the grace is 59 s normally and 8 s in demo mode', () {
    expect(AppConfig.graceSeconds(demo: false), 59);
    expect(AppConfig.graceSeconds(demo: true), 8);
    expect(AppConfig.normalArrivalCheckGraceSeconds, 59);
    expect(AppConfig.demoArrivalCheckGraceSeconds, 8);
  });

  test('config: DEMO_MODE is off by default, so the grace stays 59 s', () {
    // The test build has no --dart-define=DEMO_MODE=true.
    expect(AppConfig.demoMode, isFalse);
    expect(AppConfig.arrivalCheckGraceSeconds, 59);
  });
}
