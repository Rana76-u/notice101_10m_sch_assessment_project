import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/features/notices/data/mock/connectivity_probe.dart';
import 'package:notice_101/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/mock/mock_notices_store.dart';

typedef MockDelay = Future<dynamic> Function(Duration delay);
typedef FailureConsumed = void Function();

class MockApiAdapter implements HttpClientAdapter {
  MockApiAdapter({
    required this.store,
    this.connectivityProbe,
    this.debugFlags,
    this.config = const MockApiConfig(),
    MockDelay? delay,
    this.onLoadFailureConsumed,
    this.onSaveFailureConsumed,
  }) : _delay =
           delay ??
           ((duration) async {
             await Future<void>.delayed(duration);
           }),
       _failNextLoad = debugFlags?.failNextLoad ?? false,
       _failNextSave = debugFlags?.failNextSave ?? false;

  final MockNoticesStore store;
  final ConnectivityProbe? connectivityProbe;
  final DebugFlags? debugFlags;
  final MockApiConfig config;
  final MockDelay _delay;
  final FailureConsumed? onLoadFailureConsumed;
  final FailureConsumed? onSaveFailureConsumed;

  bool _failNextLoad;
  bool _failNextSave;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final probe = connectivityProbe ?? DeviceConnectivityProbe();
    if (!await probe.check()) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }

    final path = options.uri.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      await _delay(config.getDelay);
      if (_consumeFailNextLoad()) {
        throw DioException(
          requestOptions: options,
          response: Response<Object?>(
            requestOptions: options,
            statusCode: 500,
            data: <String, dynamic>{'error': 'mock_failure'},
          ),
          type: DioExceptionType.badResponse,
        );
      }

      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      final body = await store.snapshot(unreadOnly: unreadOnly);
      if (debugFlags?.returnEmpty == true) {
        body['notices'] = <Map<String, dynamic>>[];
      }
      return _response(options, 200, body);
    }

    if (method == 'POST' && path.startsWith('/notices/')) {
      await _delay(config.postDelay);
      if (_consumeFailNextSave()) {
        throw DioException(
          requestOptions: options,
          response: Response<Object?>(
            requestOptions: options,
            statusCode: 500,
            data: <String, dynamic>{'error': 'mock_failure'},
          ),
          type: DioExceptionType.badResponse,
        );
      }

      if (path == '/notices/read-all') {
        final updated = await store.markAllRead();
        return _response(options, 200, <String, dynamic>{'updated': updated});
      }

      final segments = path.split('/');
      if (segments.length != 4) {
        return _notFound(options);
      }
      final id = segments[2];
      final action = segments[3];

      if (action == 'read') {
        final success = await store.markRead(id);
        if (!success) {
          return _notFound(options);
        }
        return _response(options, 200, <String, dynamic>{
          'id': id,
          'is_read': true,
        });
      }

      if (action == 'unread') {
        final success = await store.markUnread(id);
        if (!success) {
          return _notFound(options);
        }
        return _response(options, 200, <String, dynamic>{
          'id': id,
          'is_read': false,
        });
      }

      return _notFound(options);
    }

    return _notFound(options);
  }

  bool _consumeFailNextLoad() {
    if (_failNextLoad) {
      _failNextLoad = false;
      onLoadFailureConsumed?.call();
      return true;
    }
    return false;
  }

  bool _consumeFailNextSave() {
    if (_failNextSave) {
      _failNextSave = false;
      onSaveFailureConsumed?.call();
      return true;
    }
    return false;
  }

  ResponseBody _response(
    RequestOptions options,
    int statusCode,
    Map<String, dynamic> body,
  ) => ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );

  ResponseBody _notFound(RequestOptions options) =>
      _response(options, 404, <String, dynamic>{'error': 'not_found'});

  @override
  void close({bool force = false}) {}
}
