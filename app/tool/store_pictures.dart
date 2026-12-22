import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harari_dictionary/core/parts.dart';

import '../test/kit.dart';
import '../test/screens_test.dart' show learnerOfAWeek;

/// A PNG without see-through parts, because the store refuses those. Flutter always adds them.
List<int> plainPng(ByteData dots, int width, int height) {
  final rows = Uint8List(height * (width * 3 + 1));
  for (var y = 0, to = 0; y < height; y++) {
    rows[to++] = 0;
    for (var x = 0; x < width; x++) {
      for (var c = 0; c < 3; c++) {
        rows[to++] = dots.getUint8((y * width + x) * 4 + c);
      }
    }
  }
  List<int> number(int n) => (ByteData(4)..setUint32(0, n)).buffer.asUint8List();
  int sum(List<int> bytes) {
    var c = 0xFFFFFFFF;
    for (final b in bytes) {
      c ^= b;
      for (var i = 0; i < 8; i++) {
        c = c.isOdd ? 0xEDB88320 ^ (c >> 1) : c >> 1;
      }
    }
    return c ^ 0xFFFFFFFF;
  }

  List<int> part(String name, List<int> body) => [...number(body.length), ...ascii.encode(name), ...body, ...number(sum([...ascii.encode(name), ...body]))];
  return [137, 80, 78, 71, 13, 10, 26, 10, ...part('IHDR', [...number(width), ...number(height), 8, 2, 0, 0, 0]), ...part('IDAT', zlib.encode(rows)), ...part('IEND', const [])];
}

/// Makes the pictures for the app store from the app itself: flutter test tool/store_pictures.dart
/// They land in build/store. Until the real Harari is in the app, they say "Sample letters, not Harari".
void main() {
  testWidgets('store pictures', (tester) async {
    late Content content;
    await tester.runAsync(() async {
      content = await loadPack();
      await loadFonts();
    });

    Future<void> save(String name, double scale) async {
      final view = tester.binding.renderViews.first, file = File('build/store/$name.png');
      await tester.runAsync(() async {
        // The view is already drawn at two dots for each point.
        final image = await (view.debugLayer! as OffsetLayer).toImage(view.paintBounds, pixelRatio: scale / 2);
        final dots = (await image.toByteData())!;
        await file.create(recursive: true);
        await file.writeAsBytes(plainPng(dots, image.width, image.height));
        image.dispose();
      });
    }

    for (final language in baseLanguages) {
      for (final (i, place) in ['/learn', '/lesson/U01-1', '/word/W0040', '/review?from=known', '/house', '/me'].indexed) {
        await TestApp(tester, content, size: const Size(360, 640), seed: learnerOfAWeek(content, {'language': language})).open(place);
        await save('$language/${i + 1}', 3);
      }
    }

    // The wide picture at the top of the page in the store. It has no Harari, so it never changes.
    tester.view
      ..physicalSize = const Size(1024, 500)
      ..devicePixelRatio = 1;
    final a = lightColours.areas[Area.learn]!;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: themeFor(Brightness.light),
        home: Material(
          color: a.wall,
          child: Row(
            children: [
              const SizedBox(width: 72),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20,
                  children: [
                    Gate(size: 110, colour: a.on, inside: a.wall),
                    Text('Harari Dictionary', style: Type.display.copyWith(color: a.on, fontSize: 58, height: 1.1)),
                    Text('Hear, read and speak Harari', style: Type.title.copyWith(color: a.on, fontSize: 28)),
                  ],
                ),
              ),
              Container(width: 360, height: 500, color: lightColours.areas[Area.dictionary]!.tint, alignment: Alignment.center, child: const InArea(Area.dictionary, child: Basket(1, size: 270))),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await save('feature', 2);
  });
}
