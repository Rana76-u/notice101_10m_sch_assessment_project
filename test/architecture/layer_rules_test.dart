import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('presentation files do not import the data layer', () {
    final libDirectory = Directory('lib');
    final violations = <String>[];

    for (final entity in libDirectory.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) {
        continue;
      }

      final normalizedPath = entity.path.replaceAll('\\', '/');
      if (!normalizedPath.contains('/presentation/')) {
        continue;
      }

      for (final line in entity.readAsLinesSync()) {
        if (!line.trimLeft().startsWith('import ')) {
          continue;
        }
        if (line.contains('/data/') ||
            line.contains('/features/') && line.contains('/data')) {
          violations.add('${entity.path}: $line');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Screens and other presentation files must not import data; '
          'violations:\n${violations.join('\n')}',
    );
  });
}
