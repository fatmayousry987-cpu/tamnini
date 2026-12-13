import 'package:flutter/services.dart';

/// Plays the phone ringtone and the vibration for the simulated call.
///
/// The sound comes from the Android side: there is no audio package in the
/// app. The ringtone volume follows the phone ring volume, so a phone on
/// silent stays silent. Every call is guarded, so the screen still works with
/// no plugin at all (widget tests, Android failures).
class FakeCallRinger {
  const FakeCallRinger();

  /// The channel of the Android side, in `MainActivity.kt`.
  static const MethodChannel channel = MethodChannel('tamnini/fake_call');

  /// Starts the ringtone and the vibration. True when the phone answered.
  Future<bool> start() async {
    try {
      await channel.invokeMethod<void>('startRinging');
      return true;
    } on MissingPluginException {
      return false;
    } catch (error) {
      return false;
    }
  }

  /// Stops both. Safe to call more than once.
  Future<void> stop() async {
    try {
      await channel.invokeMethod<void>('stopRinging');
    } catch (error) {
      // Nothing to stop, or no phone side. The screen closes anyway.
    }
  }
}
