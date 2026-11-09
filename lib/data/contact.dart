// A message to the Talqin team (a question, a problem, an idea): the same form as the website's contact page, to the
// same place (backend.talqin.app, Django's contact messages, read and answered by email in the dashboard). Like the
// website's, it needs Cloudflare's check (Turnstile) that a person sends it: contact_screen.dart shows it.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'settings.dart' show appVersion;

const contactUrl = String.fromEnvironment('TALQIN_CONTACT', defaultValue: 'https://backend.talqin.app/api/auth/contact/');

/// The website's Turnstile widget (its key is public: it is in the website's pages too). It accepts talqin.app, so the
/// check in the app is shown as from there.
const turnstileKey = String.fromEnvironment('TALQIN_TURNSTILE', defaultValue: '0x4AAAAAADdZ5Nx5WN6p5lMw');
const turnstileHost = 'https://talqin.app/';

/// The website's contact page: the browser build sends from there (the backend takes messages from talqin.app only).
const contactPage = 'https://talqin.app/contact';

enum ContactKind {
  question('Question', 'medium'),
  problem('Problem', 'high'),
  idea('Suggestion', 'low');

  final String tag; // in the subject, for the team (in English, whatever the reader's language)
  final String priority; // the dashboard's
  const ContactKind(this.tag, this.priority);
}

/// Sends a message: null when it was received, else what went wrong (the server's own words, in [lang], or '' when
/// it could not be reached).
Future<String?> sendContact({
  required ContactKind kind,
  required String name,
  required String email,
  required String message,
  required String captcha,
  required String lang,
  http.Client? client,
}) async {
  final text = message.trim();
  final firstLine = text.split('\n').first.trim();
  final short = firstLine.length > 80 ? '${firstLine.substring(0, 80)}…' : firstLine;
  final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
  final c = client ?? http.Client();
  try {
    final res = await c
        .post(
          Uri.parse(contactUrl),
          headers: {'Content-Type': 'application/json', 'Accept-Language': lang},
          body: jsonEncode({
            'full_name': name.trim(),
            'email': email.trim(),
            'subject': '[App/${kind.tag}] $short',
            // which app sent it: helps with a problem
            'message': '$text\n\n— Talqin $appVersion ($platform, $lang)',
            'priority': kind.priority,
            'cf_turnstile_token': captcha,
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 200 && res.statusCode < 300) return null;
    try {
      final d = jsonDecode(utf8.decode(res.bodyBytes));
      if (d is Map && d['detail'] is String) return d['detail'] as String;
    } on Object {
      // not JSON: said below
    }
    return 'HTTP ${res.statusCode}';
  } on Object catch (e) {
    debugPrint('contact: $e');
    return '';
  } finally {
    if (client == null) c.close();
  }
}
