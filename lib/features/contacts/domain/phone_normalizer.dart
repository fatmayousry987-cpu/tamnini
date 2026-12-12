/// Cleans a phone number into one stored form, and checks Egyptian mobiles.
abstract final class PhoneNormalizer {
  /// Removes spaces, dashes and parentheses.
  static String _clean(String input) {
    return input.replaceAll(RegExp(r'[\s\-()]'), '');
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
