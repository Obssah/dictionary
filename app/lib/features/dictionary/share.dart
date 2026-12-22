import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';

import '../../core/parts.dart';
import '../../core/phone.dart';

/// Where a button is on the screen. An iPad opens its sharing menu there.
Rect placeOf(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen(this.id, {super.key});
  final String id;
  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  final _card = GlobalKey();
  Area _colour = Area.dictionary;

  /// 1080 pixels wide, the size that social apps show without blurring.
  Future<Uint8List> _picture() async {
    final box = _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 1080 / box.size.width);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final word = ref.watch(contentProvider).items[widget.id];
    if (word == null) return const NotFound(area: Area.dictionary);
    final t = context.t, phone = ref.watch(phoneProvider), name = 'harari-${word.id}';
    return AppPage(
      area: Area.dictionary,
      plain: true,
      title: t.shareWord,
      foot: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Builder(
            builder: (context) => FilledButton.icon(
              onPressed: () async {
                final from = placeOf(context);
                await phone.sharePicture(await _picture(), name, from);
              },
              icon: const Icon(LucideIcons.share2),
              label: Text(t.sharePicture),
            ),
          ),
          if (!kIsWeb)
            TextButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context), saved = await phone.savePicture(await _picture(), name);
                messenger.showSnackBar(SnackBar(content: Text(saved ? t.pictureSaved : t.pictureNotSaved)));
              },
              child: Text(t.savePicture),
            ),
        ],
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            // The picture looks the same for everyone, whatever text size or theme they use.
            child: MediaQuery.withNoTextScaling(child: RepaintBoundary(key: _card, child: _Card(word, _colour))),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          label: t.cardColour,
          container: true,
          explicitChildNodes: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              for (final (area, name) in [(Area.dictionary, 'pink'), (Area.learn, 'teal'), (Area.me, 'blue'), (Area.culture, 'clay')])
                Semantics(
                  button: true,
                  selected: _colour == area,
                  label: t.gateName(name),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _colour = area),
                    child: Container(
                      width: 52,
                      height: 52,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(border: Border.all(color: _colour == area ? context.look.c.text : Colors.transparent, width: 3), borderRadius: BorderRadius.circular(14)),
                      child: DecoratedBox(decoration: BoxDecoration(color: lightColours.areas[area]!.wall, borderRadius: BorderRadius.circular(8))),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card(this.word, this.area);
  final Item word;
  final Area area;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = lightColours.areas[area]!, s = ref.watch(learnerProvider);
    final others = [for (final l in baseLanguages) if (l != s.language) ?word.meanings[l]];
    return Container(
      height: 420,
      padding: const EdgeInsets.all(24),
      color: a.wall,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: a.on),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SampleTag(),
            Expanded(
              child: Center(
                // A long phrase gets smaller instead of being cut.
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(child: _Shrink(child: harariText(word.ethiopic, size: word.ethiopic.length > 8 ? 44 : 72, weight: FontWeight.w700))),
                      if (word.latin.isNotEmpty) _Shrink(child: Text(word.latin, locale: const Locale('har', 'Latn'), style: Type.title.copyWith(fontWeight: FontWeight.w500))),
                      if (s.arabic && word.arabic.isNotEmpty) Text(word.arabic, locale: const Locale('har', 'Arab'), textDirection: TextDirection.rtl, style: const TextStyle(fontFamily: 'Noto Naskh Arabic', fontSize: 28, height: 1.8)),
                      const SizedBox(height: 16),
                      _Shrink(child: Text(word.meaning(s.language), style: Type.title)),
                      if (others.isNotEmpty) _Shrink(child: mixedText(others.join('  ·  '))),
                    ],
                  ),
                ),
              ),
            ),
            Row(spacing: 10, children: [Gate(size: 32, colour: a.on, inside: a.wall), Text(context.t.appName, style: Type.small)]),
          ],
        ),
      ),
    );
  }
}

class _Shrink extends StatelessWidget {
  const _Shrink({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child);
}
