import 'dart:math' as math;

import '../../core/parts.dart';

/// Things in the drawing: the English meaning of a word in the dictionary, and where it is.
/// Harari advisers may ask for others. Each needs only a line here.
const houseThings = [('basket', Offset(212, 82)), ('wall', Offset(322, 176)), ('floor', Offset(210, 356)), ('coffee pot', Offset(352, 346))];

class SceneScreen extends ConsumerStatefulWidget {
  const SceneScreen({super.key});
  @override
  ConsumerState<SceneScreen> createState() => _SceneScreenState();
}

class _SceneScreenState extends ConsumerState<SceneScreen> {
  final Set<String> _found = {};
  Item? _now;

  @override
  Widget build(BuildContext context) {
    final t = context.t, content = ref.watch(contentProvider), language = ref.watch(learnerProvider).language, now = _now;
    // A thing appears when its word is in the dictionary.
    final things = [for (final (english, at) in houseThings) if (content.wordMeaning(english) case final word?) (word, at)];
    return AppPage(
      area: Area.culture,
      plain: true,
      title: t.sceneTitle,
      foot: now == null ? null : OutlinedButton(onPressed: () => context.push('/word/${now.id}'), child: Text(t.seeWord)),
      children: [
        AspectRatio(
          aspectRatio: 390 / 400,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LayoutBuilder(
              builder: (context, box) {
                final scale = box.maxWidth / 390;
                return Stack(
                  children: [
                    Positioned.fill(child: Semantics(image: true, label: t.scenePicture, child: const House())),
                    for (final (word, at) in things)
                      Positioned(
                        left: at.dx * scale - 24,
                        top: at.dy * scale - 24,
                        child: _Pulse(
                          // Shows once that the picture can be touched.
                          on: _found.isEmpty && word == things.first.$1,
                          child: _Spot(
                          label: word.meaning(language),
                          open: now == word,
                          found: _found.contains(word.id),
                          onTap: () {
                            setState(() {
                              _now = word;
                              _found.add(word.id);
                            });
                            SoundButton.play(ref, word);
                          },
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (things.isEmpty) Text(t.notAdded),
        if (now != null) ...[
          Semantics(
            liveRegion: true,
            child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Harari(now, key: ValueKey(now.id), size: 30, beside: true), Meaning(now, style: context.type.titleMedium)])), SoundButton(now)]),
          ),
          const SampleTag(),
        ],
        if (things.isNotEmpty) Text('${now == null ? '' : '${t.sceneFound(_found.length, things.length)}. '}${_found.length == things.length ? '' : t.sceneHint}', style: context.type.bodySmall),
      ],
    );
  }
}

class _Pulse extends StatelessWidget {
  const _Pulse({required this.on, required this.child});
  final bool on;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: 0.0, end: on && !MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0),
    duration: const Duration(milliseconds: 900),
    builder: (_, at, child) => Transform.scale(scale: 1 + .3 * math.sin(at * math.pi), child: child),
    child: child,
  );
}

class _Spot extends StatelessWidget {
  const _Spot({required this.label, required this.open, required this.found, required this.onTap});
  final String label;
  final bool open, found;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    const dark = Color(0xFF1B1A17), light = Color(0xFFFFFFFF);
    return Semantics(
      button: true,
      label: label,
      selected: open,
      child: Material(
        color: open ? dark : light,
        shape: CircleBorder(side: BorderSide(color: open ? light : dark, width: 3)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(dimension: 48, child: Icon(open ? LucideIcons.volume2 : found ? LucideIcons.check : LucideIcons.plus, size: 20, color: open ? light : dark)),
        ),
      ),
    );
  }
}

/// A room with a raised platform, niches, baskets on the wall and a coffee pot. Same drawing as in design/.
class House extends StatelessWidget {
  const House({super.key});
  @override
  Widget build(BuildContext context) => const CustomPaint(painter: _HousePainter(), size: Size.infinite);
}

class _HousePainter extends CustomPainter {
  const _HousePainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    // Fills the width. A lower frame shows the upper part.
    canvas.scale(size.width / 390);
    Paint fill(int c) => Paint()..color = Color(c);
    void box(int c, double l, double t, double r, double b) => canvas.drawRect(Rect.fromLTRB(l, t, r, b), fill(c));
    box(0xFFA93226, 0, 0, 390, 400);
    box(0xFF5B3A21, 0, 0, 390, 34);
    for (final x in [20.0, 90.0, 160.0, 230.0, 300.0, 370.0]) {
      box(0xFF3B2414, x, 0, x + 10, 34);
    }
    for (final x in [40.0, 98.0, 292.0, 350.0]) {
      canvas.drawRRect(RRect.fromLTRBAndCorners(x - 18, 118, x + 18, 176, topLeft: const Radius.circular(18), topRight: const Radius.circular(18)), fill(0xFFF5F2EB));
      canvas.drawRRect(RRect.fromLTRBAndCorners(x - 9, 156, x + 9, 176, topLeft: const Radius.elliptical(9, 7), topRight: const Radius.elliptical(9, 7)), fill(0xFF00776B));
    }
    for (final (x, y, r) in [(160.0, 92.0, 24.0), (212.0, 82.0, 30.0), (250.0, 134.0, 20.0), (180.0, 146.0, 20.0)]) {
      final centre = Offset(x, y);
      canvas.drawCircle(centre, r, fill(0xFFF5B21A));
      const stitches = 9;
      for (var i = 0; i < stitches; i++) {
        canvas.drawArc(Rect.fromCircle(center: centre, radius: r * .72), i / stitches * 6.2832, .62 / stitches * 6.2832, false, fill(0xFFB3206A)..style = PaintingStyle.stroke..strokeWidth = r / 5);
      }
      canvas.drawCircle(centre, r * .36, fill(0xFF1B1A17));
    }
    box(0xFF7F1F17, 0, 212, 390, 400);
    box(0xFFC8483A, 0, 212, 150, 290);
    box(0xFFF5F2EB, 0, 202, 150, 218);
    box(0xFFB93C2F, 150, 240, 390, 318);
    box(0xFFF5B21A, 150, 230, 390, 246);
    box(0xFFD9CDB4, 0, 318, 390, 400);
    box(0xFF3F4DA8, 168, 210, 212, 230);
    box(0xFF3F4DA8, 224, 210, 268, 230);
    canvas.drawPath(
      Path()..moveTo(300, 372)..relativeLineTo(0, -26)..relativeQuadraticBezierTo(-16, -22, 0, -30)..relativeLineTo(0, -14)..relativeLineTo(16, 0)..relativeLineTo(0, 14)..relativeQuadraticBezierTo(16, 8, 0, 30)..relativeLineTo(0, 26)..close(),
      fill(0xFF1B1A17),
    );
  }

  @override
  bool shouldRepaint(_HousePainter old) => false;
}
