import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harari_dictionary/app.dart';
import 'package:harari_dictionary/core/parts.dart';
import 'package:harari_dictionary/core/phone.dart';
import 'package:harari_dictionary/data/user_database.dart';

/// Remembers what the app asked of the phone.
class PretendPhone extends Phone {
  bool allows = true;
  final asked = <String>[];
  Uint8List? picture;
  Map<String, Object?>? widget;
  List<Reminder> reminders = [];

  /// The last file that was shared, and the one that is picked next.
  String? shared, file;

  bool _say(String what) {
    asked.add(what);
    return allows;
  }

  /// Which Android this pretends to be.
  int version = 34;

  @override
  bool get isMobile => true;
  @override
  Future<int?> android() async => version;
  @override
  Future<bool> openLink(Uri link) async => _say('open $link');
  @override
  Future<void> shareText(String text, Rect from) async => _say('share $text');
  @override
  Future<void> sharePicture(Uint8List png, String name, Rect from) async {
    picture = png;
    _say('share $name');
  }

  @override
  Future<void> shareFile(String text, String name, Rect from) async {
    shared = text;
    _say('share $name');
  }

  @override
  Future<String?> openText() async => file;
  @override
  Future<bool> savePicture(Uint8List png, String name) async => _say('save $name');
  @override
  Future<bool> setIcon(String name) async => _say('icon $name');
  @override
  Future<void> fillWidget(Map<String, Object?> content) async => widget = content;
  @override
  Future<bool> addWidget() async => _say('widget');
  @override
  Future<bool> askForReminders() async => _say('may remind');
  @override
  Future<void> plan(List<Reminder> reminders, String channelName) async => this.reminders = reminders;
}

class PretendVoice implements Voice {
  bool allows = true;
  final asked = <String>[];
  @override
  Future<bool> allowed() async => allows;
  @override
  Future<void> start() async => asked.add('start');
  @override
  Future<bool> stop() async {
    asked.add('stop');
    return true;
  }

  @override
  Future<void> play() async => asked.add('play');
  @override
  Future<void> dispose() async => asked.add('gone');
}

final day = DateTime(2027, 3, 10, 9);

UserDatabase memory() => UserDatabase(NativeDatabase.memory());

Future<Content> loadPack([String path = 'assets/content/content.sqlite']) async {
  final content = await Content.load(NativeDatabase(File(path), enableMigrations: false));
  // Here, on the real clock. Started on the pretend clock of one test, it would never be ready for the next.
  await content.prepareSearch();
  return content;
}

Future<void> loadFonts() async {
  // Each test has a database of its own, on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  for (final (family, file) in [('Onest', 'Onest'), ('Noto Sans', 'NotoSans'), ('Noto Sans Ethiopic', 'NotoSansEthiopic'), ('Noto Naskh Arabic', 'NotoNaskhArabic')]) {
    await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
  }
  await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'))).load();
}

/// The whole app on a phone screen, with its own empty database.
class TestApp {
  TestApp(this.tester, this.content, {this.settings = const {'onboarded': '1'}, this.size = const Size(390, 844), this.textScale = 1, this.seed, this.startedFresh = false});
  final WidgetTester tester;
  final Content content;
  final Map<String, String> settings;
  final Size size;
  final double textScale;
  final LearnerState? seed;
  final bool startedFresh;
  final db = UserDatabase(NativeDatabase.memory());
  final phone = PretendPhone();
  final voice = PretendVoice();
  DateTime now = day;
  late ProviderContainer container;

  LearnerState get state => container.read(learnerProvider);

