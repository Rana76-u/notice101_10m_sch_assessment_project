import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/notice_tokens.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/widgets/filter_chips.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_header.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controllerState = ref.watch(noticesControllerProvider);
    final unreadCount = ref.watch(unreadCountProvider);
    final filter = ref.watch(noticeFilterControllerProvider);
    final data = controllerState.value;
    final showDataControls = data != null && data.notices.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: context.tokens.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(top: context.tokens.spaceMd),
                child: NoticesHeader(
                  unreadCount: unreadCount,
                  showMarkAllRead: showDataControls,
                  onMarkAllRead: () {
                    ref.read(noticesControllerProvider.notifier).markAllRead();
                  },
                ),
              ),
              if (showDataControls) ...[
                SizedBox(height: context.tokens.spaceMd),
                FilterChips(
                  selected: filter,
                  unreadCount: unreadCount,
                  onSelected: (next) {
                    ref
                        .read(noticeFilterControllerProvider.notifier)
                        .select(next);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
