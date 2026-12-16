import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notices_snapshot.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/screens/notices_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'swiping read to unread keeps the unread row visible across refresh and undo',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();

      final repository = _SwipeRepository();
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: EasyLocalization(
            supportedLocales: const [Locale('en'), Locale('bn')],
            fallbackLocale: const Locale('en'),
            path: 'assets/translations',
            saveLocale: false,
            startLocale: const Locale('en'),
            child: Builder(
              builder: (context) => MaterialApp(
                theme: noticeLightTheme(),
                darkTheme: noticeDarkTheme(),
                supportedLocales: context.supportedLocales,
                localizationsDelegates: [
                  context.localizationDelegates.first,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                locale: context.locale,
                home: const NoticesScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await container.read(noticesControllerProvider.future);
      await tester.pumpAndSettle();

      final readCard = find.byKey(const ValueKey('notice_card_read'));
      expect(readCard, findsOneWidget);
      await tester.fling(readCard, const Offset(-500, 0), 1200);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('notice_card_read')), findsOneWidget);
      expect(find.byKey(const ValueKey('dismiss_notice_read')), findsNothing);
      expect(find.text('New'), findsOneWidget);
      expect(container.read(unreadCountProvider), 1);
      expect(_noticeById(container, 'read').isRead, isFalse);

      await container.read(noticesControllerProvider.notifier).refresh();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('notice_card_read')), findsOneWidget);
      expect(find.byKey(const ValueKey('dismiss_notice_read')), findsNothing);
      expect(find.text('New'), findsOneWidget);
      expect(_noticeById(container, 'read').isRead, isFalse);

      await tester.tap(find.text('UNDO'));
      await tester.pumpAndSettle();
      expect(_noticeById(container, 'read').isRead, isTrue);
      expect(find.byKey(const ValueKey('notice_card_read')), findsOneWidget);
      expect(find.byKey(const ValueKey('dismiss_notice_read')), findsOneWidget);
      expect(find.text('New'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Notice _noticeById(ProviderContainer container, String id) => container
    .read(noticesControllerProvider)
    .requireValue
    .notices
    .singleWhere((notice) => notice.id == id);

class _SwipeRepository implements NoticesRepository {
  NoticesSnapshot _snapshot = NoticesSnapshot(
    notices: [
      Notice(
        id: 'read',
        category: NoticeCategory.general,
        titleEn: 'Previously read notice',
        titleBn: 'পঠিত বিজ্ঞপ্তি',
        bodyEn: 'Read body',
        bodyBn: 'পঠিত বিষয়',
        publishedAt: DateTime.utc(2026, 12, 9, 7),
        isRead: true,
      ),
    ],
    serverTime: DateTime.utc(2026, 12, 9, 8),
    serverUtcOffset: const Duration(hours: 6),
  );

  @override
  Future<NoticesSnapshot> fetchNotices() async => _snapshot;

  @override
  Future<void> markRead(String id) async => _setRead(id, true);

  @override
  Future<void> markAllRead(Iterable<String> ids) async {
    for (final id in ids) {
      _setRead(id, true);
    }
  }

  @override
  Future<void> markUnread(String id) async => _setRead(id, false);

  void _setRead(String id, bool isRead) {
    _snapshot = _snapshot.copyWith(
      notices: _snapshot.notices
          .map(
            (notice) =>
                notice.id == id ? notice.copyWith(isRead: isRead) : notice,
          )
          .toList(growable: false),
    );
  }
}
