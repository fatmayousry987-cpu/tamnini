/// Cleans a phone number into one stored form, and checks Egyptian mobiles.
abstract final class PhoneNormalizer {
  /// Arabic-Indic and Persian digits, mapped to the ASCII digit of each.
  static const List<String> _digitRuns = [
    '٠١٢٣٤٥٦٧٨٩',
    '۰۱۲۳۴۵۶۷۸۹',
  ];

  /// Every digit becomes ASCII, then spaces, dashes and parentheses go.
  static String _clean(String input) {
    var cleaned = input;
    for (var index = 0; index < _digitRuns.length; index++) {
      for (var digit = 0; digit < 10; digit++) {
        cleaned = cleaned.replaceAll(_digitRuns[index][digit], '$digit');
      }
    }
    return cleaned.replaceAll(RegExp(r'[\s\-()]'), '');
  }

  /// Removes spaces, dashes and parentheses, then fixes the country prefix.
  static String normalize(String input) {
    final cleaned = _clean(input);

    if (cleaned.startsWith('+')) {
      return cleaned;
    }

    if (cleaned.startsWith('00')) {
      return '+${cleaned.substring(2)}';
    }

    if (RegExp(r'^01\d{9}$').hasMatch(cleaned)) {
      return '+20${cleaned.substring(1)}';
    }

    return cleaned;
  }

  /// True for an Egyptian mobile: `01` and 9 more digits, or `+20` and the same
  /// number without the leading zero.
  ///
  /// An SMS needs a mobile number, so landlines are not accepted.
  static bool isValidEgyptian(String input) {
    final cleaned = _clean(input);
    const pattern = '[0125]\\d{8}';
    return RegExp('^01$pattern\$').hasMatch(cleaned) ||
        RegExp('^\\+201$pattern\$').hasMatch(cleaned) ||
        RegExp('^00201$pattern\$').hasMatch(cleaned);
  }
}
