import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';

class NoticesFeedbackListener extends ConsumerStatefulWidget {
  const NoticesFeedbackListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NoticesFeedbackListener> createState() =>
      _NoticesFeedbackListenerState();
}

class _NoticesFeedbackListenerState
    extends ConsumerState<NoticesFeedbackListener> {
  late final ProviderSubscription<NoticesEffect?> _effectSubscription;

  @override
  void initState() {
    super.initState();
    _effectSubscription = ref.listenManual(noticesEffectsProvider, (
      previous,
      next,
    ) {
      if (next == null) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        _showFeedback(next);
        ref.read(noticesEffectsProvider.notifier).clear();
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _effectSubscription.close();
    super.dispose();
  }

  void _showFeedback(NoticesEffect effect) {
    final tokens = context.tokens;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }

    final String messageKey;
    final VoidCallback onRetry;
    switch (effect) {
      case SaveFailed(:final kind, :final ids):
        messageKey = switch (kind) {
          SaveFailureKind.single => L10nKeys.snackbarMarkReadFailed,
          SaveFailureKind.unread => L10nKeys.snackbarMarkUnreadFailed,
          SaveFailureKind.all => L10nKeys.snackbarMarkAllFailed,
        };
        onRetry = () {
          final controller = ref.read(noticesControllerProvider.notifier);
          switch (kind) {
            case SaveFailureKind.single:
              controller.markRead(ids.first);
            case SaveFailureKind.unread:
              controller.markUnread(ids.first);
            case SaveFailureKind.all:
              controller.markAllRead();
          }
        };
      case RefreshFailed():
        messageKey = L10nKeys.snackbarRefreshFailed;
        onRetry = () {
          ref.read(noticesControllerProvider.notifier).refresh();
        };
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            left: tokens.spaceLg,
            right: tokens.spaceLg,
            bottom: 12 + MediaQuery.paddingOf(context).bottom,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.snackbarRadius),
          ),
          backgroundColor: tokens.snackbarBg,
          duration: const Duration(seconds: 6),
          content: Text(
            context.tr(messageKey),
            style: tokens.snackbarMessage.copyWith(color: tokens.snackbarText),
          ),
          action: SnackBarAction(
            label: context.tr(L10nKeys.snackbarRetry),
            textColor: tokens.snackbarAction,
            onPressed: onRetry,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
