/// Cleans a phone number into one stored form.
abstract final class PhoneNormalizer {
  /// Removes spaces, dashes and parentheses, then fixes the country prefix.
  static String normalize(String input) {
    final cleaned = input.replaceAll(RegExp(r'[\s\-()]'), '');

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
}
