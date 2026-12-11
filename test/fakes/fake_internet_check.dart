import 'package:tamnini/features/escalation/data/internet_check.dart';

/// An internet check with a fixed answer, for tests.
class FakeInternetCheck implements InternetCheck {
  FakeInternetCheck({required this.online});

  final bool online;

  /// How many times the screen asked for the connection state.
  int calls = 0;

  @override
  Future<bool> isOnline() async {
    calls++;
    return online;
  }
}
