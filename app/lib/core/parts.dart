import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../data/learner.dart';
import '../l10n/texts.dart';
import 'phone.dart';
import 'theme.dart';

export 'package:flutter_riverpod/flutter_riverpod.dart';
export 'package:go_router/go_router.dart';
export 'package:lucide_icons_flutter/lucide_icons.dart';
export 'package:material_ui/material_ui.dart';

export '../data/content.dart';
export '../data/copy.dart';
export '../data/learner.dart';
export '../data/search.dart' show Hit;
export '../l10n/texts.dart';
export 'drawings.dart';
export 'theme.dart';

extension TextsOf on BuildContext {
  /// The colours of another area, for parts that sit outside its page.
  Look lookOf(Area area) => themeFor(Theme.of(this).brightness, area).extension<Look>()!;
  Texts get t => Texts.of(this);
  TextTheme get type => Theme.of(this).textTheme;

  /// Very large text: things that sit side by side go under each other.
  bool get bigText => MediaQuery.textScalerOf(this).scale(10) > 14;
}

/// A screen: a coloured wall at the top, then content that scrolls, then buttons that stay in reach.
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.area, this.wall, this.title, this.actions = const [], required this.children, this.foot, this.back = true, this.plain = false});
  final Area area;
  final String? title;
  final List<Widget> actions, children;

  /// Shown under the title, on the wall.
  final Widget? wall, foot;
  final bool back;

  /// No coloured wall, only a title bar.
  final bool plain;

  @override
  Widget build(BuildContext context) => InArea(
    area,
    child: Builder(
      builder: (context) {
        final l = context.look, canPop = back && context.canPop(), dark = Theme.of(context).brightness == Brightness.dark;
        final ink = plain ? l.c.text : l.a.on, wallColour = plain ? l.c.bg : l.a.wall;
        final overlay = (plain ? dark : l.a.on.computeLuminance() > .5) ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
        // With large text or a low screen the wall would leave no room, so it scrolls with the rest.
        final together = !plain && (context.bigText || MediaQuery.sizeOf(context).height < 500);
        final wallPart = Material(
          color: wallColour,
          child: SafeArea(
            bottom: false,
            child: Narrow(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, plain ? 0 : 20),
                child: IconTheme.merge(
                  data: IconThemeData(color: ink),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: ink),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (canPop || title != null || actions.isNotEmpty)
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Row(
                              children: [
                                if (canPop) Transform.translate(offset: const Offset(-12, 0), child: IconButton(tooltip: context.t.back, onPressed: () => context.pop(), icon: Icon(LucideIcons.arrowLeft, color: ink))),
                                Expanded(child: (title ?? '').isEmpty ? const SizedBox() : Semantics(header: true, child: Text(title!, style: Type.title))),
                                ...actions,
                              ],
                            ),
                          ),
                        ?wall,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        return AnnotatedRegion(
          value: overlay.copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            body: LayoutBuilder(
              builder: (context, room) => Column(
                children: [
                  if (!together) wallPart,
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.only(bottom: foot == null ? 20 + MediaQuery.paddingOf(context).bottom : 20),
                      children: [
                        if (together) wallPart,
                        const SizedBox(height: 20),
                        for (final child in children) Narrow(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: child)),
                      ],
                    ),
                  ),
                  // With large text on a small phone the buttons could need the whole screen, so then they scroll too.
                  if (foot != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: room.maxHeight * .6),
                      child: SingleChildScrollView(primary: false, child: SafeArea(top: false, child: Narrow(child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: foot)))),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Keeps lines readable on tablets and computers.
class Narrow extends StatelessWidget {
  const Narrow({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Align(alignment: Alignment.topCenter, heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: SizedBox(width: double.infinity, child: child)));
}

class SampleTag extends ConsumerWidget {
  const SampleTag({super.key, this.centre = false});
  final bool centre;
  @override
  Widget build(BuildContext context, WidgetRef ref) => !ref.watch(contentProvider).isSample
      ? const SizedBox.shrink()
      : Align(
          alignment: centre ? Alignment.center : AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(border: Border.all(color: DefaultTextStyle.of(context).style.color!), borderRadius: BorderRadius.circular(6)),
            child: Text(context.t.sampleLetters, style: Type.caption),
          ),
        );
}

/// Harari in Ethiopic, with the Latin reading as the learner has chosen, and Arabic if it is turned on.
class Harari extends ConsumerStatefulWidget {
  const Harari(this.item, {super.key, this.size = 22, this.weight = FontWeight.w600, this.centre = false, this.beside = false});
  final Item item;
  final double size;
  final FontWeight weight;
  final bool centre;

  /// Puts the reading next to the word, for lists.
  final bool beside;
  @override
  ConsumerState<Harari> createState() => _HarariState();
}

class _HarariState extends ConsumerState<Harari> {
  bool _shown = false;
  @override
  Widget build(BuildContext context) {
    final item = widget.item, s = ref.watch(learnerProvider);
    final known = item.ethiopic.runes.every((r) => r == 0x20 || s.knowsLetter(r));
    final hide = !_shown && item.latin.isNotEmpty && (s.reading == Reading.hidden || (s.reading == Reading.fades && known));
    final reading = item.latin.isEmpty || hide ? null : latinText(item.latin, style: TextStyle(fontSize: widget.size > 30 ? 20 : 16, height: 1.4), centre: widget.centre);
    final word = harariText(item.ethiopic, size: widget.size, weight: widget.weight, centre: widget.centre);
    final arabic = s.arabic && item.arabic.isNotEmpty ? Text(item.arabic, locale: const Locale('har', 'Arab'), textDirection: TextDirection.rtl, style: TextStyle(fontFamily: 'Noto Naskh Arabic', fontSize: widget.size * .7, height: 1.8)) : null;
    final body = widget.beside
        ? Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, children: [word, ?reading, ?arabic])
        : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: widget.centre ? CrossAxisAlignment.center : CrossAxisAlignment.start, children: [word, ?reading, ?arabic]);
    return hide ? Semantics(button: true, hint: context.t.showReading, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => setState(() => _shown = true), child: body)) : body;
  }
}

Text harariText(String text, {double size = 22, FontWeight weight = FontWeight.w600, bool centre = false, Color? colour}) =>
    Text(text, locale: const Locale('har', 'ET'), textAlign: centre ? TextAlign.center : null, style: TextStyle(fontFamily: 'Noto Sans Ethiopic', fontFamilyFallback: fallbackFonts, fontSize: size, height: 1.5, fontWeight: weight, color: colour));

/// Where a button is on the screen. An iPad opens its sharing menu there.
Rect placeOf(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Harari in Latin letters, marked for screen readers.
Text latinText(String text, {TextStyle? style, bool centre = false}) => Text(text, locale: const Locale('har', 'Latn'), textAlign: centre ? TextAlign.center : null, style: style);

final _ethiopic = RegExp(r'[\u1200-\u139F]+(?:[\s\u1200-\u139F]*[\u1200-\u139F])?');

/// Text that may have Ethiopic letters in it, such as the name of a letter lesson. They are marked
/// as Amharic, because phones have a voice for that and none for Harari.
Text mixedText(String text, {TextStyle? style, TextAlign? align}) {
  final parts = <TextSpan>[];
  text.splitMapJoin(_ethiopic, onMatch: (m) => _add(parts, m[0]!, const Locale('am')), onNonMatch: (rest) => rest.isEmpty ? '' : _add(parts, rest, null));
  return parts.any((p) => p.locale != null) ? Text.rich(TextSpan(children: parts), style: style, textAlign: align) : Text(text, style: style, textAlign: align);
}

String _add(List<TextSpan> to, String text, Locale? locale) {
  to.add(TextSpan(text: text, locale: locale));
  return '';
}

/// The meaning, marked with its language for screen readers.
class Meaning extends ConsumerWidget {
  const Meaning(this.item, {super.key, this.style, this.centre = false});
  final Item item;
  final TextStyle? style;
  final bool centre;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(learnerProvider.select((s) => s.language));
    return Text(item.meaning(language), locale: Locale(item.meanings.containsKey(language) ? language : 'en'), style: style, textAlign: centre ? TextAlign.center : null);
  }
}

final playerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});

