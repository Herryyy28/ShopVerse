import 'dart:io';
import 'package:xml/xml.dart';

void main() {
  final file = File('android/app/src/main/AndroidManifest.xml');
  try {
    final str = file.readAsStringSync();
    print('Length of string: ${str.length}');
    final document = XmlDocument.parse(str);
    print('Parsed!');
    var found = false;
    for (var e in document.findAllElements('meta-data')) {
      final name = e.getAttribute('android:name');
      final val = e.getAttribute('android:value');
      print('Found meta-data: $name = $val');
      if (name == 'flutterEmbedding') found = true;
    }
    if (!found) {
      print('flutterEmbedding meta-data NOT found!');
    }
  } catch (e, st) {
    print('Error: $e');
    print(st);
  }
}
