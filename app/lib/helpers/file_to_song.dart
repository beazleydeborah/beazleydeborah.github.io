import '../models/song.dart';
import 'song_parser.dart';

Song fileToSong(String fileText, Song oldSongValue) {
  final song = parseSong(
    fileText,
    'assets/${oldSongValue.bookPrefix}/'
    '${oldSongValue.bookPrefix}${oldSongValue.songNumber}.txt',
  );

  return song;
}