/// Plays the recording. While there is none, the button is off and says so.
class SoundButton extends ConsumerWidget {
  const SoundButton(this.item, {super.key, this.slow = false, this.filled = true, this.size = 44, this.voice, this.onWall = false});
  final Item item;
  final bool slow, filled, onWall;
  final double size;
  final String? voice;

  static Sound? pick(Item item, {bool slow = false, String? voice}) {
    final sounds = item.sounds.where((s) => s.slow == slow);
    return sounds.where((s) => s.voice == voice).firstOrNull ?? sounds.firstOrNull;
  }

  static Future<void> play(WidgetRef ref, Item item, {bool slow = false, String? voice}) async {
    final sound = pick(item, slow: slow, voice: voice);
    if (sound == null) return;
    final player = ref.read(playerProvider);
    try {
      final asset = 'assets/content/${sound.file}';
      // In a browser just_audio would call the file "audio/opus", which browsers refuse. The plain address works.
      await (kIsWeb ? player.setUrl(Uri.base.resolve('assets/$asset').toString()) : player.setAsset(asset));
      await player.play();
    } catch (_) {
      // A sound that fails never stops the learner: the word is on the screen.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.look, sound = pick(item, slow: slow, voice: voice);
    if (slow && sound == null) return const SizedBox.shrink();
    final on = sound != null;
    return IconButton(
      tooltip: !on ? context.t.noSound : slow ? context.t.playSlowly : context.t.playSound,
      onPressed: on ? () => play(ref, item, slow: slow, voice: voice) : null,
      style: IconButton.styleFrom(
        minimumSize: Size.square(size),
        backgroundColor: onWall ? l.a.on : filled ? l.a.wall : null,
        foregroundColor: onWall ? l.a.wall : filled ? l.a.on : l.c.text,
        disabledForegroundColor: onWall ? l.a.on : l.c.muted,
        disabledBackgroundColor: filled && !onWall ? l.c.surface : null,
        side: onWall ? BorderSide(color: l.a.on, width: 2) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(!on ? LucideIcons.volumeX : slow ? LucideIcons.turtle : LucideIcons.volume2, size: size / 2),
    );
  }
}

/// A row that opens something.
class LineRow extends StatelessWidget {
  const LineRow({super.key, this.icon, this.lead, required this.title, this.hint, this.onTap, this.end, this.switches = false, this.last = false});
  final IconData? icon;
  final Widget? lead, end;
  final String title;
  final String? hint;
  final VoidCallback? onTap;

  /// The [end] is a switch. A screen reader calls the row a switch then, and not a button.
  final bool switches;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final l = context.look;
    return Semantics(
      container: true,
      button: onTap != null && !switches,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: l.c.line))),
          child: Row(
            spacing: 12,
            children: [
              ?lead,
              if (icon != null) Swatch(icon!),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [mixedText(title, style: context.type.titleMedium), if (hint != null) mixedText(hint!, style: context.type.bodySmall)],
                ),
              ),
              end ?? (onTap == null ? const SizedBox() : Icon(LucideIcons.chevronRight, color: l.c.text)),
            ],
          ),
        ),
      ),
    );
  }
}

