// Talqin's files (the Mushaf pages and the streaming model, the reciters' audio: R2 behind Cloudflare): their hosts and
// the key every request to them carries (Cloudflare refuses one without it). None of them is in the code: Talqin's own
// builds are given them, scrambled, with --dart-define-from-file=storage.json (made by tool/hide_storage.py, never in
// git). A build without them works all the same: the model comes from the API, the font Mushaf needs no pages, and the
// reciters' audio is not available (or from --dart-define=TALQIN_AUDIO). The scrambling is a fence against copying and
// casual scraping, not a secret against someone determined.
import 'dart:convert';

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

/// Where the Mushaf pages and the streaming model are (https://…, no slash at the end; '' when not known).
final String imagesOrigin = _storage['images'] ?? '';

/// Where the reciters' audio is ('' when not known).
final String audioOrigin = _storage['audio'] ?? '';

final Set<String> _hosts = storageOn ? {Uri.parse(imagesOrigin).host, Uri.parse(audioOrigin).host} : const {};

/// What a request to [address] carries: the key when it is one of Talqin's file hosts, else nothing.
Map<String, String> storageHeaders(Uri address) =>
    _hosts.contains(address.host) ? {_storage['header']!: _storage['key']!} : const {};

/// [address] with its key (none for another host), for a URL.
Map<String, String> storageHeadersOf(String address) => storageHeaders(Uri.parse(address));

/// A model file's address (model.json): `storage:<path>` is under [imagesOrigin], or the API's copy of this [version]
/// when this build does not know Talqin's files; any other address as it is.
String storageAddress(String address, String version) {
  if (!address.startsWith('storage:')) return address;
  if (!storageOn) return '/v1/files/stream/$version/${address.split('/').last}';
  return '$imagesOrigin/${address.substring('storage:'.length)}';
}
