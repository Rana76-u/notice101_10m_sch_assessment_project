import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/relative_time.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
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
    final tokens = context.tokens;
    final meta = _relativeTimeMeta(context);
    final category = _categoryLabel(context, notice.category);
    final title = context.locale.languageCode == 'bn'
        ? notice.titleBn
        : notice.titleEn;

    final semanticsLabel = notice.isRead
        ? context.tr(L10nKeys.readPrefix)
        : context.tr(L10nKeys.unreadPrefix);

    return Semantics(
      key: ValueKey('notice_card_${notice.id}'),
      container: true,
      button: true,
      expanded: isExpanded,
      label: '$semanticsLabel, $title, $meta, $category',
      hint: context.tr(
        isExpanded ? L10nKeys.collapseHint : L10nKeys.expandHint,
      ),
      child: Material(
        color: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          side: BorderSide(color: tokens.border, width: tokens.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: tokens.tint,
          highlightColor: tokens.tint,
          child: Opacity(
            key: ValueKey('notice_card_opacity_${notice.id}'),
            opacity: notice.isRead && !isExpanded ? tokens.readOpacity : 1,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spaceLg,
                vertical: 12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: tokens.tileSize,
                    height: tokens.tileSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tokens.tile,
                      borderRadius: BorderRadius.circular(tokens.tileRadius),
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        _categoryEmoji(notice.category),
                        style: TextStyle(
                          fontSize: tokens.emojiTileSize,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.spaceLg),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: tokens.cardTitle.copyWith(
                            color: tokens.ink,
                            fontWeight: notice.isRead
                                ? FontWeight.w400
                                : FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: tokens.spaceXs),
                        Text(
                          '$meta · $category',
                          style: tokens.cardMeta.copyWith(color: tokens.muted),
                        ),
                      ],
                    ),
                  ),
                  if (!notice.isRead) ...[
                    SizedBox(width: tokens.spaceLg),
                    Text(
                      context.tr(L10nKeys.noticeNewLabel),
                      style: tokens.newLabel.copyWith(color: tokens.primary),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _relativeTimeMeta(BuildContext context) {
    final bucket = RelativeTime.bucket(
      notice.publishedAt,
      serverTime,
      serverUtcOffset,
    );
    final locale = context.locale.toLanguageTag();

    return switch (bucket) {
      JustNow() => context.tr(L10nKeys.timeJustNow),
      MinutesAgo(:final minutes) => context.tr(
        L10nKeys.timeMinutesAgo,
        args: [NumberFormat.decimalPattern(locale).format(minutes)],
      ),
      HoursAgo(:final hours) => context.tr(
        L10nKeys.timeHoursAgo,
        args: [NumberFormat.decimalPattern(locale).format(hours)],
      ),
      Yesterday() => context.tr(L10nKeys.timeYesterday),
      Weekday(:final date) => DateFormat.E(locale).format(date),
      Date(:final date) => DateFormat('d MMM', locale).format(date),
    };
  }

  String _categoryLabel(BuildContext context, NoticeCategory category) {
    return switch (category) {
      NoticeCategory.exams => context.tr(L10nKeys.categoryExams),
      NoticeCategory.classes => context.tr(L10nKeys.categoryClasses),
      NoticeCategory.general => context.tr(L10nKeys.categoryGeneral),
    };
  }

  String _categoryEmoji(NoticeCategory category) {
    return switch (category) {
      NoticeCategory.exams => '📢',
      NoticeCategory.classes => '🎥',
      NoticeCategory.general => '📄',
    };
  }
}
