import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/widgets/filter_chips.dart';
import 'package:notice_101/features/notices/presentation/widgets/debug_sheet.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_body.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_header.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_feedback_listener.dart';
import 'package:notice_101/features/notices/presentation/widgets/skeleton_list.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  final _swipedIdsAwaitingUndo = <String>{};

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(noticesControllerProvider);
    final unreadCount = ref.watch(unreadCountProvider);
    final filter = ref.watch(noticeFilterControllerProvider);
    final data = controllerState.value;
    final visibleNotices = ref.watch(visibleNoticesProvider);
    final expandedId = ref.watch(expandedNoticeControllerProvider);
    final showDataControls =
        data != null && data.notices.isNotEmpty && !controllerState.hasError;
    final showLoading = data == null && controllerState.isLoading;
    final showError =
        data == null && controllerState.hasError && !controllerState.isLoading;
    final showEmpty =
        data != null &&
        data.notices.isEmpty &&
        !controllerState.isLoading &&
        !controllerState.hasError;
    final showCaughtUp =
        data != null &&
        filter == NoticeFilter.unread &&
        visibleNotices.isEmpty &&
        data.notices.isNotEmpty &&
        !controllerState.isLoading &&
        !controllerState.hasError;
    final showCategoryEmpty =
        data != null &&
        (filter == NoticeFilter.exams || filter == NoticeFilter.classes) &&
        visibleNotices.isEmpty &&
        data.notices.isNotEmpty &&
        !controllerState.isLoading &&
        !controllerState.hasError;
    final showStateView =
        !showLoading &&
        (showError || showEmpty || showCaughtUp || showCategoryEmpty);

    return NoticesFeedbackListener(
      child: Scaffold(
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
                    showMarkAllRead: showDataControls && !showLoading,
                    onTitleLongPress: () {
                      showModalBottomSheet<void>(
                        context: context,
                        builder: (_) => const DebugSheet(),
                      );
                    },
                    onMarkAllRead: () {
                      ref
                          .read(noticesControllerProvider.notifier)
                          .markAllRead();
                    },
                  ),
                ),
                if (showLoading) ...[
                  SizedBox(height: context.tokens.spaceMd),
                  const SkeletonList(),
                ] else if (showDataControls) ...[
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
                  SizedBox(height: context.tokens.spaceMd),
                ],
                if (showStateView)
                  Expanded(
                    child: StateView(
                      variant: showError
                          ? StateViewVariant.error
                          : showCaughtUp
                          ? StateViewVariant.caughtUp
                          : StateViewVariant.empty,
                      onRetry: showError
                          ? () => ref
                                .read(noticesControllerProvider.notifier)
                                .reload()
                          : null,
                    ),
                  )
                else if (data != null)
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => ref
                          .read(noticesControllerProvider.notifier)
                          .refresh(),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: visibleNotices.length,
                        itemBuilder: (context, index) {
                          final notice = visibleNotices[index];
                          final isExpanded = expandedId == notice.id;
                          final item = _NoticeListItem(
                            notice: notice,
                            serverTime: data.serverTime,
                            serverUtcOffset: data.serverUtcOffset,
                            isExpanded: isExpanded,
                            onTap: () => _toggleNotice(ref, notice, expandedId),
                          );
                          return Padding(
                            key: ValueKey('notice_list_item_${notice.id}'),
                            padding: EdgeInsets.only(
                              bottom: context.tokens.spaceMd,
                            ),
                            child: _swipedIdsAwaitingUndo.contains(notice.id)
                                ? item
                                : Dismissible(
                                    key: ValueKey(
                                      'dismiss_notice_${notice.id}',
                                    ),
                                    direction: notice.isRead
                                        ? DismissDirection.endToStart
                                        : DismissDirection.startToEnd,
                                    background: notice.isRead
                                        ? const SizedBox.shrink()
                                        : const _SwipeBackground(
                                            labelKey: L10nKeys.swipeMarkRead,
                                            alignment: Alignment(-1, 0),
                                          ),
                                    secondaryBackground: notice.isRead
                                        ? const _SwipeBackground(
                                            labelKey: L10nKeys.swipeMarkUnread,
                                            alignment: Alignment(1, 0),
                                          )
                                        : const SizedBox.shrink(),
                                    onDismissed: (_) {
                                      setState(
                                        () => _swipedIdsAwaitingUndo.add(
                                          notice.id,
                                        ),
                                      );
                                      final controller = ref.read(
                                        noticesControllerProvider.notifier,
                                      );
                                      if (notice.isRead) {
                                        controller.markUnread(notice.id);
                                      } else {
                                        controller.markRead(notice.id);
                                      }

                                      final messenger = ScaffoldMessenger.of(
                                        context,
                                      );
                                      messenger.hideCurrentSnackBar();
                                      final snackbar = messenger.showSnackBar(
                                        SnackBar(
                                          duration: const Duration(seconds: 6),
                                          content: Text(
                                            context.tr(
                                              notice.isRead
                                                  ? L10nKeys.swipeMarkUnread
                                                  : L10nKeys.swipeMarkRead,
                                            ),
                                          ),
                                          action: SnackBarAction(
                                            label: context.tr(
                                              L10nKeys.snackbarUndo,
                                            ),
                                            onPressed: () {
                                              _restoreSwipeGesture(notice.id);
                                              if (notice.isRead) {
                                                controller.markRead(
                                                  notice.id,
                                                  allowPending: true,
                                                );
                                              } else {
                                                controller.markUnread(
                                                  notice.id,
                                                  allowPending: true,
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                      );
                                      snackbar.closed.then((_) {
                                        _restoreSwipeGesture(notice.id);
                                      });
                                    },
                                    child: item,
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _restoreSwipeGesture(String id) {
    if (!mounted || !_swipedIdsAwaitingUndo.contains(id)) {
      return;
    }
    setState(() => _swipedIdsAwaitingUndo.remove(id));
  }

  void _toggleNotice(WidgetRef ref, Notice notice, String? expandedId) {
    final expandedController = ref.read(
      expandedNoticeControllerProvider.notifier,
    );
    if (expandedId == notice.id) {
      expandedController.setExpandedId(null);
      return;
    }

    expandedController.setExpandedId(notice.id);
    if (!notice.isRead) {
      ref.read(noticesControllerProvider.notifier).markRead(notice.id);
    }
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.labelKey, required this.alignment});

  final String labelKey;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: tokens.spaceLg),
      decoration: BoxDecoration(
        color: tokens.primary,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
      ),
      child: Text(
        context.tr(labelKey),
        style: tokens.cardTitle.copyWith(color: tokens.surface),
      ),
    );
  }
}

class _NoticeListItem extends StatelessWidget {
  const _NoticeListItem({
    required this.notice,
    required this.serverTime,
    required this.serverUtcOffset,
    required this.isExpanded,
    required this.onTap,
  });

  final Notice notice;
  final DateTime serverTime;
  final Duration serverUtcOffset;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoticeCard(
          notice: notice,
          serverTime: serverTime,
          serverUtcOffset: serverUtcOffset,
          isExpanded: isExpanded,
          onTap: onTap,
        ),
        AnimatedSize(
          duration: duration,
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: isExpanded
              ? AnimatedOpacity(
                  duration: duration,
                  opacity: 1,
                  child: NoticeBody(notice: notice),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
