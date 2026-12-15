import 'dart:async';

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

  testWidgets('loading keeps five skeleton rows for the full 5 s', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final fetchCompleter = Completer<NoticesSnapshot>();
    final repository = _CompletingNoticesRepository(fetchCompleter);
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.read(noticesControllerProvider);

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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('skeleton_list')), findsOneWidget);
    expect(find.byKey(const ValueKey('skeleton_row_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('skeleton_row_1')), findsOneWidget);
    expect(find.byKey(const ValueKey('skeleton_row_2')), findsOneWidget);
    expect(find.byKey(const ValueKey('skeleton_row_3')), findsOneWidget);
    expect(find.byKey(const ValueKey('skeleton_row_4')), findsOneWidget);
    expect(find.text('All'), findsNothing);
    expect(find.text('Mark all read'), findsNothing);

    await tester.pump(const Duration(milliseconds: 4999));
    expect(find.byKey(const ValueKey('skeleton_list')), findsOneWidget);

    fetchCompleter.complete(_CompletingNoticesRepository.snapshot);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const ValueKey('skeleton_list')), findsNothing);
  });
}

class _CompletingNoticesRepository implements NoticesRepository {
  _CompletingNoticesRepository(this.fetchCompleter);

  final Completer<NoticesSnapshot> fetchCompleter;

  @override
  Future<NoticesSnapshot> fetchNotices() => fetchCompleter.future;

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<void> markAllRead(Iterable<String> ids) async {}

  @override
  Future<void> markUnread(String id) async {}

  static final snapshot = NoticesSnapshot(
    notices: [
      Notice(
        id: 'exam',
        category: NoticeCategory.exams,
        titleEn: 'Exam',
        titleBn: 'পরীক্ষা',
        bodyEn: 'Body',
        bodyBn: 'বডি',
        publishedAt: DateTime.utc(2026, 12, 9, 6),
        isRead: false,
      ),
    ],
    serverTime: DateTime.utc(2026, 12, 9, 8),
    serverUtcOffset: const Duration(hours: 6),
  );
}
