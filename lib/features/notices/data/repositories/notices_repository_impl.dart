import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/data/datasources/notices_local_data_source.dart';
import 'package:notice_101/features/notices/data/mock/connectivity_probe.dart';
import 'package:notice_101/features/notices/data/mock/mock_api_adapter.dart';
import 'package:notice_101/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/mock/mock_notices_store.dart';
import 'package:notice_101/features/notices/data/models/notice_dto.dart';
import 'package:notice_101/features/notices/domain/entities/notices_snapshot.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl({required this.dio, required this.localDataSource});

  final Dio dio;
  final NoticesLocalDataSource localDataSource;

  @override
  Future<NoticesSnapshot> fetchNotices() async {
    try {
      final response = await dio.get<Object?>('/notices');
      final data = _decodeResponse(response.data);
      final snapshot = parseNoticesSnapshotJson(data);
      final overrides = await localDataSource.getOverrides();

      final merged = snapshot.notices
          .map(
            (notice) =>
                notice.copyWith(isRead: overrides[notice.id] ?? notice.isRead),
          )
          .toList(growable: false);

      var index = 0;
      final indexed = merged.map((notice) => (notice, index++)).toList();
      indexed.sort((left, right) {
        final publishedOrder = right.$1.publishedAt.compareTo(
          left.$1.publishedAt,
        );
        if (publishedOrder != 0) {
          return publishedOrder;
        }
        return left.$2.compareTo(right.$2);
      });

      return snapshot.copyWith(
        notices: indexed.map((item) => item.$1).toList(growable: false),
      );
    } on DataFailure {
      rethrow;
    } on DioException catch (error) {
      throw mapDioError(error);
    } catch (_) {
      throw const ServerFailure();
    }
  }

  @override
  Future<void> markRead(String id) async {
    try {
      await dio.post<Object?>('/notices/$id/read');
      await localDataSource.set(id, true);
    } on DataFailure {
      rethrow;
    } on DioException catch (error) {
      throw mapDioError(error);
    } catch (_) {
      throw const ServerFailure();
    }
  }

  @override
  Future<void> markAllRead(Iterable<String> ids) async {
    final idList = ids.toList(growable: false);
    try {
      await dio.post<Object?>('/notices/read-all');
      await localDataSource.setAll(idList, true);
    } on DataFailure {
      rethrow;
    } on DioException catch (error) {
      throw mapDioError(error);
    } catch (_) {
      throw const ServerFailure();
    }
  }

  @override
  Future<void> markUnread(String id) async {
    try {
      await dio.post<Object?>('/notices/$id/unread');
      await localDataSource.set(id, false);
    } on DataFailure {
      rethrow;
    } on DioException catch (error) {
      throw mapDioError(error);
    } catch (_) {
      throw const ServerFailure();
    }
  }

  Object? _decodeResponse(Object? data) {
    if (data is String) {
      try {
        return jsonDecode(data);
      } catch (_) {
        throw const DataFailure();
      }
    }
    return data;
  }
}

NoticesFailure mapDioError(DioException error) {
  if (error.type == DioExceptionType.connectionError ||
      error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.sendTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.transformTimeout) {
    return const NetworkFailure();
  }
  return const ServerFailure();
}

Dio createMockDio({
  MockNoticesStore? store,
  ConnectivityProbe? connectivityProbe,
  DebugFlags? debugFlags,
  MockApiConfig config = const MockApiConfig(),
  MockDelay? delay,
  FailureConsumed? onLoadFailureConsumed,
  FailureConsumed? onSaveFailureConsumed,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://mock.notice101.local',
      responseType: ResponseType.json,
    ),
  );
  dio.httpClientAdapter = MockApiAdapter(
    store: store ?? MockNoticesStore(),
    connectivityProbe: connectivityProbe,
    debugFlags: debugFlags,
    config: config,
    delay: delay,
    onLoadFailureConsumed: onLoadFailureConsumed,
    onSaveFailureConsumed: onSaveFailureConsumed,
  );
  return dio;
}

Dio createMockNoticesDio({
  MockNoticesStore? store,
  ConnectivityProbe? connectivityProbe,
  DebugFlags? debugFlags,
  MockApiConfig config = const MockApiConfig(),
  MockDelay? delay,
}) => createMockDio(
  store: store,
  connectivityProbe: connectivityProbe,
  debugFlags: debugFlags,
  config: config,
  delay: delay,
);

class DioClientFactory {
  const DioClientFactory();

  Dio createMock({
    MockNoticesStore? store,
    ConnectivityProbe? connectivityProbe,
    DebugFlags? debugFlags,
    MockApiConfig config = const MockApiConfig(),
    MockDelay? delay,
  }) => createMockDio(
    store: store,
    connectivityProbe: connectivityProbe,
    debugFlags: debugFlags,
    config: config,
    delay: delay,
  );
}
