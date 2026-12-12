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

  const body =
      'محتاجة مساعدة. موقعي: https://maps.google.com/?q=30.04442,31.23571';

  test('whatsapp link: number has digits only and text is percent encoded', () {
    final uri = WhatsAppLink.build('0100 000 0000', body);

    expect(uri.scheme, 'https');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/01000000000');
    expect(uri.toString().contains('?text='), isTrue);
    expect(uri.toString().contains('%20'), isTrue);
    expect(uri.toString().contains('+'), isFalse);
    expect(uri.toString().contains('محتاجة'), isFalse);
    // WhatsApp must read back the same text.
    expect(Uri.decodeComponent(uri.query.substring('text='.length)), body);
  });

  test('whatsapp link: plus sign and spaces are removed from the number', () {
    expect(WhatsAppLink.digitsOnly('+20 100 000 0000'), '201000000000');
    expect(WhatsAppLink.digitsOnly('0100-000-0000'), '01000000000');

    final web = WhatsAppLink.build('+20 100 000 0000', body);
    final app = WhatsAppLink.buildApp('+20 100 000 0000', body);

    expect(web.query.contains('201000000000'), isFalse);
    expect(web.path, '/201000000000');
    expect(app.scheme, 'whatsapp');
    expect(app.host, 'send');
    expect(app.queryParameters['phone'], '201000000000');
    expect(app.query.contains('+'), isFalse);
  });

  test('short message: fits one unicode segment with a location', () {
    final message = EscalationMessage.buildShort(lat: 30.04442, lng: 31.23571);

    expect(message.length, lessThanOrEqualTo(70));
    expect(message.runes.length, lessThanOrEqualTo(70));
    expect(
      message.contains('https://maps.google.com/?q=30.04442,31.23571'),
      isTrue,
    );
    expect(message.contains('\n'), isFalse);
  });

  test('short message: works without location', () {
    final message = EscalationMessage.buildShort();

    expect(message.contains('https://maps.google.com'), isFalse);
    expect(message.contains('مأكدتش وصولي'), isTrue);
    expect(message.contains('\n'), isFalse);
  });

  test('short message: carries the whole text with the location link', () {
    final message = EscalationMessage.buildShort(
      name: 'فاطمة',
      lat: 30.04442,
      lng: 31.23571,
    );

    expect(message.startsWith(EscalationMessage.shortText), isTrue);
    expect(
      message.contains('https://maps.google.com/?q=30.04442,31.23571'),
      isTrue,
    );
    expect(
      message.runes.length,
      lessThanOrEqualTo(EscalationMessage.maxShortLength),
    );
  });

  test('short message: keeps the name when it fits', () {
    final message = EscalationMessage.buildShort(name: 'فاطمة');

    expect(message.contains('فاطمة'), isTrue);
    expect(
      message.runes.length,
      lessThanOrEqualTo(EscalationMessage.maxShortLength),
    );
    expect(message.contains('\n'), isFalse);
  });

  test('short message: drops the name to stay one segment', () {
    final message = EscalationMessage.buildShort(
      name: 'فاطمة',
      lat: 30.04442,
      lng: 31.23571,
    );

    expect(
      message.runes.length,
      lessThanOrEqualTo(EscalationMessage.maxShortLength),
    );
    expect(message.contains('فاطمة'), isFalse);
    expect(
      message.contains('https://maps.google.com/?q=30.04442,31.23571'),
      isTrue,
    );
  });

  test('short message: no forbidden wording', () {
    final messages = [
      EscalationMessage.buildShort(name: 'فاطمة'),
      EscalationMessage.buildShort(name: 'فاطمة', lat: 30.04442, lng: 31.23571),
      EscalationMessage.buildShort(lat: 30.04442, lng: 31.23571),
      EscalationMessage.buildShort(),
    ];

    for (final message in messages) {
      for (final word in forbidden) {
        expect(message.contains(word), isFalse);
      }
    }
  });

  test('channel: offline prefers sms', () {
    expect(preferredChannel(online: false), SendChannel.sms);
  });

  test('channel: online prefers whatsapp', () {
    expect(preferredChannel(online: true), SendChannel.whatsapp);
  });
}
