import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';

class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toLanguageTag();
    final count = NumberFormat.decimalPattern(locale).format(unreadCount);

    return Semantics(
      container: true,
      label: context.tr(L10nKeys.filtersLabel),
      child: Wrap(
        spacing: context.tokens.spaceSm,
        runSpacing: context.tokens.spaceSm,
        children: [
          _FilterChip(
            label: context.tr(L10nKeys.filterAll),
            filter: NoticeFilter.all,
            selected: selected,
            unreadCount: null,
            onSelected: onSelected,
          ),
          _FilterChip(
            label: context.tr(L10nKeys.filterUnread),
            filter: NoticeFilter.unread,
            selected: selected,
            unreadCount: unreadCount,
            countLabel: unreadCount > 0
                ? context.tr(L10nKeys.unreadCount, args: [count])
                : null,
            onSelected: onSelected,
          ),
          _FilterChip(
            label: context.tr(L10nKeys.filterExams),
            filter: NoticeFilter.exams,
            selected: selected,
            unreadCount: null,
            onSelected: onSelected,
          ),
          _FilterChip(
            label: context.tr(L10nKeys.filterClasses),
            filter: NoticeFilter.classes,
            selected: selected,
            unreadCount: null,
            onSelected: onSelected,
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.filter,
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
    this.countLabel,
  });

  final String label;
  final NoticeFilter filter;
  final NoticeFilter selected;
  final int? unreadCount;
  final String? countLabel;
  final ValueChanged<NoticeFilter> onSelected;

  bool get isSelected => filter == selected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final background = isSelected ? tokens.primary : Colors.transparent;
    final foreground = isSelected ? tokens.onPrimary : tokens.muted;

    return Semantics(
      key: ValueKey('filter_${filter.name}'),
      button: true,
      selected: isSelected,
      label: countLabel == null ? label : '$label, $countLabel',
      child: SizedBox(
        height: tokens.headerRowHeight,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: (tokens.headerRowHeight - tokens.chipHeight) / 2,
          ),
          child: Material(
            color: background,
            shape: StadiumBorder(
              side: isSelected
                  ? BorderSide.none
                  : BorderSide(color: tokens.muted, width: tokens.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onSelected(filter),
              customBorder: const StadiumBorder(),
              splashColor: tokens.tint,
              child: SizedBox(
                height: tokens.chipHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: tokens.chipPadding),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: tokens.chipLabel.copyWith(color: foreground),
                      ),
                      if (unreadCount != null && unreadCount! > 0) ...[
                        SizedBox(width: tokens.spaceXs + tokens.spaceXs),
                        Container(
                          constraints: const BoxConstraints(
                            minWidth: 22,
                            minHeight: 22,
                          ),
                          alignment: Alignment.center,
                          padding: EdgeInsets.symmetric(
                            horizontal: tokens.spaceXs,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? tokens.onPrimary
                                : tokens.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            NumberFormat.decimalPattern(
                              Localizations.localeOf(context).toLanguageTag(),
                            ).format(unreadCount),
                            style: tokens.badge.copyWith(
                              color: isSelected
                                  ? tokens.primary
                                  : tokens.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
