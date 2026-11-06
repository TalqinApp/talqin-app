// The website's pages the app links to, opened in the phone's browser.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const privacyPage = 'https://talqin.app/terms'; // the privacy policy, with the terms of use

/// Opens [address] in the browser; when there is none, shows the address to copy.
Future<void> openLink(BuildContext context, String address) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(address), mode: LaunchMode.externalApplication);
  } on Object catch (e) {
    debugPrint('link: $e');
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: SelectableText(address, textDirection: TextDirection.ltr)));
  }
}
