import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';

enum StateViewVariant { empty, caughtUp, error }

class StateView extends StatelessWidget {
  const StateView({super.key, required this.variant, this.onRetry});

  final StateViewVariant variant;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isError = variant == StateViewVariant.error;
    final isCaughtUp = variant == StateViewVariant.caughtUp;
    final titleKey = isError
        ? L10nKeys.errorTitle
        : isCaughtUp
        ? L10nKeys.caughtUpTitle
        : L10nKeys.emptyTitle;
    final bodyKey = isError
        ? L10nKeys.errorBody
        : isCaughtUp
        ? L10nKeys.caughtUpBody
        : L10nKeys.emptyBody;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: tokens.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              key: const ValueKey('state_circle'),
              width: tokens.stateCircleSize,
              height: tokens.stateCircleSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isError ? tokens.errorTint : tokens.tile,
                shape: BoxShape.circle,
              ),
              child: isError
                  ? Icon(
                      Icons.warning_amber_rounded,
                      size: 44,
                      color: tokens.muted,
                    )
                  : ExcludeSemantics(
                      child: Text(
                        isCaughtUp ? '✅' : '📢',
                        style: TextStyle(fontSize: tokens.emojiStateSize),
                      ),
                    ),
            ),
            SizedBox(height: tokens.spaceMd),
            Text(
              context.tr(titleKey),
              textAlign: TextAlign.center,
              style: tokens.stateTitle.copyWith(color: tokens.ink),
            ),
            SizedBox(height: tokens.spaceMd),
            Text(
              context.tr(bodyKey),
              textAlign: TextAlign.center,
              style: tokens.stateBody.copyWith(color: tokens.muted),
            ),
            if (isError) ...[
              SizedBox(height: tokens.spaceMd),
              Semantics(
                button: true,
                child: Material(
                  color: tokens.primary,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const ValueKey('state_retry'),
                    onTap: onRetry,
                    customBorder: const StadiumBorder(),
                    splashColor: tokens.tint,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 103,
                        minHeight: 40,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens.chipPadding,
                          vertical: 8,
                        ),
                        child: Text(
                          context.tr(L10nKeys.errorRetry),
                          textAlign: TextAlign.center,
                          style: tokens.button.copyWith(
                            color: tokens.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
