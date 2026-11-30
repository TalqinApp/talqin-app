// Where the shared recordings' parts wait to be sent (recordings.dart): files on a phone, the browser's own storage on
// the web (recording_parts_web.dart): both kept across restarts, until the server has them.
import 'dart:typed_data';

abstract class RecordingParts {
  Future<void> put(String who, String id, Uint8List wav, String meta);

  /// The parts ready to send, oldest first.
  Future<List<String>> ids(String who);

  /// A part's description (JSON) and audio (WAV).
  Future<(String, Uint8List)> get(String who, String id);

  Future<void> drop(String who, String id);

  Future<void> clear(String who);

  /// At most [bytes] waiting: the oldest go.
  Future<void> trim(String who, int bytes);
}
