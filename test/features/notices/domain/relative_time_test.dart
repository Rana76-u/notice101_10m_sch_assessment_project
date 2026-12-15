import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/relative_time.dart';

void main() {
  const offset = Duration(hours: 6);
  final serverNow = DateTime.utc(2026, 12, 9, 8);

  RelativeTime bucketAt(DateTime published) =>
      RelativeTime.bucket(published, serverNow, offset);

  test('buckets short elapsed times', () {
    expect(bucketAt(DateTime.utc(2026, 12, 9, 7, 59, 30)), const JustNow());
    expect(bucketAt(DateTime.utc(2026, 12, 9, 7, 1)), const MinutesAgo(59));
  });

  test('buckets 60 minutes and same-day hours', () {
    expect(bucketAt(DateTime.utc(2026, 12, 9, 7)), const HoursAgo(1));
    expect(bucketAt(DateTime.utc(2026, 12, 9, 6)), const HoursAgo(2));
  });

  test('buckets calendar boundaries and weekday buckets', () {
    expect(
      RelativeTime.bucket(
        DateTime.utc(2026, 12, 8, 8),
        DateTime.utc(2026, 12, 9, 8),
        offset,
      ),
      const Yesterday(),
    );
    expect(
      bucketAt(DateTime.utc(2026, 12, 7, 8)),
      Weekday(DateTime.utc(2026, 12, 7, 14)),
    );
    expect(
      bucketAt(DateTime.utc(2026, 12, 6, 8)),
      Weekday(DateTime.utc(2026, 12, 6, 14)),
    );
  });

  test('buckets across midnight according to calendar days', () {
    expect(
      RelativeTime.bucket(
        DateTime.utc(2026, 12, 8, 17, 30),
        DateTime.utc(2026, 12, 8, 18, 30),
        offset,
      ),
      const Yesterday(),
    );
  });

  test('buckets 7 or more calendar days as dates', () {
    expect(
      bucketAt(DateTime.utc(2026, 12, 2, 8)),
      Date(DateTime.utc(2026, 12, 2, 14)),
    );
    expect(
      bucketAt(DateTime.utc(2025, 12, 2, 8)),
      Date(DateTime.utc(2025, 12, 2, 14)),
    );
  });

  test('ignores the device zone and uses the server offset', () {
    final utcResult = bucketAt(DateTime.utc(2026, 12, 9, 6));
    final localResult = RelativeTime.bucket(
      DateTime(2026, 12, 9, 12),
      DateTime(2026, 12, 9, 14),
      offset,
    );

    expect(utcResult, const HoursAgo(2));
    expect(localResult, const HoursAgo(2));
  });

  test('matches the seed expected labels', () {
    expect(bucketAt(DateTime.utc(2026, 12, 9, 6)), const HoursAgo(2));
    expect(bucketAt(DateTime.utc(2026, 12, 8, 8)), const Yesterday());
    expect(
      bucketAt(DateTime.utc(2026, 12, 7, 8)),
      Weekday(DateTime.utc(2026, 12, 7, 14)),
    );
    expect(
      bucketAt(DateTime.utc(2026, 12, 6, 8)),
      Weekday(DateTime.utc(2026, 12, 6, 14)),
    );
    expect(
      bucketAt(DateTime.utc(2026, 12, 2, 8)),
      Date(DateTime.utc(2026, 12, 2, 14)),
    );
  });
}
