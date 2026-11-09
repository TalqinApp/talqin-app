// Reminders inside the app, for what the reader left undone: signing in (a guest's progress is kept on this phone
// only), and, signed in, the question about sharing their recitations when they said "not now" (never when they
// turned sharing off themselves, or shared before). Gentle: only once the reader recited again since the last time,
// and further apart each time. Signing in: first 2 days after the app was first opened (after 2 recitations), then
// 3, 7, 15, 30 and 60 days after each reminder, then no more. Sharing: the "not now" counts as the first time, so 3
// days after it, then 7, 15, 30 and 60. From the second time on, the reader can ask for no more. When they show (one
// at a time, on the dashboard) is nudge_sheet.dart's.
import 'settings.dart';

enum NudgeKind { signIn, share }

class Nudges {
  final Settings settings;
  const Nudges(this.settings);

  static const firstAfter = Duration(days: 2);
  static const gapsDays = [3, 7, 15, 30, 60];
  static const firstRecitations = 2; // the first one waits until the reader recited this many times

  static String _key(NudgeKind kind, String? uid) => kind == NudgeKind.signIn ? 'signIn' : 'share:$uid';

  /// Recitations on this install (followed on the phone or by the server), guests' too.
  int get recited => settings.followedOnDevice + settings.followedOnServer;

  /// Whether a reminder of [kind] (for account [uid]: the share question) is due at [now].
  bool due(NudgeKind kind, {String? uid, required DateTime now}) {
    final k = _key(kind, uid);
    if (settings.nudgesOff(k)) return false;
    final n = settings.nudgesOf(k);
    if (n > gapsDays.length) return false; // asked enough
    final last = settings.nudgedAt(k);
    if (n == 0 || last == null) {
      return now.difference(settings.firstOpened) >= firstAfter && recited >= firstRecitations;
    }
    return now.difference(last) >= Duration(days: gapsDays[n - 1]) && recited > settings.nudgeRecitedOf(k);
  }

  /// One was shown (or the question itself was answered "not now"): the next one waits from now.
  void shown(NudgeKind kind, {String? uid, required DateTime now}) => settings.setNudged(_key(kind, uid), now, recited);

  /// The reader asked for no more.
  void stop(NudgeKind kind, {String? uid}) => settings.setNudgesOff(_key(kind, uid));

  /// The reader was reminded (or asked) before: the next reminder offers "no more".
  bool seenBefore(NudgeKind kind, {String? uid}) => settings.nudgesOf(_key(kind, uid)) > 0;
}
