import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notices_snapshot.dart';

part 'notice_dto.freezed.dart';

@freezed
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    required Object? category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required Object? publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) {
    final requiredStrings = <String, dynamic>{
      'id': json['id'],
      'title_en': json['title_en'],
      'title_bn': json['title_bn'],
      'body_en': json['body_en'],
      'body_bn': json['body_bn'],
      'is_read': json['is_read'],
    };
    if (requiredStrings.values.any((value) => value == null) ||
        requiredStrings['id'] is! String ||
        requiredStrings['title_en'] is! String ||
        requiredStrings['title_bn'] is! String ||
        requiredStrings['body_en'] is! String ||
        requiredStrings['body_bn'] is! String ||
        requiredStrings['is_read'] is! bool ||
        json['published_at'] == null) {
      throw const DataFailure();
    }

    return NoticeDto(
      id: requiredStrings['id'] as String,
      category: json['category'],
      titleEn: requiredStrings['title_en'] as String,
      titleBn: requiredStrings['title_bn'] as String,
      bodyEn: requiredStrings['body_en'] as String,
      bodyBn: requiredStrings['body_bn'] as String,
      publishedAt: json['published_at'],
      isRead: requiredStrings['is_read'] as bool,
      link: json['link'] is String ? json['link'] as String : null,
    );
  }

  Notice toDomain([DateTime? serverTime]) {
    final parsedServerTime = serverTime ?? DateTime.now().toUtc();
    final serverOffset = parseServerUtcOffset(parsedServerTime);
    final publishedAt = parsePublishedAt(
      publishedAtValue: this.publishedAt,
      serverTime: parsedServerTime,
      serverOffset: serverOffset,
    );

    return Notice(
      id: id,
      category: NoticeCategory.fromJson(category),
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: publishedAt,
      isRead: isRead,
      link: link,
    );
  }

  Object? get publishedAtValue => publishedAt;

  Notice toDomainWithServer({
    required DateTime serverTime,
    required Duration serverOffset,
  }) {
    final publishedAt = parsePublishedAt(
      publishedAtValue: this.publishedAt,
      serverTime: serverTime,
      serverOffset: serverOffset,
    );

    return Notice(
      id: id,
      category: NoticeCategory.fromJson(category),
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: publishedAt,
      isRead: isRead,
      link: link,
    );
  }
}

@freezed
abstract class NoticesSnapshotDto with _$NoticesSnapshotDto {
  const NoticesSnapshotDto._();

  const factory NoticesSnapshotDto({
    required Object? serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesSnapshotDto;

  factory NoticesSnapshotDto.fromJson(Map<String, dynamic> json) {
    final serverTime = json['server_time'];
    final noticesJson = json['notices'];
    if (serverTime == null || noticesJson is! List) {
      throw const DataFailure();
    }

    final notices = <NoticeDto>[];
    for (final item in noticesJson) {
      if (item is! Map) {
        throw const DataFailure();
      }
      notices.add(NoticeDto.fromJson(Map<String, dynamic>.from(item)));
    }

    return NoticesSnapshotDto(serverTime: serverTime, notices: notices);
  }

  NoticesSnapshot toDomain() {
    final serverTimeValue = parseServerTime(serverTime);
    final serverOffset = parseServerUtcOffset(serverTime);

    return NoticesSnapshot(
      notices: notices
          .map(
            (notice) => notice.toDomainWithServer(
              serverTime: serverTimeValue,
              serverOffset: serverOffset,
            ),
          )
          .toList(growable: false),
      serverTime: serverTimeValue.toUtc(),
      serverUtcOffset: serverOffset,
    );
  }
}

NoticesSnapshot parseNoticesSnapshot(Object? json) {
  if (json is! Map) {
    throw const DataFailure();
  }

  try {
    final map = Map<String, dynamic>.from(json);
    final snapshot = NoticesSnapshotDto.fromJson(map);
    return snapshot.toDomain();
  } on DataFailure {
    rethrow;
  } catch (_) {
    throw const DataFailure();
  }
}

NoticesSnapshot parseNoticeSnapshot(Object? json) => parseNoticesSnapshot(json);

NoticesSnapshot parseNoticesSnapshotJson(Object? json) =>
    parseNoticesSnapshot(json);

DateTime parsePublishedAt({
  required Object? publishedAtValue,
  required DateTime serverTime,
  required Duration serverOffset,
}) {
  if (publishedAtValue is DateTime) {
    return publishedAtValue.toUtc();
  }
  if (publishedAtValue is! String) {
    throw const DataFailure();
  }

  final isoValue = publishedAtValue.trim();
  if (isoValue.isNotEmpty && isoValue.contains(RegExp(r'[Tt]'))) {
    try {
      return DateTime.parse(isoValue).toUtc();
    } catch (_) {
      throw const DataFailure();
    }
  }

  final timeOnly = RegExp(r'^(\d{2}):(\d{2}):(\d{2})$').firstMatch(isoValue);
  if (timeOnly == null) {
    throw const DataFailure();
  }

  final serverWallTime = _serverWallTime(serverTime, serverOffset);
  final hour = int.parse(timeOnly.group(1)!);
  final minute = int.parse(timeOnly.group(2)!);
  final second = int.parse(timeOnly.group(3)!);
  if (hour > 23 || minute > 59 || second > 59) {
    throw const DataFailure();
  }

  final utcInstant = DateTime.utc(
    serverWallTime.year,
    serverWallTime.month,
    serverWallTime.day,
    hour,
    minute,
    second,
  ).subtract(serverOffset);
  return utcInstant;
}

DateTime parseServerTime(Object? value) {
  if (value is DateTime) {
    return value.toUtc();
  }
  if (value is! String) {
    throw const DataFailure();
  }

  try {
    return DateTime.parse(value).toUtc();
  } catch (_) {
    throw const DataFailure();
  }
}

Duration parseServerUtcOffset(Object? serverTime) {
  if (serverTime is String) {
    return parseServerUtcOffsetFromString(serverTime);
  }
  if (serverTime is DateTime) {
    return serverTime.timeZoneOffset;
  }
  return Duration.zero;
}

Duration parseServerUtcOffsetFromString(String serverTime) {
  final match = RegExp(
    r'(?:T\d{2}:\d{2}:\d{2}(?:\.\d+)?)([+-])(\d{2})(:?)(\d{2})$',
  ).firstMatch(serverTime);
  if (match == null) {
    return Duration.zero;
  }

  final sign = match.group(1) == '-' ? -1 : 1;
  final hours = int.parse(match.group(2)!);
  final minutes = int.parse(match.group(4)!);
  return Duration(hours: sign * hours, minutes: sign * minutes);
}

DateTime _serverWallTime(DateTime serverTime, Duration serverOffset) =>
    serverTime.toUtc().add(serverOffset);
