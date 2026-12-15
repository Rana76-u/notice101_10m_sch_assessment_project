import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';

void main() {
  group('NoticeCategory', () {
    test('parses known categories case-insensitively', () {
      expect(NoticeCategory.fromJson('exams'), NoticeCategory.exams);
      expect(NoticeCategory.fromJson('CLASSES'), NoticeCategory.classes);
      expect(NoticeCategory.fromJson('general'), NoticeCategory.general);
    });

    test('maps unknown and missing values to general', () {
      expect(NoticeCategory.fromJson('unknown'), NoticeCategory.general);
      expect(NoticeCategory.fromJson(null), NoticeCategory.general);
      expect(NoticeCategory.parse('another-category'), NoticeCategory.general);
    });
  });
}
