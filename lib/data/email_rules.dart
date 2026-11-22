// Who may make an account with an email and a password: an address at a known email provider (no throwaway
// addresses), asked of the server (talqin-api core/email_rules.py: GET /v1/email-domains), else the same list kept
// here; and a password not too easy. The server checks the provider again, with the email confirmed, before it keeps
// anything for the account.
import 'package:flutter/foundation.dart';

import 'api.dart';

/// The server's list when this app was made (core/email_rules.py DEFAULT).
const builtInEmailDomains = {
  'gmail.com', 'googlemail.com', //
  'outlook.com', 'outlook.fr', 'outlook.de', 'outlook.es', 'outlook.it', 'outlook.sa', 'hotmail.com', 'hotmail.fr',
  'hotmail.co.uk', 'hotmail.de', 'hotmail.es', 'hotmail.it', 'hotmail.be', 'live.com', 'live.fr', 'live.co.uk',
  'live.be', 'live.nl', 'msn.com', //
  'yahoo.com', 'yahoo.fr', 'yahoo.co.uk', 'yahoo.de', 'yahoo.es', 'yahoo.it', 'yahoo.ca', 'ymail.com',
  'rocketmail.com', //
  'icloud.com', 'me.com', 'mac.com', //
  'proton.me', 'protonmail.com', 'pm.me', //
  'aol.com', 'zoho.com', 'zohomail.com', 'fastmail.com', //
  'gmx.com', 'gmx.net', 'gmx.de', 'gmx.fr', 'gmx.at', 'gmx.ch', 'web.de', 't-online.de', 'freenet.de', //
  'orange.fr', 'wanadoo.fr', 'free.fr', 'sfr.fr', 'laposte.net', 'neuf.fr', 'bbox.fr', //
  'libero.it', 'virgilio.it', //
  'yandex.com', 'yandex.ru', 'ya.ru', 'mail.ru', 'bk.ru', 'inbox.ru', 'list.ru',
};

/// The shortest password taken (with a letter and a digit in it).
const minPassword = 8;

final _address = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
final _letter = RegExp(r'\p{L}', unicode: true);
final _digit = RegExp(r'\d');

/// What is wrong with an address for a new account: null (nothing), 'format' (not an address), 'provider' (not a
/// known provider's).
String? emailProblem(String email, Set<String> domains) {
  final e = email.trim();
  if (!_address.hasMatch(e)) return 'format';
  return domains.contains(e.substring(e.lastIndexOf('@') + 1).toLowerCase()) ? null : 'provider';
}

/// What is wrong with a new password: null (nothing), 'short', 'simple' (no letter, or no digit).
String? passwordProblem(String password) {
  if (password.length < minPassword) return 'short';
  return _letter.hasMatch(password) && _digit.hasMatch(password) ? null : 'simple';
}

Set<String>? _fromServer;

/// The providers taken: the server's (asked once), else the app's own list.
Future<Set<String>> emailDomains(Api api) async {
  if (_fromServer != null) return _fromServer!;
  try {
    final d = (await api.getJson('/v1/email-domains').timeout(const Duration(seconds: 8))) as Map<String, dynamic>;
    final list = {for (final x in d['domains'] as List) (x as String).toLowerCase()};
    if (list.isNotEmpty) _fromServer = list;
  } on Object catch (e) {
    debugPrint('email domains: $e');
  }
  return _fromServer ?? builtInEmailDomains;
}
