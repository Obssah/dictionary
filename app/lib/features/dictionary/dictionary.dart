import 'dart:async';
import 'dart:math' show max, min;

import '../../core/parts.dart';

class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key, this.focus = false});
  final bool focus;
  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  final _text = TextEditingController(), _node = FocusNode();
  Timer? _pause;
  List<Hit>? _hits;
  List<Hit> _guesses = const [];
  String _kind = 'all';

  @override
  void initState() {
    super.initState();
    if (widget.focus) _node.requestFocus();
  }

  @override
  void didUpdateWidget(DictionaryScreen old) {
    super.didUpdateWidget(old);
    if (widget.focus && !old.focus) _node.requestFocus();
  }

  @override
  void dispose() {
    _pause?.cancel();
    _text.dispose();
    _node.dispose();
    super.dispose();
  }

  Future<void> _search(String typed) async {
    _pause?.cancel();
    if (typed.trim().isEmpty) {
      return setState(() {
        _hits = null;
        _guesses = const [];
      });
    }
    final content = ref.read(contentProvider), hits = await content.search(typed);
    // An answer that arrives late must not replace a newer one.
    if (!mounted || typed != _text.text) return;
    setState(() {
      _hits = hits;
      _guesses = const [];
    });
    // Looking for spelling slips is slower, so it waits until typing stops.
    if (hits.isEmpty) {
      _pause = Timer(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => _guesses = content.guesses(typed));
      });
    }
  }

  void _set(String text) {
    _text.text = text;
    unawaited(_search(text));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t, content = ref.watch(contentProvider), hits = _hits;
    return AppPage(
      area: Area.dictionary,
      back: false,
      title: hits == null ? t.tabDictionary : null,
      wall: Builder(
        builder: (context) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: FieldName(
            t.searchHint,
            child: TextField(
              controller: _text,
              focusNode: _node,
              onChanged: _search,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              style: context.type.bodyLarge!.copyWith(fontSize: 18),
              decoration: InputDecoration(
                filled: true,
                fillColor: context.look.c.bg,
                // Two lines only while the hint is seen. What is typed has one, and would stand too high.
                hint: ExcludeSemantics(child: Text(t.searchHint, maxLines: _text.text.isEmpty ? 2 : 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).inputDecorationTheme.hintStyle)),
                prefixIcon: Icon(LucideIcons.search, color: context.look.c.text),
                suffixIcon: _text.text.isEmpty ? null : IconButton(tooltip: t.clear, onPressed: () => _set(''), icon: Icon(LucideIcons.x, color: context.look.c.text)),
              ),
            ),
          ),
        ),
      ),
      children: hits == null ? _browse(context, content) : _results(context, content, hits),
    );
  }

  List<Widget> _browse(BuildContext context, Content content) {
    final t = context.t;
    return [
      LineRow(icon: LucideIcons.type, title: t.alphabet, onTap: () => context.push('/alphabet')),
      LineRow(icon: LucideIcons.table2, title: t.verbTables, onTap: () => context.push('/verbs')),
      LineRow(icon: LucideIcons.languages, title: t.grammar, onTap: () => context.push('/grammar')),
      LineRow(icon: LucideIcons.bookmark, title: t.myWords, last: true, onTap: () => context.push('/words')),
      Heading(t.topics),
      Wrap(spacing: 8, runSpacing: 8, children: [for (final u in content.units) if (u.words.isNotEmpty) Pill(t.unitTitle(u.id), onTap: () => context.push('/topic/${u.id}'))]),
    ];
  }

  List<Widget> _results(BuildContext context, Content content, List<Hit> hits) {
    final t = context.t;
    if (hits.isEmpty) {
      return [
        // First, because on a small phone only the top is seen.
        if (_guesses.isNotEmpty) ...[
          Text(t.didYouMean, style: context.type.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final g in _guesses) Pill(g.guess!, onTap: () => _set(g.guess!))]),
          const SizedBox(height: 20),
        ],
        Empty(LucideIcons.search, t.noMatch(_text.text.trim()), hint: t.noMatchHelp),
      ];
    }
    final items = [for (final h in hits) content.items[h.id]!];
    final words = [for (final i in items) if (i.kind == 'word') i], sentences = [for (final i in items) if (i.kind == 'sentence') i];
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [for (final (key, label) in [('all', t.filterAll), ('word', '${t.words} ${words.length}'), ('sentence', '${t.sentences} ${sentences.length}')]) Pill(label, chosen: _kind == key, onTap: () => setState(() => _kind = key))]),
      const SampleTag(),
      if (_kind != 'sentence') for (final w in words) ItemRow(w),
      if (_kind != 'word' && sentences.isNotEmpty) ...[if (_kind == 'all') Heading(t.sentences), for (final s in sentences) ItemRow(s)],
    ];
  }
}

