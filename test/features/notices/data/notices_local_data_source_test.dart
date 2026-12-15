import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/datasources/notices_local_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('set and get persist one read override', () async {
    final prefs = await SharedPreferences.getInstance();
    final source = NoticesLocalDataSource(prefs);

    await source.set('n_001', true);

    expect(await source.get('n_001'), true);
  });

  test('setAll updates several ids', () async {
    final prefs = await SharedPreferences.getInstance();
    final source = NoticesLocalDataSource(prefs);

    await source.setAll(<String>{'n_001', 'n_002'});

    expect(await source.getAll(), <String, bool>{'n_001': true, 'n_002': true});
  });

  test('a fresh data source sees stored overrides', () async {
    final firstPrefs = await SharedPreferences.getInstance();
    final first = NoticesLocalDataSource(firstPrefs);
    await first.set('n_003', false);

    final secondPrefs = await SharedPreferences.getInstance();
    final second = NoticesLocalDataSource(secondPrefs);

    expect(await second.get('n_003'), false);
  });

  test('corrupt JSON returns an empty override map', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      NoticesLocalDataSource.storageKey: '{not valid json',
    });
    final prefs = await SharedPreferences.getInstance();
    final source = NoticesLocalDataSource(prefs);

    expect(await source.getOverrides(), isEmpty);
  });

  test('setAll accepts a map of explicit overrides', () async {
    final prefs = await SharedPreferences.getInstance();
    final source = NoticesLocalDataSource(prefs);

    await source.setAll(<String, bool>{'n_001': true, 'n_002': false});

    expect(await source.getAll(), <String, bool>{
      'n_001': true,
      'n_002': false,
    });
  });
}
