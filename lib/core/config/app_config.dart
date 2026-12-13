/// Fixed app values for the MVP.
class AppConfig {
  const AppConfig._();

  /// Normal trip length in minutes.
  static const int defaultTripMinutes = 20;

  /// Demo trip length in seconds.
  static const int demoTripSeconds = 30;

  /// True when the build uses the short demo times (8 s to answer).
  /// Set with `--dart-define=DEMO_MODE=true`. Off by default.
  static const bool demoMode = bool.fromEnvironment('DEMO_MODE');

  /// Time to answer on the arrival check screen.
  static const int normalArrivalCheckGraceSeconds = 59;
  static const int demoArrivalCheckGraceSeconds = 8;

  /// The grace, from [demoMode]. The screens read the same value.
  static const int arrivalCheckGraceSeconds = demoMode
      ? demoArrivalCheckGraceSeconds
      : normalArrivalCheckGraceSeconds;

  /// The same choice, for a test that checks both values.
  static int graceSeconds({bool demo = demoMode}) =>
      demo ? demoArrivalCheckGraceSeconds : normalArrivalCheckGraceSeconds;

  /// Hold time for the SOS button.
  static const int sosHoldSeconds = 3;

  /// Time added by "extend" in normal mode.
  static const int defaultExtendMinutes = 10;

  /// Time added by "extend" in demo mode.
  static const int demoExtendSeconds = 30;

  /// The native SMS sender stays off in the MVP.
  static const bool enableNativeSmsSender = false;

  /// User agent name for OpenStreetMap tiles.
  static const String osmUserAgentPackageName = 'com.tamnini.app';
}
