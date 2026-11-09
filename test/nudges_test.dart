// The reminders to sign in and to answer the share question (lib/data/nudges.dart): none in the first days nor
// before the reader recited, further apart each time and only after they recited again, no more after the last one
// or when they asked; the share question's "not now" counts as the first time (turning sharing off is not a "not
// now": recordings_test.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/nudges.dart';
import 'package:talqin/data/settings.dart';

void main() {
  late Settings settings;
  late Nudges n;
  late DateTime t0;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    settings = await Settings.load();
    n = Nudges(settings);
    t0 = settings.firstOpened;
  });

  void recite([int times = 1]) {
    for (var i = 0; i < times; i++) {
      settings.countFollowed('device');
    }
  }

  DateTime day(num d) => t0.add(Duration(minutes: (d * 24 * 60).round()));

  test('signing in: not in the first days, nor before two recitations', () {
    expect(n.due(NudgeKind.signIn, now: day(5)), isFalse); // nothing recited
    recite();
    expect(n.due(NudgeKind.signIn, now: day(5)), isFalse); // once only
    recite();
    expect(n.due(NudgeKind.signIn, now: day(1.9)), isFalse); // too soon
    expect(n.due(NudgeKind.signIn, now: day(2)), isTrue);
  });

  test('further apart each time, only after reciting again, and no more after the last one', () {
    recite(2);
    var at = day(2);
    expect(n.due(NudgeKind.signIn, now: at), isTrue);
    expect(n.seenBefore(NudgeKind.signIn), isFalse);
    n.shown(NudgeKind.signIn, now: at);
    expect(n.seenBefore(NudgeKind.signIn), isTrue);
    for (final gap in Nudges.gapsDays) {
      final next = at.add(Duration(days: gap));
      expect(n.due(NudgeKind.signIn, now: next), isFalse, reason: 'nothing recited since'); // the reader did not come back
      recite();
      expect(n.due(NudgeKind.signIn, now: next.subtract(const Duration(hours: 1))), isFalse, reason: 'gap $gap');
      expect(n.due(NudgeKind.signIn, now: next), isTrue, reason: 'gap $gap');
      n.shown(NudgeKind.signIn, now: next);
      at = next;
    }
    recite();
    expect(n.due(NudgeKind.signIn, now: at.add(const Duration(days: 400))), isFalse); // asked enough
  });

  test('no more when the reader asked', () {
    recite(2);
    n.shown(NudgeKind.signIn, now: day(2));
    recite();
    expect(n.due(NudgeKind.signIn, now: day(5)), isTrue);
    n.stop(NudgeKind.signIn);
    expect(n.due(NudgeKind.signIn, now: day(50)), isFalse);
  });

  test("the share question's not now counts as the first time, for its own account", () {
    recite(5);
    n.shown(NudgeKind.share, uid: 'a', now: day(10)); // "not now" when signing in
    expect(n.due(NudgeKind.share, uid: 'a', now: day(12)), isFalse);
    expect(n.due(NudgeKind.share, uid: 'a', now: day(13)), isFalse, reason: 'nothing recited since');
    recite();
    expect(n.due(NudgeKind.share, uid: 'a', now: day(13)), isTrue);
    expect(n.seenBefore(NudgeKind.share, uid: 'a'), isTrue); // so the reminder offers "no more"
    expect(n.due(NudgeKind.share, uid: 'b', now: day(13)), isTrue); // another account: asked by itself
  });
}
