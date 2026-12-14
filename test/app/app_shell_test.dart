import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/app/router.dart';
import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/theme_data.dart';

void main() {
  test('router has exactly one root route', () {
    final router = createAppRouter();
    addTearDown(router.dispose);

    expect(router.configuration.routes, hasLength(1));
  });

  test('light and dark ThemeData are available to the shell', () {
    expect(noticeLightTheme().brightness, Brightness.light);
    expect(noticeDarkTheme().brightness, Brightness.dark);
  });

  test('Riverpod debug flags are mutable and isolate failure switches', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(debugFlagsProvider.notifier);
    notifier.setFailNextLoad(true);
    notifier.setFailNextSave(true);
    notifier.setReturnEmpty(true);

    expect(container.read(debugFlagsProvider).failNextLoad, isTrue);
    expect(container.read(debugFlagsProvider).failNextSave, isTrue);
    expect(container.read(debugFlagsProvider).returnEmpty, isTrue);

    notifier.clearAfterFailureLoad();
    notifier.clearAfterFailureSave();

    expect(container.read(debugFlagsProvider).failNextLoad, isFalse);
    expect(container.read(debugFlagsProvider).failNextSave, isFalse);
  });

  test('l10n key constants cover the Notices title', () {
    expect(L10nKeys.noticesTitle, 'notices.title');
  });
}
