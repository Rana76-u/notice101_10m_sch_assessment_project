import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/features/notices/data/datasources/notices_local_data_source.dart';
import 'package:notice_101/features/notices/data/repositories/notices_repository_impl.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw StateError('Override sharedPreferencesProvider in app/di.dart.'),
);

List<Override> createAppOverrides(SharedPreferences preferences) {
  return <Override>[
    sharedPreferencesProvider.overrideWithValue(preferences),
    noticesRepositoryProvider.overrideWith((ref) {
      final flags = ref.watch(debugFlagsProvider);
      final localDataSource = NoticesLocalDataSource(preferences);
      return NoticesRepositoryImpl(
        dio: createMockDio(
          debugFlags: flags,
          onLoadFailureConsumed: () =>
              ref.read(debugFlagsProvider.notifier).clearAfterFailureLoad(),
          onSaveFailureConsumed: () =>
              ref.read(debugFlagsProvider.notifier).clearAfterFailureSave(),
        ),
        localDataSource: localDataSource,
      );
    }),
  ];
}
