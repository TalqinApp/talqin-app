// Talqin's files (the Mushaf pages and the streaming model, the reciters' audio: R2 behind Cloudflare): their hosts,
// written scrambled in the app (storage_hidden.dart, made by tool/hide_storage.py) so a search of its text finds none,
// and the key every request to them carries: Cloudflare refuses a request without it (a link copied into a browser, a
// script). A fence against copying and casual scraping, not a secret against someone determined.
import 'dart:convert';

import 'storage_hidden.dart';

String _reveal(List<int> s) =>
    utf8.decode([for (var i = 0; i < s.length; i++) s[i] ^ storageMask[i % storageMask.length]]);

/// Where the Mushaf pages and the streaming model are (https://…, no slash at the end).
final String imagesOrigin = _reveal(hiddenImages);

/// Where the reciters' audio is.
final String audioOrigin = _reveal(hiddenAudio);

final String _header = _reveal(hiddenHeader);
final String _key = _reveal(hiddenKey);
final Set<String> _hosts = {Uri.parse(imagesOrigin).host, Uri.parse(audioOrigin).host};

/// What a request to [address] carries: the key when it is one of Talqin's file hosts, else nothing.
Map<String, String> storageHeaders(Uri address) => _hosts.contains(address.host) ? {_header: _key} : const {};

/// [address] with its key (none for another host), for a URL.
Map<String, String> storageHeadersOf(String address) => storageHeaders(Uri.parse(address));

/// A file's address in the app's own files (model.json): `storage:<path>` is under [imagesOrigin], as it is not
/// written there in clear; any other address as it is.
String storageAddress(String address) =>
    address.startsWith('storage:') ? '$imagesOrigin/${address.substring('storage:'.length)}' : address;
