import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('English and Bangla translation keys have the same structure', () {
    final english =
        jsonDecode(File('assets/translations/en.json').readAsStringSync())
            as Map<String, dynamic>;
    final bangla =
        jsonDecode(File('assets/translations/bn.json').readAsStringSync())
            as Map<String, dynamic>;

    expect(_flattenKeys(bangla), _flattenKeys(english));
  });

  test('English and Bangla notice titles are defined', () {
    final english =
        jsonDecode(File('assets/translations/en.json').readAsStringSync())
            as Map<String, dynamic>;
    final bangla =
        jsonDecode(File('assets/translations/bn.json').readAsStringSync())
            as Map<String, dynamic>;

    expect((english['notices'] as Map<String, dynamic>)['title'], 'Notices');
    expect((bangla['notices'] as Map<String, dynamic>)['title'], 'বিজ্ঞপ্তি');
  });

  test('presentation files contain no string literals in Text widgets', () {
    final presentationDirectory = Directory('lib/features');
    final violations = <String>[];
    final textPattern = RegExp(r'Text\s*\(');

    for (final entity in presentationDirectory.listSync(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is! File || !entity.path.endsWith('.dart')) {
        continue;
      }
      final normalizedPath = entity.path.replaceAll('\\', '/');
      if (!normalizedPath.contains('/presentation/')) {
        continue;
      }
      final lines = entity.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        if (_hasTextLiteral(lines[index], textPattern)) {
          violations.add('${entity.path}:${index + 1}: ${lines[index].trim()}');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Presentation widgets must use l10n keys; violations:\n'
          '${violations.join('\n')}',
    );
  });
}

Set<String> _flattenKeys(Map<String, dynamic> value, [String prefix = '']) {
  final keys = <String>{};
  for (final entry in value.entries) {
    final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
    if (entry.value is Map<String, dynamic>) {
      keys.addAll(_flattenKeys(entry.value as Map<String, dynamic>, key));
    } else {
      keys.add(key);
    }
  }
  return keys;
}

bool _hasTextLiteral(String line, RegExp textPattern) {
  for (final match in textPattern.allMatches(line)) {
    var remainder = line.substring(match.end).trimLeft();
    if (remainder.startsWith('const ')) {
      remainder = remainder.substring('const '.length).trimLeft();
    }
    if (remainder.startsWith("'") || remainder.startsWith('"')) {
      return true;
    }
  }
  return false;
}
