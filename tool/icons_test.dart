// The app icon from the Talqin mark (the same drawing as the app's logo), as pictures for tool/make_icons.sh:
// assets/brand/icon_1024.png (iPhone: emerald to the edges), icon_round_1024.png (older Androids: a rounded tile) and
// icon_mark_432.png (Android's adaptive icon: the white mark alone, in its safe middle; its background is a
// gradient drawable).
// Run:  flutter test tool/icons_test.dart && tool/make_icons.sh
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talqin/ui/theme.dart';
import 'package:talqin/ui/widgets/common.dart';

const _gradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Palette.emerald500, Palette.emerald700, Palette.emerald900],
  stops: [0, 0.55, 1],
);

void main() {
  testWidgets('app icon pictures', (tester) async {
    Directory('assets/brand').createSync(recursive: true);
    Future<void> save(String name, double size, Widget child) async {
      final key = GlobalKey();
      tester.view.physicalSize = Size(size, size);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(Center(child: RepaintBoundary(key: key, child: SizedBox.square(dimension: size, child: child))));
      await tester.runAsync(() async {
        final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await ro.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('assets/brand/$name').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    Widget mark(double size) => Center(child: Transform.translate(offset: Offset(size * 0.02, size * 0.04), child: TalqinMark(size: size, color: Colors.white)));
    await save('icon_1024.png', 1024, DecoratedBox(decoration: const BoxDecoration(gradient: _gradient), child: mark(560)));
    await save(
        'icon_round_1024.png',
        1024,
        Padding(
          padding: const EdgeInsets.all(40),
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: _gradient, borderRadius: BorderRadius.circular(230)),
            child: mark(520),
          ),
        ));
    await save('icon_mark_432.png', 432, mark(196)); // 108 dp at 4x: the mark within the 66 dp safe circle
    addTearDown(tester.view.reset);
  });
}
