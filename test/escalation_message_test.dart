import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/features/escalation/domain/escalation_message.dart';

void main() {
  const forbidden = [
    '\u062a\u0644\u0642\u0627\u0626\u064a',
    '\u062a\u0644\u0642\u0627\u0626\u064a\u0627\u064b',
    '\u0628\u064a\u062a\u0628\u0639\u062a \u0644\u0648\u062d\u062f\u0647',
    '\u062a\u0645 \u0627\u0644\u0625\u0631\u0633\u0627\u0644',
    '\u062a\u0645 \u0625\u0631\u0633\u0627\u0644',
    '\u0647\u0646\u0628\u0639\u062a',
    '\u0633\u064a\u062a\u0645',
  ];

  test('message: includes the maps link when location exists', () {
    final message = EscalationMessage.build(lat: 30.0444, lng: 31.2357);

    expect(
      message.contains('https://maps.google.com/?q=30.0444,31.2357'),
      isTrue,
    );
    expect(
      message.contains('\nhttps://maps.google.com/?q=30.0444,31.2357'),
      isTrue,
    );
    expect(message.endsWith('رسالة من تطبيق طمّنيني'), isTrue);
  });

  test('message: works without location', () {
    final message = EscalationMessage.build();

    expect(message.contains('https://maps.google.com'), isFalse);
    expect(message.contains('الموقع مش متاح'), isTrue);
    expect(message.startsWith(EscalationMessage.mainText), isTrue);
    expect(message.endsWith('رسالة من تطبيق طمّنيني'), isTrue);
  });

  test('message: includes the name when it is saved', () {
    final message = EscalationMessage.build(
      name: 'فاطمة',
      lat: 30.0444,
      lng: 31.2357,
    );

    expect(
      message.startsWith('أنا فاطمة، ${EscalationMessage.mainText}'),
      isTrue,
    );
    expect(
      message.contains('https://maps.google.com/?q=30.0444,31.2357'),
      isTrue,
    );
    expect(message.endsWith('رسالة من تطبيق طمّنيني'), isTrue);
  });

  test('message: an empty name keeps the old wording', () {
    final plain = EscalationMessage.build();

    expect(EscalationMessage.build(name: ''), plain);
    expect(EscalationMessage.build(name: '   '), plain);
    expect(plain.startsWith(EscalationMessage.mainText), isTrue);
    expect(plain.contains('أنا '), isFalse);
  });

  test('message: no forbidden wording', () {
    final messages = [
      EscalationMessage.build(name: 'فاطمة', lat: 30.0444, lng: 31.2357),
      EscalationMessage.build(lat: 30.0444, lng: 31.2357),
      EscalationMessage.build(name: 'فاطمة'),
      EscalationMessage.build(),
    ];

    for (final message in messages) {
      for (final word in forbidden) {
        expect(message.contains(word), isFalse);
      }
    }
  });

  test('sos message: the arrival-timeout wording is not used', () {
    final message = EscalationMessage.build(
      name: 'فاطمة',
      lat: 30.0444,
      lng: 31.2357,
      isSos: true,
    );

    expect(
      message.startsWith('أنا فاطمة، ${EscalationMessage.sosText}'),
      isTrue,
    );
    expect(message.contains('دوست زرار الاستغاثة'), isTrue);
    expect(message.contains('محتاجة مساعدة دلوقتي'), isTrue);
    expect(message.contains('مشواري خلص'), isFalse);
    expect(
      message.contains('https://maps.google.com/?q=30.0444,31.2357'),
      isTrue,
    );
    expect(message.endsWith('رسالة من تطبيق طمّنيني'), isTrue);
  });

  test('sos short sms: one segment, and the name goes first when long', () {
    final short = EscalationMessage.buildShort(
      name: 'فاطمة',
      lat: 30.0444,
      lng: 31.2357,
      isSos: true,
    );

    expect(short.contains('مشواري خلص'), isFalse);
    expect(short.contains('محتاجة مساعدة دلوقتي'), isTrue);
    expect(short.contains('https://maps.google.com/?q=30.0444,31.2357'), isTrue);
    // The whole SOS short text plus the link and the name is over 70 characters,
    // so the name goes first, as the rule says.
    expect(short.startsWith(EscalationMessage.sosShortText), isTrue);
    expect(short.contains('فاطمة'), isFalse);
  });

  test('sos: no forbidden wording', () {
    final messages = [
      EscalationMessage.build(name: 'فاطمة', isSos: true),
      EscalationMessage.build(isSos: true),
      EscalationMessage.buildShort(name: 'فاطمة', isSos: true),
      EscalationMessage.buildShort(isSos: true),
    ];

    for (final message in messages) {
      for (final word in forbidden) {
        expect(message.contains(word), isFalse);
      }
    }
  });

  test('sms uri: body is percent encoded with no plus signs', () {
    const phone = '01000000000';
    final body = EscalationMessage.build(lat: 30.0444, lng: 31.2357);

    final uri = SmsLink.build(phone, body);

    expect(uri.scheme, 'sms');
    expect(uri.path, phone);
    expect(uri.toString().contains('+'), isFalse);
    expect(uri.toString().contains('%20'), isTrue);
    expect(uri.toString().contains('?body='), isTrue);
    // The messages app must read back the same text.
    expect(Uri.decodeComponent(uri.query.substring('body='.length)), body);
  });
}
