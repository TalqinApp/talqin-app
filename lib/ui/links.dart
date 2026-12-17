// The website's pages the app links to, opened in the phone's browser.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const privacyPage = 'https://talqin.app/terms'; // the privacy policy, with the terms of use
const supportUrl = 'https://talqin.app/support'; // ways to help Talqin, giving too
const supportPlain = 'talqin.app/support'; // ...as it is written for the reader
const storePage = 'https://play.google.com/store/apps/details?id=app.talqin.mobile'; // the app on Google Play
const maarifahShop = 'https://tajweedquran-store.com'; // the Dar Al-Maarifah tajweed Mushaf, printed
const shathiliSource = 'https://github.com/neon-x-hub/mushaf-shathili'; // the Shathili Mushaf's scans, and where from
// the books of the learn part, read where they are published
const nujumBook = 'https://archive.org/details/ahmed_0410'; // al-Nujum al-Tawali', the 1904 printing, scanned
const beginnersBook = 'https://ketabonline.com/ar/books/17781'; // tajweed for beginners, Warsh
const asbahaniBook = 'https://ketabonline.com/ar/books/2638'; // al-Qawl al-Asdaq, with the Asbahaniyyah poem
const durarBook = 'https://archive.org/details/drr_lwame3'; // al-Durar al-Lawami', edited and vowelled
const warshPoemBook = 'https://archive.org/details/20251221_20251221_2249'; // Fath al-Mu'ti, on al-Mutawalli's poem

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
