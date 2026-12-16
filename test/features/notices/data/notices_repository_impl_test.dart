import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/data/datasources/notices_local_data_source.dart';
import 'package:notice_101/features/notices/data/mock/connectivity_probe.dart';
import 'package:notice_101/features/notices/data/mock/mock_api_adapter.dart';
import 'package:notice_101/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/mock/mock_notices_store.dart';
import 'package:notice_101/features/notices/data/repositories/notices_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeConnectivityProbe implements ConnectivityProbe {
  FakeConnectivityProbe(this.online);

  bool online;

  @override
  Future<bool> check() async => online;
}

List<Map<String, dynamic>> seedNotices() => <Map<String, dynamic>>[
  <String, dynamic>{
    'id': 'n_old',
    'category': 'general',
    'title_en': 'Old',
    'title_bn': 'পুরনো',
    'body_en': 'Body',
    'body_bn': 'বিষয়',
    'published_at': '2026-12-01T10:00:00+06:00',
    'is_read': false,
  },
  <String, dynamic>{
    'id': 'n_new',
    'category': 'exams',
    'title_en': 'New',
    'title_bn': 'নতুন',
    'body_en': 'Body',
    'body_bn': 'বিষয়',
    'published_at': '2026-12-09T12:00:00+06:00',
    'is_read': false,
  },
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeConnectivityProbe probe;
  late MockNoticesStore store;
  late SharedPreferences prefs;
  late NoticesLocalDataSource local;
  late NoticesRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    local = NoticesLocalDataSource(prefs);
    probe = FakeConnectivityProbe(true);
    store = MockNoticesStore(initialNotices: seedNotices());
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://mock.notice101.local',
        responseType: ResponseType.json,
      ),
    );
    dio.httpClientAdapter = MockApiAdapter(
      store: store,
      connectivityProbe: probe,
      config: const MockApiConfig(
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      ),
      delay: (_) async {},
    );
    repository = NoticesRepositoryImpl(dio: dio, localDataSource: local);
  });

  test('merge overrides and sort newest first', () async {
    await local.set('n_old', true);

    final snapshot = await repository.fetchNotices();

    expect(snapshot.notices.first.id, 'n_new');
    expect(snapshot.notices.last.id, 'n_old');
    expect(snapshot.notices.last.isRead, true);
  });

  test('failed markRead does not persist the override', () async {
    final dio = createMockDio(
      store: store,
      connectivityProbe: probe,
      debugFlags: const DebugFlags(failNextSave: true),
      config: const MockApiConfig(
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      ),
      delay: (_) async {},
    );
    final failingRepository = NoticesRepositoryImpl(
      dio: dio,
      localDataSource: local,
    );

    await expectLater(
      failingRepository.markRead('n_new'),
      throwsA(isA<ServerFailure>()),
    );
    expect(await local.get('n_new'), isNull);
  });

  test('successful markRead persists only after POST', () async {
    await repository.markRead('n_new');
    expect(await local.get('n_new'), true);
  });

  test('read state remains read after repository re-instantiation', () async {
    await repository.markRead('n_new');

    final restartedPrefs = await SharedPreferences.getInstance();
    final restartedLocal = NoticesLocalDataSource(restartedPrefs);
    final restartedRepository = NoticesRepositoryImpl(
      dio: repository.dio,
      localDataSource: restartedLocal,
    );
    final snapshot = await restartedRepository.fetchNotices();
    final restartedNotice = snapshot.notices.firstWhere(
      (notice) => notice.id == 'n_new',
    );

    expect(restartedNotice.isRead, true);
  });

  test(
    'unread state remains unread after repository re-instantiation',
    () async {
      await repository.markRead('n_old');
      await repository.markUnread('n_old');

      final restartedPrefs = await SharedPreferences.getInstance();
      final restartedLocal = NoticesLocalDataSource(restartedPrefs);
      final restartedRepository = NoticesRepositoryImpl(
        dio: repository.dio,
        localDataSource: restartedLocal,
      );
      final snapshot = await restartedRepository.fetchNotices();
      final restartedNotice = snapshot.notices.firstWhere(
        (notice) => notice.id == 'n_old',
      );

      expect(restartedNotice.isRead, false);
    },
  );

  test('successful markAllRead persists all ids', () async {
    await repository.markAllRead(<String>{'n_new', 'n_old'});
    expect(await local.getOverrides(), <String, bool>{
      'n_new': true,
      'n_old': true,
    });
  });

  test('offline fetch maps to NetworkFailure', () async {
    probe.online = false;
    await expectLater(
      repository.fetchNotices(),
      throwsA(isA<NetworkFailure>()),
    );

    probe.online = true;
    final recovered = await repository.fetchNotices();
    expect(recovered.notices, isNotEmpty);
  });

  test('malformed DTO response maps to DataFailure', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'));
    dio.httpClientAdapter = _JsonResponseAdapter(<String, dynamic>{
      'server_time': 'bad',
      'notices': <dynamic>[],
    });
    final malformed = NoticesRepositoryImpl(dio: dio, localDataSource: local);

    await expectLater(malformed.fetchNotices(), throwsA(isA<DataFailure>()));
  });
}

class _JsonResponseAdapter implements HttpClientAdapter {
  _JsonResponseAdapter(this.body);

  final Map<String, dynamic> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(body),
    200,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
