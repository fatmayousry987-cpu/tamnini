/// Helpers for the Arabic-Indic digits used in the UI.
library;

const List<String> _western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
const List<String> _arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// Writes every western digit of [text] as an Arabic-Indic digit.
String arabicDigits(String text) {
  final buffer = StringBuffer();
  for (final char in text.split('')) {
    final index = _western.indexOf(char);
    buffer.write(index == -1 ? char : _arabic[index]);
  }
  return buffer.toString();
}

/// Minutes and seconds in Arabic-Indic digits, like `١٤:٠٥`.
String formatClock(Duration left) {
  final minutes = left.inMinutes.toString().padLeft(2, '0');
  final seconds = (left.inSeconds % 60).toString().padLeft(2, '0');
  return arabicDigits('$minutes:$seconds');
}