class TopicScreen extends ConsumerWidget {
  const TopicScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(contentProvider).units.where((u) => u.id == id).firstOrNull;
    if (unit == null) return const NotFound(area: Area.dictionary);
    return AppPage(
      area: Area.dictionary,
      title: context.t.unitTitle(id),
      wall: Text(context.t.wordsCount(unit.words.length)),
      children: [const SampleTag(), for (final w in unit.words) ItemRow(w), if (unit.sentences.isNotEmpty) Heading(context.t.sentences), for (final s in unit.sentences) ItemRow(s)],
    );
  }
}

class SaveButton extends ConsumerWidget {
  const SaveButton(this.item, {super.key});
  final Item item;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(learnerProvider.select((s) => s.saved.contains(item.id)));
    return IconButton(tooltip: saved ? context.t.removeWord : context.t.saveWord, isSelected: saved, onPressed: () => ref.read(learnerProvider.notifier).toggleSaved(item.id), icon: Icon(saved ? LucideIcons.bookmarkCheck : LucideIcons.bookmark, color: context.look.a.on));
  }
}

class ShareButton extends StatelessWidget {
  const ShareButton(this.item, {super.key});
  final Item item;
  @override
  Widget build(BuildContext context) => IconButton(tooltip: context.t.shareWord, onPressed: () => context.push('/share/${item.id}'), icon: Icon(LucideIcons.share2, color: context.look.a.on));
}

class ReportLink extends StatelessWidget {
  const ReportLink(this.item, {super.key});
  final Item item;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed: () => context.push('/report/${item.id}'), icon: const Icon(LucideIcons.flag, size: 20), label: Text(context.t.reportProblem))),
  );
}

