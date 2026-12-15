import 'package:notice_101/features/notices/domain/entities/notices_snapshot.dart';

abstract interface class NoticesRepository {
  Future<NoticesSnapshot> fetchNotices();

  Future<void> markRead(String id);

  Future<void> markAllRead(Iterable<String> ids);

  Future<void> markUnread(String id);
}
