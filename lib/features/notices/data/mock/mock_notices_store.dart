import 'dart:convert';

import 'package:flutter/services.dart';

class MockNoticesStore {
  MockNoticesStore({
    this.assetBundle,
    this.assetPath = 'assets/mock/notices.json',
    this.initialNotices,
    this.initialServerTime = '2026-12-09T14:00:00+06:00',
  });

  final AssetBundle? assetBundle;
  final String assetPath;
  final List<Map<String, dynamic>>? initialNotices;
  final String initialServerTime;

  String _serverTime = '2026-12-09T14:00:00+06:00';
  List<Map<String, dynamic>> _notices = const <Map<String, dynamic>>[];
  final Map<String, bool> _readFlags = <String, bool>{};
  bool _initialized = false;

  Future<List<Map<String, dynamic>>> seedNotices() async {
    var notices = const <Map<String, dynamic>>[];
    // MOCK API RESPONSE — comment out the next line to exercise the Empty state.
    notices = await _loadFromAsset();
    return notices;
  }

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    final seededNotices = initialNotices;
    if (seededNotices != null) {
      _serverTime = initialServerTime;
      _notices = seededNotices
          .map((notice) => Map<String, dynamic>.from(notice))
          .toList(growable: false);
    } else {
      _notices = await seedNotices();
    }

    _readFlags
      ..clear()
      ..addEntries(
        _notices.map((notice) {
          final id = notice['id'] as String;
          final isRead = notice['is_read'] == true;
          return MapEntry(id, isRead);
        }),
      );
    _initialized = true;
  }

  Future<Map<String, dynamic>> snapshot({bool unreadOnly = false}) async {
    await initialize();
    final notices = _notices
        .map((notice) {
          final copy = Map<String, dynamic>.from(notice);
          final id = copy['id'] as String;
          copy['is_read'] = _readFlags[id] ?? copy['is_read'] == true;
          return copy;
        })
        .where((notice) => !unreadOnly || notice['is_read'] == false)
        .toList(growable: false);

    return <String, dynamic>{'server_time': _serverTime, 'notices': notices};
  }

  Future<bool> markRead(String id) async {
    await initialize();
    if (!_readFlags.containsKey(id)) {
      return false;
    }
    _readFlags[id] = true;
    return true;
  }

  Future<int> markAllRead() async {
    await initialize();
    var updated = 0;
    for (final id in _readFlags.keys.toList(growable: false)) {
      if (_readFlags[id] != true) {
        _readFlags[id] = true;
        updated++;
      }
    }
    return updated;
  }

  Future<bool> markUnread(String id) async {
    await initialize();
    if (!_readFlags.containsKey(id)) {
      return false;
    }
    _readFlags[id] = false;
    return true;
  }

  Future<List<Map<String, dynamic>>> _loadFromAsset() async {
    final bundle = assetBundle ?? rootBundle;
    final source = await bundle.loadString(assetPath);
    final json = jsonDecode(source);
    if (json is! Map) {
      return const <Map<String, dynamic>>[];
    }
    _serverTime = json['server_time'] is String
        ? json['server_time'] as String
        : initialServerTime;
    final rawNotices = json['notices'];
    if (rawNotices is! List) {
      return const <Map<String, dynamic>>[];
    }
    return rawNotices
        .whereType<Map>()
        .map((notice) => Map<String, dynamic>.from(notice))
        .toList(growable: false);
  }
}