class WordScreen extends ConsumerWidget {
  const WordScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), word = content.items[id];
    if (word == null) return const NotFound(area: Area.dictionary);
    final t = context.t, language = ref.watch(learnerProvider).language;
    final gender = t.gender(word.gender ?? ''), examples = content.examplesOf(word).take(3).toList();
    final order = [language, ...baseLanguages.where((l) => l != language)];
    final table = content.verbs[word.meaning('en')];
    return InArea(
      Area.dictionary,
      child: AppPage(
        area: Area.dictionary,
        actions: [ShareButton(word), SaveButton(word)],
        title: '',
        wall: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Harari(word, size: 48, weight: FontWeight.w700),
            const SampleTag(),
            const SizedBox(height: 8),
            Builder(builder: (context) => Row(spacing: 8, children: [SoundButton(word, voice: 'f', onWall: true), if (SoundButton.pick(word, slow: true) != null) SoundButton(word, slow: true, onWall: true)])),
          ],
        ),
        children: [
          Wrap(spacing: 8, runSpacing: 8, children: [if (word.partOfSpeech != null) Tag(t.partOfSpeech(word.partOfSpeech!)), if (gender.isNotEmpty) Tag(gender), if (word.tone != null) Tag(t.tone(word.tone!))]),
          const SizedBox(height: 12),
          for (final code in order)
            if (word.meanings[code] != null) _Fact(languageNames.firstWhere((l) => l.$1 == code).$2, Text(word.meanings[code]!, locale: Locale(code), style: code == language ? context.type.titleMedium : null)),
          if (word.plural.isNotEmpty) _Fact(t.plural, harariText(word.plural, size: 18)),
          if (word.variants.isNotEmpty) _Fact(t.otherForms, Text(word.variants.join('\n'))),
          if (table != null) LineRow(icon: LucideIcons.table2, title: t.verbTables, onTap: () => context.push('/verb/${content.verbs.keys.toList().indexOf(word.meaning('en'))}')),
          if (content.canSpeak(word)) LineRow(icon: LucideIcons.mic, title: t.sayIt, hint: t.sayItHint, onTap: () => context.push('/speak/${word.id}')),
          if (examples.isNotEmpty) ...[Heading(t.examples), for (final s in examples) ItemRow(s)],
          ReportLink(word),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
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

/// A sentence, with the meaning of each word when a reviewer has added it.
class SentenceScreen extends ConsumerWidget {
  const SentenceScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), s = content.items[id];
    if (s == null) return const NotFound(area: Area.dictionary);
    final t = context.t, language = ref.watch(learnerProvider).language, literal = s.detail('literal_meaning');
    return AppPage(
      area: Area.dictionary,
      title: '',
      actions: [ShareButton(s), SaveButton(s)],
      wall: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Harari(s, size: 28), const SampleTag()]),
      children: [
        Row(spacing: 12, children: [SoundButton(s), SoundButton(s, slow: true), Expanded(child: Meaning(s, style: context.type.titleMedium))]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [if (s.detail('addressed_to') case final to?) Tag(t.addressedTo(to.replaceAll(' ', '_'))), if (s.tone != null) Tag(t.tone(s.tone!))]),
        const SizedBox(height: 12),
        for (final code in baseLanguages)
          if (code != language && s.meanings[code] != null) _Fact(languageNames.firstWhere((l) => l.$1 == code).$2, Text(s.meanings[code]!, locale: Locale(code))),
        if (literal != null) _Fact(t.literalMeaning, Text(literal)),
        if (s.wordByWord.isNotEmpty) ...[
          Heading(t.wordByWord),
          for (final (word, meaning) in s.wordByWord)
            Builder(
              builder: (context) {
                final entry = content.wordFor(word);
                return LineRow(lead: harariText(word, size: 20), title: meaning, onTap: entry == null ? null : () => context.push('/word/${entry.id}'));
              },
            ),
        ],
        ReportLink(s),
      ],
    );
  }
}

class AlphabetScreen extends ConsumerWidget {
  const AlphabetScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), finished = ref.watch(learnerProvider.select((s) => s.finished));
    return AppPage(
      area: Area.dictionary,
      title: context.t.alphabet,
      wall: Text(context.t.alphabetBody),
      children: [
        LayoutBuilder(
          builder: (context, room) {
            const gap = 6.0;
            final scale = MediaQuery.textScalerOf(context).scale(1), rows = content.letterRows;
            // A whole family on one line if a finger can hit each letter, otherwise four at a time.
            final longest = rows.values.fold(1, (n, row) => max(n, row.length)), fits = (room.maxWidth + gap) ~/ (44 * scale + gap), across = fits >= longest ? longest : min(fits, 4);
            final width = (room.maxWidth - gap * (across - 1)) / across - .01;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final MapEntry(key: family, value: row) in rows.entries)
                  Padding(
                    padding: EdgeInsets.only(bottom: across < row.length ? 20 : gap),
                    child: Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final letter in row)
                          Semantics(
                            button: true,
                            child: Material(
                              color: finished.contains('letters-$family') ? context.lookOf(Area.dictionary).a.tint : context.look.c.surface,
                              borderRadius: BorderRadius.circular(6),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => context.push('/letter/${letter.id}'),
                                child: SizedBox(width: width, height: 58 * scale, child: FittedBox(fit: BoxFit.scaleDown, child: Column(children: [harariText(letter.ethiopic, size: 22), latinText(letter.latin, style: Type.caption)]))),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class LetterScreen extends ConsumerWidget {
  const LetterScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), letter = content.items[id];
    if (letter == null) return const NotFound(area: Area.dictionary);
    final t = context.t, row = content.letterRows[letter.detail('family')]!;
    final words = [for (final w in content.words) if (w.ethiopic.contains(letter.ethiopic)) w].take(3).toList();
    return AppPage(
      area: Area.dictionary,
      plain: true,
      title: t.alphabet,
      foot: FilledButton(onPressed: () => context.push('/lesson/letters-${letter.detail('family')}'), child: Text(t.practiseRow)),
      children: [
        Builder(
          builder: (context) => Row(
            spacing: 20,
            children: [
              Container(
                width: 140,
                height: 170,
                decoration: BoxDecoration(color: context.look.a.wall, borderRadius: const BorderRadius.vertical(top: Radius.circular(70))),
                child: FittedBox(fit: BoxFit.scaleDown, child: harariText(letter.ethiopic, size: 84, colour: context.look.a.on)),
              ),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [latinText(letter.latin, style: context.type.displaySmall), SoundButton(letter)])),
            ],
          ),
        ),
        Heading(t.itsForms),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final l in row) Pill('${l.ethiopic}  ${l.latin}', chosen: l == letter, onTap: () => context.pushReplacement('/letter/${l.id}'))]),
        if (words.isNotEmpty) ...[Heading(t.inAWord), const SampleTag(), for (final w in words) ItemRow(w)],
      ],
    );
  }
}

