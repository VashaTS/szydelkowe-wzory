import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:szydelkowe_wzory/main.dart';

const c = kCanvasCenter;
const g = 40.0;

void main() {
  group('canPlaceAtCircleCenter', () {
    test('only the magic ring may sit at the centre', () {
      expect(canPlaceAtCircleCenter('magic-ring'), isTrue);
      expect(canPlaceAtCircleCenter('dc'), isFalse);
      expect(canPlaceAtCircleCenter('chain'), isFalse);
      expect(canPlaceAtCircleCenter('slip-stitch'), isFalse);
      expect(canPlaceAtCircleCenter(null), isFalse);
    });
  });

  group('snapChartPoint circular', () {
    test('magic ring near the centre snaps to the exact centre', () {
      final p = snapChartPoint(
        p: c + const Offset(8, -6),
        circle: true,
        snap: true,
        gridSize: 30,
        roundStepPx: g,
        allowCenter: true,
      );
      expect(p, c);
    });

    test('magic ring exactly at the centre stays at the centre', () {
      final p = snapChartPoint(
        p: c,
        circle: true,
        snap: true,
        gridSize: 30,
        roundStepPx: g,
        allowCenter: true,
      );
      expect(p, c);
    });

    test('magic ring closer to the first round stays on that round', () {
      // Halfway to the first round is 20; 30 is closer to 40 than to 0.
      final p = snapChartPoint(
        p: c + const Offset(0, 30),
        circle: true,
        snap: true,
        gridSize: 30,
        roundStepPx: g,
        allowCenter: true,
      );
      expect(p.dx, closeTo(c.dx, 0.001));
      expect(p.dy, closeTo(c.dy + g, 0.001));
    });

    test(
      'other stitches near the centre snap to the first round, not the centre',
      () {
        final p = snapChartPoint(
          p: c + const Offset(8, -6),
          circle: true,
          snap: true,
          gridSize: 30,
          roundStepPx: g,
          allowCenter: false,
        );
        expect(p, isNot(c));
        expect((p - c).distance, closeTo(g, 0.001));
      },
    );

    test(
      'other stitches tapped exactly on the centre go to the first round',
      () {
        final p = snapChartPoint(
          p: c,
          circle: true,
          snap: true,
          gridSize: 30,
          roundStepPx: g,
          allowCenter: false,
        );
        expect(p, c + Offset(0, -g));
      },
    );

    test('snap off leaves the point unchanged, including off-centre', () {
      final raw = c + const Offset(3, 4);
      final p = snapChartPoint(
        p: raw,
        circle: true,
        snap: false,
        gridSize: 30,
        roundStepPx: g,
        allowCenter: true,
      );
      expect(p, raw);
    });
  });

  group('snapChartPoint rectangular', () {
    test('snaps to the square grid and is unchanged by allowCenter', () {
      final p = snapChartPoint(
        p: const Offset(44, 76),
        circle: false,
        snap: true,
        gridSize: 30,
        roundStepPx: g,
        allowCenter: true,
      );
      expect(p, const Offset(30, 90));
    });

    test('snap off leaves a rectangular point unchanged', () {
      const raw = Offset(44, 76);
      final p = snapChartPoint(
        p: raw,
        circle: false,
        snap: false,
        gridSize: 30,
        roundStepPx: g,
      );
      expect(p, raw);
    });
  });

  test('saved chart with a magic ring at the centre round-trips', () {
    final item = Item('magic-ring', c.dx, c.dy, rot: 0, scale: 1);
    final json = jsonEncode({
      'name': 'środek',
      'items': [item.toJson()],
    });
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    final loaded = Item.fromJson(decoded['items'][0] as Map<String, dynamic>);
    expect(loaded.stitch, 'magic-ring');
    expect(loaded.x, c.dx);
    expect(loaded.y, c.dy);
    expect(decoded.containsKey('items'), isTrue);
  });

  testWidgets('loaded magic ring at the centre is drawn on the origin', (
    t,
  ) async {
    t.view.physicalSize = const Size(1080, 1920);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await t.pumpWidget(
        App(
          home: Editor(
            initialPattern: jsonEncode({
              'name': 't',
              'circle': true,
              'items': [
                {
                  's': 'magic-ring',
                  'x': kCanvas / 2,
                  'y': kCanvas / 2,
                  'r': 0,
                  'k': 1,
                  'c': 0xFF000000,
                },
              ],
            }),
          ),
        ),
      );
      await Future.delayed(const Duration(milliseconds: 200));
    });
    await t.pump();

    // Magic ring is 40×40 with anchor (20, 20), so the top-left is 730, 730.
    final positioned = t
        .widgetList<Positioned>(find.byType(Positioned))
        .where((w) => w.width == 40 && w.height == 40);
    expect(positioned, isNotEmpty);
    final box = positioned.first;
    expect(box.left, closeTo(kCanvas / 2 - 20, 0.001));
    expect(box.top, closeTo(kCanvas / 2 - 20, 0.001));
  });
}
