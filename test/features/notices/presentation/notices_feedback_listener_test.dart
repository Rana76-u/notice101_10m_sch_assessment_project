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
import 'package:notice_101/features/notices/presentation/widgets/notices_feedback_listener.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('save and refresh failures show localized snackbar feedback', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final repository = _FeedbackRepository();
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(noticesControllerProvider.future);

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
              home: const NoticesFeedbackListener(
                child: Scaffold(body: SizedBox()),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    container.read(noticesEffectsProvider.notifier).emitSaveFailed(
      SaveFailureKind.single,
      ['exam'],
    );
    await tester.pump();
    await tester.pump();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('RETRY'));
    await tester.pump();
    expect(repository.markReadCalls, ['exam']);

    container.read(noticesEffectsProvider.notifier).emitSaveFailed(
      SaveFailureKind.all,
      ['exam'],
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text("Couldn't mark all as read"), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('RETRY'));
    await tester.pump();
    expect(repository.markAllReadCalls, isNotEmpty);

    container.read(noticesEffectsProvider.notifier).emitRefreshFailed();
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text("Couldn't load notices"), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('RETRY'));
    await tester.pump();
    expect(repository.fetchCalls, greaterThan(1));
  });
}

class _FeedbackRepository implements NoticesRepository {
  final markReadCalls = <String>[];
  final markAllReadCalls = <Iterable<String>>[];
  var fetchCalls = 0;

  @override
  Future<NoticesSnapshot> fetchNotices() async {
    fetchCalls++;
    return _snapshot;
  }

  @override
  Future<void> markRead(String id) async {
    markReadCalls.add(id);
  }

  @override
  Future<void> markAllRead(Iterable<String> ids) async {
    markAllReadCalls.add(ids);
  }

  @override
  Future<void> markUnread(String id) async {}

  static final _snapshot = NoticesSnapshot(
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
      Notice(
        id: 'class',
        category: NoticeCategory.classes,
        titleEn: 'Class',
        titleBn: 'ক্লাস',
        bodyEn: 'Class body',
        bodyBn: 'ক্লাস বডি',
        publishedAt: DateTime.utc(2026, 12, 8, 8),
        isRead: false,
      ),
    ],
    serverTime: DateTime.utc(2026, 12, 9, 8),
    serverUtcOffset: const Duration(hours: 6),
  );
}
