import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/features/notifications/data/notification_texts.dart';

void main() {
  test('texts: no forbidden wording in any notification string', () {
    // Forbidden phrases from AGENTS.md, written as Unicode escapes
    // so this file never contains the Arabic text itself.
    const forbidden = [
      '\u062a\u0644\u0642\u0627\u0626\u064a',
      '\u062a\u0644\u0642\u0627\u0626\u064a\u0627\u064b',
      '\u0628\u064a\u062a\u0628\u0639\u062a \u0644\u0648\u062d\u062f\u0647',
      '\u062a\u0645 \u0627\u0644\u0625\u0631\u0633\u0627\u0644',
    ];

    for (final text in NotificationTexts.all) {
      for (final word in forbidden) {
        expect(
          text.contains(word),
          isFalse,
          reason: 'A notification text contains a forbidden phrase',
        );
      }
    }
  });

  test('texts: every string is not empty', () {
    for (final text in NotificationTexts.all) {
      expect(text.trim(), isNotEmpty);
    }
  });
}
