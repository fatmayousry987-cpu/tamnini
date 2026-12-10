import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  test('timezone: the UTC constant needs no name lookup', () {
    tzdata.initializeTimeZones();

    // The constant must exist without any lookup by name. The database calls
    // this location "Etc/UTC", which is why getLocation('UTC') failed.
    expect(tz.UTC.name, 'Etc/UTC');

    final endsAt = DateTime.utc(2026, 12, 10, 12, 20);
    final scheduled = tz.TZDateTime.from(endsAt, tz.UTC);

    // The absolute instant must stay the same.
    expect(scheduled.isAtSameMomentAs(endsAt), isTrue);
    expect(scheduled.millisecondsSinceEpoch, endsAt.millisecondsSinceEpoch);
  });
}
