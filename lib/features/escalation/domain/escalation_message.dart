/// The escalation text and the SMS link. Pure Dart, no Flutter import.
abstract final class EscalationMessage {
  static const String _noLocation = 'الموقع مش متاح دلوقتي.';

  static const String _footer = 'رسالة من تطبيق طمّنيني';

  /// The full text, after the name. The maps link comes on its own line.
  static const String mainText =
      'مشواري خلص ومأكدتش إني وصلت. اتصلي بيا، ولو ما رديتش شوفي موقعي.';

  /// The full text when she pressed the SOS button instead.
  static const String sosText =
      'دوست زرار الاستغاثة وأنا محتاجة مساعدة دلوقتي. اتصلي بيا فوراً، ولو ما '
      'رديتش شوفي موقعي.';

  /// The one-line text of the short SMS, after the name.
  static const String shortText = 'مأكدتش وصولي. اتصلي بيا.';

  /// The one-line SOS text of the short SMS, after the name.
  ///
  /// With the five-decimal link the whole SMS is 70 characters, so it stays in
  /// one segment even when the name is dropped.
  static const String sosShortText = 'محتاجة مساعدة. اتصلي بيا.';

  /// One SMS segment. The short message never grows past this.
  static const int maxShortLength = 70;

  /// The full message. The name and the maps link are added only when known.
  /// With [isSos] the text is the SOS text, not the arrival-timeout text.
  static String build({
    String? name,
    double? lat,
    double? lng,
    bool isSos = false,
  }) {
    final clean = name?.trim() ?? '';
    final body = isSos ? sosText : mainText;
    final buffer = StringBuffer(clean.isEmpty ? body : 'أنا $clean، $body');

    if (lat != null && lng != null) {
      buffer.write('\nhttps://maps.google.com/?q=$lat,$lng');
    } else {
      buffer.write('\n$_noLocation');
    }

    buffer.write('\n$_footer');
    return buffer.toString();
  }

  /// One short text plus the maps link, for an SMS. No sign-off, no emoji.
  ///
  /// The whole message must stay inside one SMS segment, so the name is kept
  /// only when it fits. The link always keeps five decimals, so the location
  /// stays exact.
  static String buildShort({
    String? name,
    double? lat,
    double? lng,
    bool isSos = false,
  }) {
    final clean = name?.trim() ?? '';
    final named = clean.isEmpty ? null : clean;

    if (named != null) {
      final message = _shortBody(named, lat, lng, isSos: isSos);
      if (message.runes.length <= maxShortLength) return message;
    }
    return _shortBody(null, lat, lng, isSos: isSos);
  }

  static String _shortBody(
    String? name,
    double? lat,
    double? lng, {
    bool isSos = false,
  }) {
    final text = isSos ? sosShortText : shortText;
    final who = name == null ? text : 'أنا $name، $text';
    if (lat == null || lng == null) return who;

    return '$who https://maps.google.com/?q=${_round(lat)},${_round(lng)}';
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
