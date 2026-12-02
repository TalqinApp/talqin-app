// The app turned sideways by itself in a browser that can neither turn the screen nor go full screen (an iPhone's):
// laid out as on a screen on its side, the edges kept clear turned with it; left alone when off, or when the window is
// already on its side.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/platform/fullscreen.dart' show canFullscreen;
import 'package:talqin/ui/rotation.dart';

void main() {
  Future<MediaQueryData> seen(WidgetTester tester, {required bool on, required Size window}) async {
    late MediaQueryData inside;
    await tester.pumpWidget(MediaQuery(
      data: MediaQueryData(size: window, padding: const EdgeInsets.only(top: 47, bottom: 34)),
      child: AppTurned(
        on: on,
        builder: (media) => Builder(builder: (context) {
          inside = MediaQuery.of(context);
          return const SizedBox.expand();
        }),
      ),
    ));
    return inside;
  }

  testWidgets('turned: on its side, the notch and the home bar at its sides', (tester) async {
    final m = await seen(tester, on: true, window: const Size(390, 844));
    expect(find.byType(RotatedBox), findsOneWidget);
    expect(m.size, const Size(844, 390));
    expect(m.orientation, Orientation.landscape);
    expect(m.padding, const EdgeInsets.fromLTRB(47, 0, 34, 0));
  });

  testWidgets('off, or a window already on its side: as it is', (tester) async {
    expect((await seen(tester, on: false, window: const Size(390, 844))).size, const Size(390, 844));
    expect(find.byType(RotatedBox), findsNothing);
    expect((await seen(tester, on: true, window: const Size(844, 390))).size, const Size(844, 390));
    expect(find.byType(RotatedBox), findsNothing);
  });

  test('a phone has no browser full screen (its button turns the screen)', () => expect(canFullscreen, isFalse));
}
