// The website's pages the app links to, opened in the phone's browser.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const privacyPage = 'https://talqin.app/terms'; // the privacy policy, with the terms of use
const supportUrl = 'https://talqin.app/support'; // ways to help Talqin, giving too
const supportPlain = 'talqin.app/support'; // ...as it is written for the reader
const storePage = 'https://play.google.com/store/apps/details?id=app.talqin.mobile'; // the app on Google Play
const maarifahShop = 'https://tajweedquran-store.com'; // the Dar Al-Maarifah tajweed Mushaf, printed
const shathiliSource = 'https://github.com/neon-x-hub/mushaf-shathili'; // the Shathili Mushaf's scans, and where from
const kfqcSource = 'https://github.com/quran-ws/quran-svg'; // the King Fahd Complex's Warsh pages (mushafs/warsh/kfqc)
const warsh6236Source = 'https://github.com/QuranHub/quran-pages-images'; // the Warsh 6236 Mushaf's pages (ayat/warsh)

/// A build for Google Play: its store allows no link to a page that asks for money (--dart-define=TALQIN_PLAY=true).
const playBuild = bool.fromEnvironment('TALQIN_PLAY');

/// Opens [address] in the browser (https only: an address from a server never opens anything else on the phone);
/// when there is none, shows the address to copy.
Future<void> openLink(BuildContext context, String address) async {
  var ok = false;
  try {
    final uri = Uri.parse(address);
    if (uri.scheme == 'https') ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object catch (e) {
    debugPrint('link: $e');
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: SelectableText(address, textDirection: TextDirection.ltr)));
  }
}
