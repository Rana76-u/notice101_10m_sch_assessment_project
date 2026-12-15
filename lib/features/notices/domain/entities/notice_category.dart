enum NoticeCategory {
  exams,
  classes,
  general;

  static NoticeCategory fromJson(Object? value) {
    if (value is! String) {
      return NoticeCategory.general;
    }

    return NoticeCategory.values.firstWhere(
      (category) => category.name == value.toLowerCase(),
      orElse: () => NoticeCategory.general,
    );
  }

  static NoticeCategory parse(Object? value) => fromJson(value);
}
