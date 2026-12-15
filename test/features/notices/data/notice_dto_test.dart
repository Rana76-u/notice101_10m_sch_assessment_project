import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/data/models/notice_dto.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';

void main() {
  Map<String, dynamic> noticeJson({
    String publishedAt = '2026-12-09T12:00:00+06:00',
    String? link,
  }) => <String, dynamic>{
    'id': 'n_001',
    'category': 'exams',
    'title_en': 'Title',
    'title_bn': 'শিরোনাম',
    'body_en': 'Body',
    'body_bn': 'বিষয়',
    'published_at': publishedAt,
    'is_read': false,
    'link': ?link,
  };

  test('parses ISO-8601 timestamps and unknown categories', () {
    final json = noticeJson()..['category'] = 'unknown';
    final dto = NoticeDto.fromJson(json);
    final notice = dto.toDomain(DateTime.parse('2026-12-09T14:00:00+06:00'));

    expect(notice.category, NoticeCategory.general);
    expect(
      notice.publishedAt,
      DateTime.parse('2026-12-09T12:00:00+06:00').toUtc(),
    );
  });

  test('parses HH:mm:ss using the snapshot server date', () {
    final snapshot = parseNoticesSnapshot(<String, dynamic>{
      'server_time': '2026-12-09T14:00:00+06:00',
      'notices': [noticeJson(publishedAt: '12:00:00')],
    });

    expect(snapshot.notices.single.publishedAt, DateTime.utc(2026, 12, 9, 6));
  });

  test('keeps missing links as null', () {
    final dto = NoticeDto.fromJson(noticeJson());
    expect(dto.toDomain().link, isNull);
  });

  test('falls back unknown category to general', () {
    final dto = NoticeDto.fromJson(noticeJson()..['category'] = 'sport');
    expect(dto.toDomain().category, NoticeCategory.general);
  });

  test('malformed JSON maps to DataFailure', () {
    expect(
      () => parseNoticesSnapshot(<String, dynamic>{
        'server_time': 'bad',
        'notices': <dynamic>[],
      }),
      throwsA(isA<DataFailure>()),
    );
    expect(
      () => parseNoticesSnapshot(<String, dynamic>{
        'server_time': '2026-12-09T14:00:00+06:00',
        'notices': 'not-a-list',
      }),
      throwsA(isA<DataFailure>()),
    );
  });

  test('snapshot extracts the server UTC offset', () {
    final snapshot = parseNoticesSnapshot(<String, dynamic>{
      'server_time': '2026-12-09T14:00:00+06:00',
      'notices': <dynamic>[noticeJson()],
    });

    expect(snapshot.serverUtcOffset, const Duration(hours: 6));
  });
}
