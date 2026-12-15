import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';

class DebugSheet extends ConsumerWidget {
  const DebugSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(debugFlagsProvider);
    final tokens = context.tokens;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(tokens.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(L10nKeys.debugTitle),
              style: tokens.stateTitle.copyWith(color: tokens.ink),
            ),
            SizedBox(height: tokens.spaceSm),
            Text(
              context.tr(L10nKeys.debugHint),
              style: tokens.stateBody.copyWith(color: tokens.muted),
            ),
            SwitchListTile(
              key: const ValueKey('debug_fail_next_load'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr(L10nKeys.debugFailNextLoad)),
              value: flags.failNextLoad,
              onChanged: (value) =>
                  ref.read(debugFlagsProvider.notifier).setFailNextLoad(value),
            ),
            SwitchListTile(
              key: const ValueKey('debug_fail_next_save'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr(L10nKeys.debugFailNextSave)),
              value: flags.failNextSave,
              onChanged: (value) =>
                  ref.read(debugFlagsProvider.notifier).setFailNextSave(value),
            ),
            SwitchListTile(
              key: const ValueKey('debug_return_empty'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr(L10nKeys.debugReturnEmpty)),
              value: flags.returnEmpty,
              onChanged: (value) =>
                  ref.read(debugFlagsProvider.notifier).setReturnEmpty(value),
            ),
            SizedBox(height: tokens.spaceSm),
            Text(
              context.tr(L10nKeys.debugLanguage),
              style: tokens.cardMeta.copyWith(color: tokens.ink),
            ),
            Row(
              children: [
                TextButton(
                  key: const ValueKey('debug_language_en'),
                  onPressed: () => context.setLocale(const Locale('en')),
                  child: Text(context.tr(L10nKeys.debugLanguageEn)),
                ),
                TextButton(
                  key: const ValueKey('debug_language_bn'),
                  onPressed: () => context.setLocale(const Locale('bn')),
                  child: Text(context.tr(L10nKeys.debugLanguageBn)),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const ValueKey('debug_close'),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.tr(L10nKeys.debugClose)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
