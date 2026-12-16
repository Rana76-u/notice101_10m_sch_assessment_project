import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/presentation/widgets/skeleton_list.dart';

class NoticeBody extends StatefulWidget {
  const NoticeBody({super.key, required this.notice});

  final Notice notice;

  @override
  State<NoticeBody> createState() => _NoticeBodyState();
}

class _NoticeBodyState extends State<NoticeBody> {
  static const _loadingDelay = Duration(milliseconds: 350);
  late final Future<void> _loadBody;

  @override
  void initState() {
    super.initState();
    _loadBody = Future<void>.delayed(_loadingDelay);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final body = context.locale.languageCode == 'bn'
        ? widget.notice.bodyBn
        : widget.notice.bodyEn;

    return FutureBuilder<void>(
      key: ValueKey('notice_body_${widget.notice.id}'),
      future: _loadBody,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState != ConnectionState.done;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: tokens.spaceMd),
            if (isLoading)
              const NoticeBodySkeleton()
            else
              Text(body, style: tokens.body.copyWith(color: tokens.ink)),
            if (!isLoading && widget.notice.link != null) ...[
              SizedBox(height: tokens.spaceMd),
              Text(
                context.tr(L10nKeys.noticeAttachment),
                style: tokens.cardMeta.copyWith(color: tokens.primary),
              ),
            ],
          ],
        );
      },
    );
  }
}
