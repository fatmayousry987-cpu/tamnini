import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/features/contacts/domain/phone_normalizer.dart';

void main() {
  test('phone: spaces and dashes are removed', () {
    expect(PhoneNormalizer.normalize('010 1234 5678'), '+201012345678');
    expect(PhoneNormalizer.normalize('010-1234-5678'), '+201012345678');
    expect(PhoneNormalizer.normalize('(010) 1234 5678'), '+201012345678');
  });

  test('phone: a leading plus sign is kept', () {
    expect(PhoneNormalizer.normalize('+20 101 234 5678'), '+201012345678');
    expect(PhoneNormalizer.normalize('+201012345678'), '+201012345678');
    expect(PhoneNormalizer.normalize('+1 555 123 4567'), '+15551234567');
  });

  test('phone: a double zero prefix becomes a plus sign', () {
    expect(PhoneNormalizer.normalize('00201012345678'), '+201012345678');
    expect(PhoneNormalizer.normalize('00 20 101 234 5678'), '+201012345678');
  });

  test('phone: an Egyptian local number gets the country code', () {
    expect(PhoneNormalizer.normalize('01012345678'), '+201012345678');
    expect(PhoneNormalizer.normalize('01112345678'), '+201112345678');
    expect(PhoneNormalizer.normalize('01212345678'), '+201212345678');
  });

  test('phone: an unknown format is only cleaned', () {
    expect(PhoneNormalizer.normalize('12345'), '12345');
    expect(PhoneNormalizer.normalize('01 2345'), '012345');
    expect(PhoneNormalizer.normalize(''), '');
  });

  test('phone: Arabic-Indic digits become ASCII digits', () {
    expect(PhoneNormalizer.normalize('٠١٠١٢٣٤٥٦٧٨'), '+201012345678');
    expect(PhoneNormalizer.isValidEgyptian('٠١٠١٢٣٤٥٦٧٨'), isTrue);
  });

  test('phone: Persian digits become ASCII digits', () {
    expect(PhoneNormalizer.normalize('۰۱۰۱۲۳۴۵۶۷۸'), '+201012345678');
    expect(PhoneNormalizer.isValidEgyptian('۰۱۰۱۲۳۴۵۶۷۸'), isTrue);
  });

  test('phone: an Egyptian mobile is valid', () {
    for (final number in const [
      '01012345678',
      '01112345678',
      '01212345678',
      '01512345678',
      '010 1234 5678',
      '010-1234-5678',
      '+201012345678',
      '+20 101 234 5678',
      '00201012345678',
    ]) {
      expect(PhoneNormalizer.isValidEgyptian(number), isTrue, reason: number);
    }
  });

  test('phone: a bad number is not valid', () {
    for (final number in const [
      '',
      '12345',
      '0101234567',
      '010123456789',
      '01312345678',
      '0223456789',
      '+201312345678',
      '+15551234567',
      'whatsapp',
    ]) {
      expect(PhoneNormalizer.isValidEgyptian(number), isFalse, reason: number);
    }
  });
}
