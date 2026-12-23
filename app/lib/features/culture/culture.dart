import '../../core/parts.dart';
import '../../core/phone.dart';
import 'scene.dart';

/// The text of a note: written by an adviser, or a fact with its source. Null while neither exists.
(String, String?)? noteText(Item note) {
  final written = note.detail('your_note'), source = note.detail('your_source');
  // Whoever told it is named only if they agreed to be. Then the pack has the name.
  if (written != null) return (written, source);
  final known = note.detail('what_we_know') ?? '';
  // Only facts from UNESCO are shown. "Reported" ones wait for an adviser.
  if (!known.startsWith('UNESCO: ')) return null;
  final fact = known.substring(8);
  return ('${fact[0].toUpperCase()}${fact.substring(1)}.', 'UNESCO');
}

class CultureScreen extends ConsumerWidget {
  const CultureScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, content = ref.watch(contentProvider), notes = content.kind('note');
    final ready = [for (final n in notes) if (noteText(n) != null) n], waiting = [for (final n in notes) if (noteText(n) == null) n];
    return AppPage(
      area: Area.culture,
      back: false,
      title: t.cultureTitle,
      wall: Text(t.cultureBody),
      children: [
        MergeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: context.bigText ? 260 : 188,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ExcludeSemantics(child: House()),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Builder(
                      builder: (context) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: context.lookOf(Area.culture).a.wall, borderRadius: const BorderRadius.only(topRight: Radius.circular(12))),
                        child: Text(t.sceneOpen, style: Type.heading.copyWith(color: context.lookOf(Area.culture).a.on)),
                      ),
                    ),
                  ),
                  Material(type: MaterialType.transparency, child: Semantics(button: true, child: InkWell(onTap: () => context.push('/house')))),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final n in ready) LineRow(icon: LucideIcons.landmark, title: n.detail('title')!, hint: switch (noteText(n)!.$2) { final source? => t.source(source), null => null }, onTap: () => context.push('/note/${n.id}')),
        for (final n in waiting) LineRow(icon: LucideIcons.hourglass, title: n.detail('title')!, hint: t.waitingAdvisers),
        LineRow(icon: LucideIcons.quote, title: t.proverbs, hint: content.kind('proverb').isEmpty ? t.waitingAdvisers : null, last: true, onTap: content.kind('proverb').isEmpty ? null : () => context.push('/proverbs')),
      ],
    );
  }
}

class NoteScreen extends ConsumerWidget {
  const NoteScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final note = ref.watch(contentProvider).items[id], text = note == null ? null : noteText(note);
    if (text == null) return const NotFound(area: Area.culture);
    final words = [for (final w in (note!.detail('harari_words_to_teach') ?? '').split(RegExp('[;,፣፤\n]'))) if (w.trim().isNotEmpty) w.trim()];
    final content = ref.watch(contentProvider);
    return AppPage(
      area: Area.culture,
      title: '',
      actions: [
        Builder(
          builder: (context) => IconButton(
            tooltip: context.t.share,
            onPressed: () {
              final box = context.findRenderObject()! as RenderBox;
              ref.read(phoneProvider).shareText('${note.detail('title')}\n\n${text.$1}${switch (text.$2) { final source? => '\n\n${context.t.source(source)}', null => '' }}', box.localToGlobal(Offset.zero) & box.size);
            },
            icon: Icon(LucideIcons.share2, color: context.look.a.on),
          ),
        ),
      ],
      wall: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Builder(
            builder: (context) {
              final a = context.lookOf(Area.culture).a;
              return Row(spacing: 8, children: [for (var i = 0; i < 5; i++) Gate(size: 44, colour: a.on, inside: a.wall)]);
            },
          ),
          Text(note.detail('title')!, style: Type.display),
        ],
      ),
      children: [Text(text.$1, style: context.type.titleMedium), const SizedBox(height: 12), if (text.$2 case final source?) Text(context.t.source(source), style: context.type.bodySmall), if (words.isNotEmpty) Heading(context.t.harariWords), for (final w in words) if (content.wordFor(withoutRemark(w)) case final word?) ItemRow(word) else Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: mixedText(w, style: context.type.titleMedium))],
    );
  }
}

class ProverbsScreen extends ConsumerWidget {
  const ProverbsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    area: Area.culture,
    title: context.t.proverbs,
    children: [
      for (final p in ref.watch(contentProvider).kind('proverb'))
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Note(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [Row(children: [Expanded(child: Harari(p, size: 22)), SoundButton(p)]), for (final (label, key) in [(context.t.literalMeaning, 'literal_meaning'), (context.t.whatItTeaches, 'what_it_teaches'), (context.t.whenToSayIt, 'when_to_say_it')]) if (p.detail(key) case final text?) Fact(label, Text(text))],
            ),
          ),
        ),
    ],
  );
}
