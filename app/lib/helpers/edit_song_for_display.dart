import '../models/settings.dart';
import '../models/song.dart';

List<String> editForDisplay(Song song, Settings currentSettings) {
  final List<String> lyrics = song.lyrics;
  final List<String> chords = song.chords;

  // Divide the song into sections.
  final List<List<int>> sections = [];
  List<int> currentSection = [];

  for (int i = 0; i < lyrics.length; i++) {
    if (lyrics[i].contains('=')) {
      if (currentSection.isNotEmpty) {
        sections.add(currentSection);
        currentSection = [];
      }
    } else {
      currentSection.add(i);
    }
  }

  if (currentSection.isNotEmpty) {
    sections.add(currentSection);
  }

  // Determine the section display order.
  final List<int> displayOrder = song.order != null
      ? song.order!
      : List.generate(sections.length, (index) => index + 1);

  final List<String> fullText = [];

  for (int sectionNumber in displayOrder) {
    if (sectionNumber < 1 || sectionNumber > sections.length) {
      continue;
    }

    final section = sections[sectionNumber - 1];

    for (int index in section) {
      if (currentSettings.chords) {
        if (index < chords.length) {
          final chordLine = chords[index].replaceAll('%', '').trimRight();

          if (chordLine.trim().isNotEmpty) {
            fullText.add(chordLine);
          }
        }
      }

      fullText.add(lyrics[index]);
    }

    // Separate repeated sections.
    fullText.add(' ');
  }

  // Remove the final unnecessary blank line.
  if (fullText.isNotEmpty && fullText.last == ' ') {
    fullText.removeLast();
  }

  return fullText;
}

List<String> cleanList(List<String> list) {
  return list.map((element) {
    if (element == "=") {
      return " ";
    }

    return element.replaceAll("%", " ");
  }).toList();
}
