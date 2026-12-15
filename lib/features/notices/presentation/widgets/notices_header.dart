import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';

class NoticesHeader extends StatelessWidget {
  const NoticesHeader({
    super.key,
    required this.unreadCount,
    required this.onMarkAllRead,
    this.onTitleLongPress,
    this.showMarkAllRead = true,
  });

  final int unreadCount;
  final VoidCallback onMarkAllRead;
  final VoidCallback? onTitleLongPress;
  final bool showMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final disabled = unreadCount == 0;

    return SizedBox(
      height: tokens.headerRowHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: onTitleLongPress,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  context.tr(L10nKeys.noticesTitle),
                  style: tokens.screenTitle.copyWith(color: tokens.ink),
                ),
              ),
            ),
          ),
          if (showMarkAllRead)
            Opacity(
              opacity: disabled ? tokens.readOpacity : 1,
              child: Semantics(
                button: true,
                enabled: !disabled,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: disabled ? null : onMarkAllRead,
                    borderRadius: BorderRadius.circular(tokens.headerRowHeight),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: tokens.headerRowHeight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(left: tokens.spaceMd),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            context.tr(L10nKeys.markAllRead),
                            style: tokens.headerAction.copyWith(
                              color: tokens.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
