import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

part 'notices_snapshot.freezed.dart';

@freezed
abstract class NoticesSnapshot with _$NoticesSnapshot {
  const factory NoticesSnapshot({
    required List<Notice> notices,
    required DateTime serverTime,
    required Duration serverUtcOffset,
  }) = _NoticesSnapshot;
}
