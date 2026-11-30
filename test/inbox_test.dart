// The notifications (inbox.dart): told once, new ones since the account was first seen here, levels only once the
// account's copy came, hidden one by one or all (with undo), each account's own, kept on the phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talqin/data/account.dart';
import 'package:talqin/data/challenges.dart';
import 'package:talqin/data/inbox.dart';
import 'package:talqin/data/settings.dart';

void main() {
  late Settings settings;
  late Inbox inbox;
  final day1 = DateTime(2026, 12, 1, 10);
  int ms(DateTime d) => d.millisecondsSinceEpoch;
  List<String> ids() => [for (final n in inbox.notices) n.id];

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    settings = await Settings.load();
    inbox = Inbox(settings)..uid = 'a';
  });

  test('the old badges an account brings are not told; new ones once', () {
    final old = ms(day1.subtract(const Duration(days: 3)));
    inbox.achievements('a', {'first_lesson': old}, 2, settled: true, now: day1);
    expect(ids(), isEmpty);
    // earned later the same day (a lesson's badge has only its day: its midnight)
    final later = day1.add(const Duration(hours: 2));
    final badges = {'first_lesson': old, 'ch:first': ms(later), 'streak_7': ms(DateTime(2026, 12, 1))};
    inbox.achievements('a', badges, 2, settled: true, now: later);
    expect(ids(), unorderedEquals(['badge:ch:first', 'badge:streak_7']));
    expect(inbox.unread, 2);
    inbox.achievements('a', badges, 2, settled: true, now: later);
    expect(inbox.notices.length, 2, reason: 'told once');
  });

  test('levels: noted once the account is settled, then each level above told', () {
    inbox.achievements('a', {}, 1, settled: false, now: day1); // a new phone: the account's copy not there yet
    inbox.achievements('a', {}, 4, settled: true, now: day1); // ...it came: level 4 is where they are
    expect(ids(), isEmpty);
    inbox.achievements('a', {}, 4, settled: true, now: day1);
    inbox.achievements('a', {}, 5, settled: true, now: day1);
    expect(ids(), ['level:5']);
    inbox.achievements('a', {}, 7, settled: true, now: day1.add(const Duration(minutes: 1))); // two at once: the one reached
    expect(ids(), ['level:7', 'level:5']);
  });

  test('read when the page is seen; hidden one by one or all, and back with undo; never told again', () {
    inbox.achievements('a', {}, 1, settled: true, now: day1);
    final t = day1.add(const Duration(minutes: 5));
    inbox.achievements('a', {'ch:first': ms(t), 'ch:allGames': ms(t)}, 1, settled: true, now: t);
    expect(inbox.unread, 2);
    inbox.markRead();
    expect(inbox.unread, 0);
    final first = inbox.notices.firstWhere((n) => n.value == 'ch:first');
    inbox.hide(first);
    expect(ids(), ['badge:ch:allGames']);
    inbox.restore([first]);
    expect(ids(), unorderedEquals(['badge:ch:first', 'badge:ch:allGames']));
    final gone = inbox.hideAll();
    expect(ids(), isEmpty);
    expect(gone.length, 2);
    inbox.achievements('a', {'ch:first': ms(t), 'ch:allGames': ms(t)}, 1, settled: true, now: t);
    expect(ids(), isEmpty, reason: 'a hidden notice is not told again');
    inbox.restore(gone);
    expect(inbox.notices.length, 2);
  });

  test('a newer version: told once with its store page; gone once the app has it', () {
    inbox.release('1.5.0', '1.4.0', link: 'https://store/talqin', now: day1);
    inbox.release('1.5.0', '1.4.0', link: 'https://store/talqin', now: day1);
    expect(ids(), ['update:1.5.0']);
    expect(inbox.notices.single.link, 'https://store/talqin');
    expect(inbox.notices.single.uid, isNull, reason: "this phone's, whoever is signed in");
    inbox.release(null, '1.5.0'); // updated
    expect(ids(), isEmpty);
  });

  test("each account's notices; the plan's end once a day; an account deleted forgets its own", () {
    inbox.planEnds('a', 'pro', '2026-12-03', now: day1);
    inbox.planEnds('a', 'pro', '2026-12-03', now: day1);
    inbox.release('9.0.0', '1.0.0', now: day1);
    expect(ids(), unorderedEquals(['planEnds:pro|2026-12-03', 'update:9.0.0']));
    inbox.uid = 'b';
    expect(ids(), ['update:9.0.0']);
    inbox.uid = null;
    expect(ids(), ['update:9.0.0']);
    inbox.uid = 'a';
    inbox.forget('a');
    expect(ids(), ['update:9.0.0']);
    inbox.planEnds('a', 'pro', '2026-12-03', now: day1); // a new account with that id: its own again
    expect(ids(), contains('planEnds:pro|2026-12-03'));
  });

  test('seen on the page: the bell\'s number goes; each stands out until it is opened (kept so)', () {
    inbox.achievements('a', {}, 3, settled: true, now: day1);
    inbox.achievements('a', {'ch:first': ms(day1), 'streak_7': ms(day1)}, 4, settled: true, now: day1);
    expect((inbox.unread, inbox.notices.where((n) => n.opened).length), (3, 0));
    inbox.markRead(); // the page seen
    expect((inbox.unread, inbox.notices.where((n) => n.opened).length), (0, 0), reason: 'still standing out');
    final badge = inbox.notices.firstWhere((n) => n.id == 'badge:ch:first');
    inbox.open(badge); // tapped
    expect([for (final n in inbox.notices) if (n.opened) n.id], ['badge:ch:first']);
    final again = Inbox(settings)..uid = 'a';
    expect([for (final n in again.notices) if (n.opened) n.id], ['badge:ch:first'], reason: 'kept on the phone');
    // kept by an older version (no "opened" then): one seen stands out no more, one not seen yet still does
    settings.inbox = '{"notices": [{"k": "badge", "v": "streak_7", "u": "a", "at": 1, "read": true}, '
        '{"k": "level", "v": "4", "u": "a", "at": 2}]}';
    final old = Inbox(settings)..uid = 'a';
    expect([for (final n in old.notices) (n.id, n.read, n.opened)], [('level:4', false, false), ('badge:streak_7', true, true)]);
  });

  test('kept on the phone: read again as left', () {
    inbox.achievements('a', {}, 3, settled: true, now: day1);
    inbox.achievements('a', {'ch:first': ms(day1)}, 4, settled: true, now: day1);
    inbox.markRead();
    inbox.hide(inbox.notices.firstWhere((n) => n.kind == NoticeKind.level));
    final again = Inbox(settings)..uid = 'a';
    expect([for (final n in again.notices) (n.id, n.read)], [('badge:ch:first', true)]);
    again.achievements('a', {'ch:first': ms(day1)}, 4, settled: true, now: day1);
    expect(again.notices.length, 1, reason: 'the level noted and the badge told, as before');
    again.achievements('a', {'ch:first': ms(day1)}, 5, settled: true, now: day1.add(const Duration(hours: 1)));
    expect(again.notices.first.id, 'level:5');
  });

  test("the challenges' points: each game's, kept, and the larger of two phones'", () async {
    final account = Account.off()..debugProfile = ('Reader', 'r@example.com');
    final c = Challenges(settings, account);
    c.played(Game.nextAyah, 100); // 3 stars: 5 + 6
    c.played(Game.nextAyah, 10); // none: 5
    expect(c.points, challengePoints(100) + challengePoints(10));
    expect(c.points, 16);
    expect(Challenges(settings, account).points, 16);
    final other = {...c.toDoc(), 'totals': {'right': 0, 'asked': 0, 'similar': 0, 'points': 40}};
    expect((mergeChallengeDocs(c.toDoc(), other)['totals'] as Map)['points'], 40);
  });
}
