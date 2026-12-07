import '../models/song.dart';
import 'song_parser.dart';

Song indextoSong(String fileText, String indexString) {
  return parseSong(fileText, indexString);
}
