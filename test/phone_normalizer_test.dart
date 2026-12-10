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
}