class VerbsScreen extends ConsumerWidget {
  const VerbsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verbs = ref.watch(contentProvider).verbs;
    return AppPage(
      area: Area.dictionary,
      title: context.t.verbTables,
      children: [
        if (verbs.isEmpty) Empty(LucideIcons.table2, context.t.notAdded),
        for (final (i, MapEntry(key: verb, value: forms)) in verbs.entries.indexed) LineRow(title: verb, lead: harariText(forms.first.ethiopic, size: 20), onTap: () => context.push('/verb/$i')),
      ],
    );
  }
}

class VerbScreen extends ConsumerStatefulWidget {
  const VerbScreen(this.index, {super.key});
  final int index;
  @override
  ConsumerState<VerbScreen> createState() => _VerbScreenState();
}

class _VerbScreenState extends ConsumerState<VerbScreen> {
  String _tense = 'present';
  @override
  Widget build(BuildContext context) {
    final entry = ref.watch(contentProvider).verbs.entries.elementAtOrNull(widget.index);
    if (entry == null) return const NotFound(area: Area.dictionary);
    final t = context.t, forms = [for (final f in entry.value) if (f.detail('tense') == _tense) f];
    return AppPage(
      area: Area.dictionary,
      title: entry.key,
      wall: const SampleTag(),
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: [for (final tense in ['present', 'past', 'command']) Pill(t.tense(tense), chosen: _tense == tense, onTap: () => setState(() => _tense = tense))]),
        const SizedBox(height: 8),
        if (forms.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Text(t.notAdded)),
        for (final f in forms)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.look.c.line))),
            child: Row(
              children: [
                Expanded(flex: 2, child: Text(t.person((f.detail('person') ?? '').replaceAllMapped(RegExp(r'^you \(to an? (\w+)\)$'), (m) => 'you${m[1]}')), style: context.type.bodySmall)),
                Expanded(flex: 4, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Harari(f, size: 20, beside: true), Text(f.meaning('en'), style: context.type.bodySmall)])),
                SoundButton(f, filled: false),
              ],
            ),
          ),
      ],
    );
  }
}

class GrammarScreen extends ConsumerWidget {
  const GrammarScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examples = ref.watch(contentProvider).kind('grammar');
    final groups = <String, List<Item>>{};
    for (final e in examples) {
      (groups[e.detail('category') ?? ''] ??= []).add(e);
    }
    return AppPage(
      area: Area.dictionary,
      title: context.t.grammar,
      wall: Text(context.t.grammarBody),
      children: [
        const SampleTag(),
        if (groups.isEmpty) Empty(LucideIcons.languages, context.t.notAdded),
        for (final MapEntry(key: name, value: items) in groups.entries)
          ExpansionTile(
            title: Text(name, style: context.type.titleMedium),
            tilePadding: EdgeInsets.zero,
            shape: const Border(),
            children: [
              for (final i in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Harari(i, size: 20, beside: true), Meaning(i)])), SoundButton(i, filled: false)]),
                ),
            ],
          ),
      ],
    );
  }
}
