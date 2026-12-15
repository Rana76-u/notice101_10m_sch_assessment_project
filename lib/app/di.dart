import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/features/notices/data/datasources/notices_local_data_source.dart';
import 'package:notice_101/features/notices/data/repositories/notices_repository_impl.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';

List<Override> createAppOverrides(SharedPreferences preferences) {
  final repository = NoticesRepositoryImpl(
    dio: createMockDio(),
    localDataSource: NoticesLocalDataSource(preferences),
  );
  return <Override>[noticesRepositoryProvider.overrideWithValue(repository)];
}
