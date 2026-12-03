import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

Future<String> loadIndexSong(String location) async {
  try {
    return await rootBundle.loadString(location, cache: false);
  } on Exception catch (_) {
    try {
      final byteData = await rootBundle.load(location);
      return utf8.decode(byteData.buffer.asUint8List(), allowMalformed: true);
    } catch (e) {
      print('Failed to load $location: $e');
      return '';
    }
  }
}
