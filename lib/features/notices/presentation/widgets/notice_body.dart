import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

class NoticeBody extends StatelessWidget {
  const NoticeBody({super.key, required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final body = context.locale.languageCode == 'bn'
        ? notice.bodyBn
        : notice.bodyEn;

    return Padding(
      key: ValueKey('notice_body_${notice.id}'),
      padding: EdgeInsets.symmetric(horizontal: tokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: tokens.spaceMd),
          Text(body, style: tokens.body.copyWith(color: tokens.ink)),
          if (notice.link != null) ...[
            SizedBox(height: tokens.spaceMd),
            Text(
              context.tr(L10nKeys.noticeAttachment),
              style: tokens.cardMeta.copyWith(color: tokens.primary),
            ),
          ],
        ],
      ),
    );
  }
}
