# Contributing

Thank you for helping. A bug, an idea or a wrong verdict: open an issue. For a bigger change, open an issue first, so
that we agree on it before you write it.

## Before a pull request

```bash
flutter analyze
flutter test test/<the file>_test.dart      # one file at a time is safest
```

Try it on a phone too, with the system's large letters, in Arabic and in English, light and dark.

## Rules

- Talqin is for the Quran: nothing of a game (no such words, icons or animations) near the recitation.
- The text of the Quran is never changed by hand. A mistake in it: open an issue with the surah, the ayah and a source.
- Every text the reader sees is in `lib/l10n/app_ar.arb` (the template) and `app_en.arb`. A new language is one more file.
- The code is wrapped by hand at 120 columns: please do not run `dart format` on whole files.
- Never put a recording, an email or a key in an issue or a commit.
- The tracker is in talqin-api (`packages/tracker_dart`), the same as its other copies: see that repository's
  CONTRIBUTING.md.
- Your contribution is under the licence of this repository (AGPL-3.0).
