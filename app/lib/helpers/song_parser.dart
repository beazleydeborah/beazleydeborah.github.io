import 'dart:convert';

import '../models/song.dart';

Song parseSong(String fileText, String assetPath) {
  fileText = fileText.replaceAll('�', '');
  fileText = fileText.replaceAll('@', '');

  final lines = LineSplitter().convert(fileText);

  // Extract book and song number from the asset path.
  final normalizedPath = assetPath.replaceAll('\\', '/');
  final filename = normalizedPath.split('/').last;

  final bookPrefix = filename.substring(0, 3);
  final songNumber = filename.substring(3, 6);

  final song = Song(
    title: '',
    bookPrefix: bookPrefix,
    songNumber: songNumber,
    lyrics: [''],
    chords: [''],
    fullText: [],
  );

  if (fileText.contains('title:')) {
    for (final line in lines) {
      if (line.startsWith('title:')) {
        song.title = line.substring(6);
      }
    }
  } else if (lines.isNotEmpty) {
    song.title = lines.first;
  }

  final contentLines = List<String>.from(lines);

  if (!fileText.contains('title:') && contentLines.isNotEmpty) {
    contentLines.removeAt(0);
  }

  for (final line in contentLines) {
    if (line.startsWith('title:')) {
      continue;
    } else if (line.startsWith('order:')) {
      final orderText = line.substring(6).replaceAll(';', ',');

      song.order = orderText
          .split(',')
          .map((value) => int.tryParse(value.trim()))
          .whereType<int>()
          .toList();
    } else if (line.startsWith('topic:')) {
      song.topic = line.substring(6);
    } else if (line.startsWith('language:')) {
      song.language = line.substring(9);
    } else if (line.startsWith('subtitle:')) {
      song.subTitle = line.substring(9);
    } else if (line.startsWith('audio:')) {
      song.audio = line.substring(6);
    } else if (line.startsWith('chords:')) {
      song.chordNames = line.substring(7);
    } else if (line.contains('=') || line.isEmpty) {
      song.lyrics.add(line);
      song.chords.add(line);
    } else if (line.contains('%')) {
      song.chords.add(line);
    } else {
      song.lyrics.add(line);

      if (song.lyrics.length > song.chords.length) {
        song.chords.add('%');
      }
    }
  }

  if (!fileText.contains('%')) {
    song.chords = [' '];
  }

  if (song.chords.isNotEmpty && song.chords.last.contains('=')) {
    song.chords.removeLast();
  }

  if (song.lyrics.isNotEmpty && song.lyrics.last.contains('=')) {
    song.lyrics.removeLast();
  }

  if (song.lyrics.length >= 2) {
    song.lyrics.removeAt(0);
    song.lyrics.removeAt(0);
  }

  if (song.chords.isNotEmpty) {
    song.chords.removeAt(0);
  }

  final separatorIndex = fileText.indexOf('=');

  if (separatorIndex >= 0) {
    final fullTextString = fileText.substring(separatorIndex);
    song.fullText = LineSplitter().convert(fullTextString);
  }

  return song;
}
