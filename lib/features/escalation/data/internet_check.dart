import 'dart:io';

/// Tells the screen if the phone has a working internet connection.
abstract interface class InternetCheck {
  Future<bool> isOnline();
}

/// A plain DNS lookup with a short timeout. It never throws.
class SocketInternetCheck implements InternetCheck {
  const SocketInternetCheck();

  @override
  Future<bool> isOnline() async {
    try {
      final result = await InternetAddress.lookup(
        'example.com',
      ).timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