class Swatch extends StatelessWidget {
  const Swatch(this.icon, {super.key, this.solid = false});
  final IconData icon;
  final bool solid;
  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(color: solid ? context.look.a.wall : context.look.a.tint, borderRadius: BorderRadius.circular(12)),
    child: Icon(icon, color: solid ? context.look.a.on : context.look.a.ink),
  );
}

/// A choice in a list. The mark on the right shows it is chosen, so colour never stands alone.
class Option extends StatelessWidget {
  const Option({super.key, required this.child, required this.chosen, required this.onTap, this.state});
  final Widget child;
  final bool chosen;

  /// True for the right answer, false for a wrong one, null while it is open.
  final bool? state;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final l = context.look, c = l.c;
    final (edge, fill, icon) = switch (state) {
      true => (c.success, c.successTint, LucideIcons.check),
      false => (c.error, c.errorTint, LucideIcons.x),
      null => (chosen ? l.a.ink : c.control, chosen ? l.a.tint : c.bg, chosen ? LucideIcons.circleCheck : LucideIcons.circle),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: chosen,
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: edge, width: 2)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(children: [Expanded(child: child), const SizedBox(width: 12), Icon(icon, size: 22, color: edge, semanticLabel: switch (state) { true => context.t.answerRight, false => context.t.answerNotYet, null => null })]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tells a screen reader what a text field is for.
/// The name must not change while someone types: a browser with a screen reader then loses the letters.
class FieldName extends ConsumerWidget {
  const FieldName(this.name, {super.key, required this.child});
  final String name;
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final before = ref.watch(namelessFieldsProvider).value ?? false;
    // An old Android drops the name of a field, so there the name stands around it as a text of its own.
    return Semantics(container: before, explicitChildNodes: before, label: name, child: child);
  }
}

/// A small button that switches something on.
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.icon, this.chosen = false, required this.onTap});
  final String label;
  final IconData? icon;
  final bool chosen;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final l = context.look;
    return Semantics(
      // A thing of its own, even when it stands alone in a row. Otherwise a screen reader outlines the whole row.
      container: true,
      button: true,
      selected: chosen,
      child: Material(
        color: chosen ? l.a.tint : l.c.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: chosen ? l.a.ink : l.c.control, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [if (icon != null) Icon(icon, size: 20, color: l.a.ink), Flexible(child: mixedText(label, style: Type.small.copyWith(fontWeight: FontWeight.w500, color: chosen ? l.a.ink : l.c.text)))]),
          ),
        ),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: context.look.a.tint, borderRadius: BorderRadius.circular(6)),
    child: Text(label, style: Type.caption.copyWith(color: context.look.a.ink)),
  );
}

