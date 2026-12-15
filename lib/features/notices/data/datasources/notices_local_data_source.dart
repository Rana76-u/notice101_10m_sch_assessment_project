import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class NoticesLocalDataSource {
  NoticesLocalDataSource([this.preferences]);

  static const String storageKey = 'notice101.read_overrides.v1';
  static const String key = storageKey;

  final SharedPreferences? preferences;

  Future<bool?> get(String id) async {
    final overrides = await getOverrides();
    return overrides[id];
  }

  Future<Map<String, bool>> getOverrides() async {
    final prefs = await _getPreferences();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return <String, bool>{};
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return <String, bool>{};
      }

      final overrides = <String, bool>{};
      for (final entry in decoded.entries) {
        if (entry.key is String && entry.value is bool) {
          overrides[entry.key as String] = entry.value as bool;
        }
      }
      return overrides;
    } catch (_) {
      return <String, bool>{};
    }
  }

  Future<Map<String, bool>> getAll() => getOverrides();

  Future<void> set(String id, bool isRead) async {
    final overrides = await getOverrides();
    overrides[id] = isRead;
    await _write(overrides);
  }

  Future<void> setAll(Object ids, [bool isRead = true]) async {
    final overrides = await getOverrides();
    if (ids is Map) {
      for (final entry in ids.entries) {
        if (entry.key is String && entry.value is bool) {
          overrides[entry.key as String] = entry.value as bool;
        }
      }
    } else if (ids is Iterable) {
      for (final id in ids) {
        if (id is String) {
          overrides[id] = isRead;
        }
      }
    }
    await _write(overrides);
  }

  Future<void> clear() async {
    final prefs = await _getPreferences();
    await prefs.remove(storageKey);
  }

  Future<void> _write(Map<String, bool> overrides) async {
    final prefs = await _getPreferences();
    await prefs.setString(storageKey, jsonEncode(overrides));
  }

  Future<SharedPreferences> _getPreferences() async =>
      preferences ?? await SharedPreferences.getInstance();
}
