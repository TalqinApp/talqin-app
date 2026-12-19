// Talqin's files (the Mushaf pages, books, tafsirs, the reciters' audio: R2 behind Cloudflare): their hosts and
// the key every request to them carries (Cloudflare refuses one without it). None of them is in the code: Talqin's own
// builds are given them, scrambled, with --dart-define-from-file=storage.json (made by tool/hide_storage.py, never in
// git). The scrambling is a fence against copying and casual scraping, not a secret against someone determined.
// The same files are on Hugging Face too ([filesMirror], open to all, with no domain or server of Talqin's to keep up):
// tried when Talqin's own host does not answer, and the only place a build without storage.json takes them from.
import 'dart:convert';

import 'package:flutter/foundation.dart';

const _packed = String.fromEnvironment('TALQIN_STORAGE');

/// The scrambled settings read: base64 of a random mask (61 bytes), then the JSON XORed with it; {} when there are none.
Map<String, String> revealStorage(String packed) {
  if (packed.isEmpty) return const {};
  final b = base64.decode(packed);
  const n = 61;
  return (jsonDecode(utf8.decode([for (var i = n; i < b.length; i++) b[i] ^ b[(i - n) % n]])) as Map).cast<String, String>();
}

final Map<String, String> _storage = revealStorage(_packed);

/// This build knows Talqin's files.
final bool storageOn = _storage.isNotEmpty;

/// Where the Mushaf pages are (https://…, no slash at the end; '' when not known).
final String imagesOrigin = _storage['images'] ?? '';

/// Where the reciters' audio is ('' when not known).
final String audioOrigin = _storage['audio'] ?? '';

final Set<String> _hosts = storageOn ? {Uri.parse(imagesOrigin).host, Uri.parse(audioOrigin).host} : const {};

/// What a request to [address] carries: the key when it is one of Talqin's file hosts, else nothing.
Map<String, String> storageHeaders(Uri address) =>
    _hosts.contains(address.host) ? {_storage['header']!: _storage['key']!} : const {};


/// Talqin's files on Hugging Face, in the same folders as on Talqin's own hosts (the reciters' audio under reciters/):
/// tool/mirror_files.sh puts them there.
const filesMirror = 'https://huggingface.co/datasets/TalqinApp/talqin-files/resolve/main';

/// One kind of Talqin's files: its own host first ([own], '' when this build does not know it), then [mirror]. Once
/// its own host fails, the mirror is asked first for [_rest] (a host gone, a domain not renewed: no waiting on it).
class FileHost {
  final String own, mirror;
  int _ownFailed = 0; // when its own host last failed (ms since 1970)
  static const _rest = Duration(minutes: 10);
  FileHost(this.own, this.mirror);

  /// Where to ask, in order.
  List<String> get bases {
    final resting = DateTime.now().millisecondsSinceEpoch - _ownFailed < _rest.inMilliseconds;
    return [
      if (own.isNotEmpty && !resting) own,
      if (mirror.isNotEmpty) mirror,
      if (own.isNotEmpty && resting) own,
    ];
  }

  /// Where to ask first.
  String get base => bases.firstOrNull ?? '';

  /// [path]'s address at [base].
  String at(String path) => '$base/$path';

  /// [get] of [path] at each base in turn: the first that does not throw (it throws when the answer is not the file:
  /// a status other than 200, or bytes that are not what they should be). [stop]: an error that tries no other.
  Future<T> fetch<T>(String path, Future<T> Function(Uri address) get, {bool Function(Object e)? stop}) async {
    final list = bases;
    for (var i = 0;; i++) {
      try {
        return await get(Uri.parse('${list[i]}/$path'));
      } on Object catch (e) {
        if (i == list.length - 1 || (stop?.call(e) ?? false)) rethrow;
        debugPrint('files: ${list[i]} failed ($e), next ${list[i + 1]}');
        failed(list[i]);
      }
    }
  }

  /// [base] did not answer (a picture shown from its address): its own host rests.
  void failed(String base) {
    if (base == own) _ownFailed = DateTime.now().millisecondsSinceEpoch;
  }
}

/// The Mushaf pages, books and tafsirs.
final FileHost imageFiles = FileHost(imagesOrigin, filesMirror);

/// The reciters' audio.
final FileHost audioFiles = FileHost(audioOrigin, '$filesMirror/reciters');

/// Whether [bytes] begin with [magic] (a file of that kind, not a page in its place).
bool beginsWith(List<int> bytes, List<int> magic) {
  if (bytes.length < magic.length) return false;
  for (var i = 0; i < magic.length; i++) {
    if (bytes[i] != magic[i]) return false;
  }
  return true;
}

/// A WebP picture's first bytes ('RIFF', then 'WEBP' at 8).
bool isWebp(List<int> b) => beginsWith(b, const [0x52, 0x49, 0x46, 0x46]) && b.length > 12 && b[8] == 0x57 && b[9] == 0x45;

/// An MP3 file's first bytes: its tags ('ID3') or a frame.
bool isMp3(List<int> b) => beginsWith(b, const [0x49, 0x44, 0x33]) || (b.length > 1 && b[0] == 0xFF && b[1] & 0xE0 == 0xE0);