  Future<void> open([String? at]) async {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    addTearDown(db.close);
    container = ProviderContainer(overrides: [contentProvider.overrideWithValue(content), userDatabaseProvider.overrideWithValue(db), firstStateProvider.overrideWithValue(seed ?? LearnerState(settings: settings)), clockProvider.overrideWithValue(() => now), phoneProvider.overrideWithValue(phone), voiceProvider.overrideWith((ref) {
      ref.onDispose(voice.dispose);
      return voice;
    })]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: HarariApp(key: UniqueKey(), at: at, startedFresh: startedFresh)));
    await tester.pumpAndSettle();
  }

  Future<void> tap(Object what) async {
    final all = what is Finder ? what : find.text(what as String);
    // Further down a long page, things do not exist yet.
    for (var i = 0; i < 12 && all.evaluate().isEmpty && find.byType(ListView).evaluate().isNotEmpty; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    if (all.hitTestable().evaluate().isEmpty && all.evaluate().isNotEmpty) {
      await tester.ensureVisible(all.first);
      await tester.pumpAndSettle();
    }
    expect(all.hitTestable(), findsWidgets, reason: 'nothing to touch: $what');
    await tester.tap(all.hitTestable().first);
    await tester.pumpAndSettle();
  }
}

/// Every text whose colour is too close to what is behind it. Flutter's own check reads the
/// blurred edges of small letters as their colour, so this one asks the text for its colour.
Future<List<String>> faintTexts(WidgetTester tester) async {
  final view = tester.binding.renderViews.first, bounds = view.paintBounds;
  final pixels = (await tester.runAsync(() async {
    final image = await (view.debugLayer! as OffsetLayer).toImage(bounds);
    final data = (await image.toByteData())!;
    final size = (image.width, image.height);
    image.dispose();
    return (data, size);
  }))!;
  final (data, (width, height)) = pixels;
  final faint = <String>[];
  // The hint of a text field lets touches through, so it is looked for by itself.
  final hints = find.descendant(of: find.byType(TextField).hitTestable(), matching: find.descendant(of: find.byType(ExcludeSemantics), matching: find.byType(RichText)));
  for (final element in {...find.byType(RichText).hitTestable().evaluate(), ...hints.evaluate()}) {
    final text = element.renderObject! as RenderParagraph, colour = text.text.style?.color;
    if (colour == null || colour.a < 1) continue;
    final place = MatrixUtils.transformRect(text.getTransformTo(null), Offset.zero & text.size), scale = tester.view.devicePixelRatio;
    final rect = Rect.fromLTRB(place.left * scale, place.top * scale, place.right * scale, place.bottom * scale);
    final counts = <int, int>{};
    for (var y = (rect.top).ceil(); y < min(rect.bottom, height); y += 2) {
      for (var x = (rect.left).ceil(); x < min(rect.right, width); x += 2) {
        if (x < 0 || y < 0) continue;
        final rgba = data.getUint32((y * width + x) * 4);
        counts[rgba] = (counts[rgba] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) continue;
    counts.remove((colour.toARGB32() << 8 | 0xFF) & 0xFFFFFFFF);
    // Nothing but the colour of the text: it stands on its own colour, and nobody sees it.
    if (counts.isEmpty) {
      faint.add('${text.text.toPlainText()} cannot be seen');
      continue;
    }
    final behind = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    final a = colour.computeLuminance(), b = Color(0xFF000000 | behind >> 8).computeLuminance(), ratio = (max(a, b) + .05) / (min(a, b) + .05);
    final isIcon = element.findAncestorWidgetOfExactType<Icon>() != null, off = _isOff(element);
    if (!off && ratio < (isIcon ? 3 : 4.5)) faint.add('${text.text.toPlainText()} ${ratio.toStringAsFixed(2)}');
  }
  return faint;
}

/// Buttons that cannot be used yet may be faint.
bool _isOff(Element e) => e.findAncestorWidgetOfExactType<FilledButton>()?.onPressed == null && e.findAncestorWidgetOfExactType<FilledButton>() != null || e.findAncestorWidgetOfExactType<OutlinedButton>()?.onPressed == null && e.findAncestorWidgetOfExactType<OutlinedButton>() != null;
