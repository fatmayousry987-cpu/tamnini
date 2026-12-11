/// The escalation text and the SMS link. Pure Dart, no Flutter import.
abstract final class EscalationMessage {
  static const String _base = 'أنا محتاجة مساعدة دلوقتي.';

  static const String _noLocation = 'الموقع مش متاح دلوقتي.';

  static const String _footer = 'رسالة من تطبيق طمّنيني';

  /// The message. The maps link is added only when a location is known.
  static String build({double? lat, double? lng}) {
    final buffer = StringBuffer(_base);

    if (lat != null && lng != null) {
      buffer.write(' ده آخر موقع ليّا: https://maps.google.com/?q=$lat,$lng');
    } else {
      buffer.write(' $_noLocation');
    }

    buffer.write('\n$_footer');
    return buffer.toString();
  }
}

/// Builds the `sms:` link that opens the messages app.
abstract final class SmsLink {
  /// The text goes in the body with percent encoding, so spaces stay spaces.
  static Uri build(String phone, String body) {
    return Uri.parse('sms:$phone?body=${Uri.encodeComponent(body)}');
  }
}
