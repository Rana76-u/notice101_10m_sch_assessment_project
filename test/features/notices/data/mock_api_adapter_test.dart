import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/features/notices/data/mock/connectivity_probe.dart';
import 'package:notice_101/features/notices/data/mock/mock_api_adapter.dart';
import 'package:notice_101/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/mock/mock_notices_store.dart';

class FakeConnectivityProbe implements ConnectivityProbe {
  FakeConnectivityProbe(this.online);

  bool online;

  @override
  Future<bool> check() async => online;
}

List<Map<String, dynamic>> seedNotices() => <Map<String, dynamic>>[
  <String, dynamic>{
    'id': 'n_001',
    'category': 'exams',
    'title_en': 'One',
    'title_bn': 'এক',
    'body_en': 'Body',
    'body_bn': 'বিসয়',
    'published_at': '2026-12-09T12:00:00+06:00',
    'is_read': false,
  },
  <String, dynamic>{
    'id': 'n_002',
    'category': 'classes',
    'title_en': 'Two',
    'title_bn': 'দুই',
    'body_en': 'Body',
    'body_bn': 'বিসয়',
    'published_at': '2026-12-08T12:00:00+06:00',
    'is_read': true,
  },
];

void main() {
  late FakeConnectivityProbe probe;
  late MockNoticesStore store;
  late MockApiAdapter adapter;
  late Dio dio;

  setUp(() {
    probe = FakeConnectivityProbe(true);
    store = MockNoticesStore(initialNotices: seedNotices());
    adapter = MockApiAdapter(
      store: store,
      connectivityProbe: probe,
      config: const MockApiConfig(
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      ),
      delay: (_) async {},
    );
    dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'));
    dio.httpClientAdapter = adapter;
  });

  test('GET returns notices and unread filter', () async {
    final all = await dio.get<Map<String, dynamic>>('/notices');
    expect((all.data!['notices'] as List).length, 2);

    final unread = await dio.get<Map<String, dynamic>>(
      '/notices?filter=unread',
    );
    expect((unread.data!['notices'] as List).length, 1);
  });

  test(
    'POST read persists to the next GET and unknown id returns 404',
    () async {
      final read = await dio.post<Map<String, dynamic>>('/notices/n_001/read');
      expect(read.data!['is_read'], true);

      final snapshot = await dio.get<Map<String, dynamic>>('/notices');
      final notices = snapshot.data!['notices'] as List;
      final notice = notices.cast<Map<String, dynamic>>().singleWhere(
        (item) => item['id'] == 'n_001',
      );
      expect(notice['is_read'], true);

      await expectLater(
        dio.post('/notices/missing/read'),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    },
  );

  test('POST unread persists to the next GET', () async {
    await dio.post<Map<String, dynamic>>('/notices/n_002/read');
    final unread = await dio.post<Map<String, dynamic>>(
      '/notices/n_002/unread',
    );
    expect(unread.data!['is_read'], false);

    final snapshot = await dio.get<Map<String, dynamic>>('/notices');
    final notices = snapshot.data!['notices'] as List;
    final notice = notices.cast<Map<String, dynamic>>().singleWhere(
      (item) => item['id'] == 'n_002',
    );
    expect(notice['is_read'], false);
  });

  test('read-all updates unread count', () async {
    final result = await dio.post<Map<String, dynamic>>('/notices/read-all');
    expect(result.data!['updated'], 1);

    final snapshot = await dio.get<Map<String, dynamic>>('/notices');
    final notices = snapshot.data!['notices'] as List;
    expect(notices.where((notice) => notice['is_read'] == false), isEmpty);
  });

  test('fail-next load and save recover once', () async {
    var loadConsumed = 0;
    var saveConsumed = 0;
    final failingAdapter = MockApiAdapter(
      store: MockNoticesStore(initialNotices: seedNotices()),
      connectivityProbe: probe,
      debugFlags: const DebugFlags(failNextLoad: true, failNextSave: true),
      config: const MockApiConfig(
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      ),
      delay: (_) async {},
      onLoadFailureConsumed: () => loadConsumed++,
      onSaveFailureConsumed: () => saveConsumed++,
    );
    final failingDio = Dio(
      BaseOptions(baseUrl: 'https://mock.notice101.local'),
    );
    failingDio.httpClientAdapter = failingAdapter;

    await expectLater(failingDio.get('/notices'), throwsA(isA<DioException>()));
    await expectLater(failingDio.get('/notices'), completes);
    await expectLater(
      failingDio.post('/notices/n_001/read'),
      throwsA(isA<DioException>()),
    );
    await expectLater(failingDio.post('/notices/n_001/read'), completes);
    expect(loadConsumed, 1);
    expect(saveConsumed, 1);
  });

  test('return empty and offline behaviours', () async {
    final emptyAdapter = MockApiAdapter(
      store: MockNoticesStore(initialNotices: seedNotices()),
      connectivityProbe: probe,
      debugFlags: const DebugFlags(returnEmpty: true),
      config: const MockApiConfig(),
      delay: (_) async {},
    );
    final emptyDio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'));
    emptyDio.httpClientAdapter = emptyAdapter;
    final empty = await emptyDio.get<Map<String, dynamic>>('/notices');
    expect(empty.data!['notices'], isEmpty);

    probe.online = false;
    await expectLater(
      dio.get('/notices'),
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
  });

  test('configured delays are passed to the delay function', () async {
    final durations = <Duration>[];
    final delayedAdapter = MockApiAdapter(
      store: store,
      connectivityProbe: probe,
      config: const MockApiConfig(
        getDelay: Duration(seconds: 5),
        postDelay: Duration(milliseconds: 500),
      ),
      delay: (duration) async {
        durations.add(duration);
      },
    );
    final delayedDio = Dio(
      BaseOptions(baseUrl: 'https://mock.notice101.local'),
    );
    delayedDio.httpClientAdapter = delayedAdapter;

    await delayedDio.get('/notices');
    await delayedDio.post('/notices/n_001/read');
    expect(durations, <Duration>[
      const Duration(seconds: 5),
      const Duration(milliseconds: 500),
    ]);
  });
}
