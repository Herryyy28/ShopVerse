import 'dart:io';

void main() {
  final libDir = Directory('lib');
  if (libDir.existsSync()) {
    _processDirectory(libDir);
  }
}

void _processDirectory(Directory dir) {
  for (var entity in dir.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      final content = entity.readAsStringSync();
      if (content.contains('package:shopverse/utils/app_')) {
        final newContent = content.replaceAll(
          'package:shopverse/utils/app_', 
          'package:shopverse/core/theme/app_',
        );
        entity.writeAsStringSync(newContent);
        print('Updated: ${entity.path}');
      }
    }
  }
}
