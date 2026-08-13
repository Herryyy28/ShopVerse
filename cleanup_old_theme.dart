import 'dart:io';

void main() {
  final filesToDelete = [
    'lib/utils/app_colors.dart',
    'lib/utils/app_theme.dart',
    'lib/utils/app_spacing.dart',
    'lib/utils/app_animations.dart',
  ];

  for (final path in filesToDelete) {
    final file = File(path);
    if (file.existsSync()) {
      file.deleteSync();
      print('Deleted: $path');
    }
  }
}
