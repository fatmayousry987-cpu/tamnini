/// The escalation text and the SMS link. Pure Dart, no Flutter import.
abstract final class EscalationMessage {
  static const String _base = 'أنا محتاجة مساعدة دلوقتي.';

  static const String _noLocation = 'الموقع مش متاح دلوقتي.';

  static const String _footer = 'رسالة من تطبيق طمّنيني';

  /// The full message. The maps link is added only when a location is known.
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

  static const String _shortBase = 'محتاجة مساعدة.';

  static const String _shortNoLocation = 'محتاجة مساعدة، كلميني حالًا';

  /// One short sentence plus the maps link, for an SMS. No sign-off, no emoji.
  /// The coordinates keep five decimals, so a usual Egyptian location keeps
  /// the whole text inside one SMS segment.
  static String buildShort({double? lat, double? lng}) {
    if (lat == null || lng == null) return _shortNoLocation;
    return '$_shortBase موقعي: https://maps.google.com/?q=${_round(lat)},${_round(lng)}';
  }

  static String _round(double value) {
    var text = value.toStringAsFixed(5);
    if (text.contains('.')) {
      text = text.replaceAll(RegExp(r'0+$'), '');
      if (text.endsWith('.')) {
        text = text.substring(0, text.length - 1);
      }
    }
    return text;
  }
}

/// Builds the `sms:` link that opens the messages app.
abstract final class SmsLink {
  /// The text goes in the body with percent encoding, so spaces stay spaces.
  static Uri build(String phone, String body) {
    return Uri.parse('sms:$phone?body=${Uri.encodeComponent(body)}');
  }
}

/// Builds the links that open WhatsApp with a ready text.
abstract final class WhatsAppLink {
  /// Digits only: no plus sign, no spaces, no dashes.
  static String digitsOnly(String phone) {
    return phone.replaceAll(RegExp('[^0-9]'), '');
  }

  /// The web link. Opens WhatsApp or its web page.
  static Uri build(String phone, String body) {
    return Uri.parse(
      'https://wa.me/${digitsOnly(phone)}?text=${Uri.encodeComponent(body)}',
    );
  }

  /// The app link. Opens the installed WhatsApp app directly.
  static Uri buildApp(String phone, String body) {
    return Uri.parse(
      'whatsapp://send?phone=${digitsOnly(phone)}'
      '&text=${Uri.encodeComponent(body)}',
    );
  }
}

/// How the message reaches a contact.
enum SendChannel { whatsapp, sms }

/// WhatsApp with internet, SMS without it.
SendChannel preferredChannel({required bool online}) {
  return online ? SendChannel.whatsapp : SendChannel.sms;
}