/// A quiet box for notes.
class Note extends StatelessWidget {
  const Note({super.key, required this.child, this.tint = false});
  final Widget child;
  final bool tint;
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: tint ? context.look.a.tint : context.look.c.surface, borderRadius: BorderRadius.circular(12)), child: child);
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 24, bottom: 8), child: Semantics(header: true, child: Text(text, style: context.type.titleMedium)));
}

/// A label with its value beside it, or below it when the text is big.
class Fact extends StatelessWidget {
  const Fact(this.label, this.value, {super.key});
  final String label;
  final Widget value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.look.c.line))),
    child: context.bigText
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [mixedText(label, style: context.type.bodySmall), value])
        : Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [Expanded(flex: 2, child: mixedText(label, style: context.type.bodySmall)), Expanded(flex: 4, child: value)]),
  );
}

/// A word or sentence in a list: Harari, reading, meaning and sound.
class ItemRow extends StatelessWidget {
  const ItemRow(this.item, {super.key, this.end});
  final Item item;
  final Widget? end;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    child: InkWell(
      onTap: () => context.push(item.kind == 'sentence' ? '/sentence/${item.id}' : '/word/${item.id}'),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.look.c.line))),
        child: Row(
          children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Harari(item, size: 20, beside: true),
                Meaning(item),
                if (item.detail('addressed_to') case final to? when to != 'anyone') Text(context.t.addressedTo(to.replaceAll(' ', '_')), style: context.type.bodySmall),
              ])),
            ?end,
            SoundButton(item, filled: false),
          ],
        ),
      ),
    ),
  );
}

/// Shown when a link leads nowhere, or a list is empty.
class Empty extends StatelessWidget {
  const Empty(this.icon, this.title, {super.key, this.hint, this.action});
  final IconData icon;
  final String title;
  final String? hint;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      spacing: 12,
      children: [
        Container(width: 112, height: 116, decoration: BoxDecoration(color: context.look.a.tint, borderRadius: const BorderRadius.vertical(top: Radius.circular(56))), child: Icon(icon, size: 40, color: context.look.a.ink)),
        Text(title, style: context.type.titleLarge, textAlign: TextAlign.center),
        if (hint != null) Text(hint!, textAlign: TextAlign.center, style: TextStyle(color: context.look.c.muted)),
        ?action,
      ],
    ),
  );
}

/// Each language in its own name, with a second line that others can read.
const languageNames = [('en', 'English', null), ('am', 'አማርኛ', 'Amharic'), ('om', 'Afaan Oromoo', 'Oromo')];

class NotFound extends StatelessWidget {
  const NotFound({super.key, required this.area});
  final Area area;
  @override
  Widget build(BuildContext context) => AppPage(area: area, plain: true, children: [Empty(LucideIcons.searchX, context.t.notHere, action: TextButton(onPressed: () => context.canPop() ? context.pop() : context.go('/learn'), child: Text(context.t.back)))]);
}
