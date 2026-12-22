import 'dart:async';

import 'package:fsrs/fsrs.dart' show Rating;

import '../../core/parts.dart';

class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, s = ref.watch(learnerProvider), due = s.due(ref.watch(clockProvider)()).length;
    return AppPage(
      area: Area.practice,
      back: false,
      title: due > 0 ? t.wordsToReview(due) : t.practiceTitle,
      wall: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(due > 0 ? t.aboutMinutes((due / 4).ceil()) : s.cards.isEmpty ? t.finishLessonFirst : t.allDoneToday),
          if (due > 0)
            Builder(
              builder: (context) => FilledButton(style: FilledButton.styleFrom(backgroundColor: context.look.a.on, foregroundColor: context.look.a.wall), onPressed: () => context.push('/review'), child: Text(t.startReview)),
            ),
        ],
      ),
      children: [
        if (s.cards.isNotEmpty) LineRow(icon: LucideIcons.refreshCw, title: t.practiseAny, hint: t.wordsCount(s.cards.length), onTap: () => context.push('/review?from=known')),
        if (s.saved.isNotEmpty) LineRow(icon: LucideIcons.bookmark, title: t.practiseSaved, hint: t.wordsCount(s.saved.length), onTap: () => context.push('/review?from=saved')),
        LineRow(icon: LucideIcons.pencil, title: t.traceLetter, hint: t.scriptHint, onTap: () => context.push('/letters')),
        LineRow(icon: LucideIcons.shoppingBasket, title: t.myWords, last: true, onTap: () => context.push('/words')),
      ],
    );
  }
}

/// Remember, look, then say how well you knew it.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, this.from});

  /// Null for words that are due, "saved" or "known" for extra practice.
  final String? from;
  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  static const _atOnce = 20;
  late final List<CardKey> _queue = _collect();
  late final DateTime _start = ref.read(clockProvider)();
  int _at = 0;
  bool _open = false, _saved = false;

  List<CardKey> _collect() {
    final s = ref.read(learnerProvider), items = ref.read(contentProvider).items;
    final keys = switch (widget.from) {
      'saved' => [for (final id in s.saved) (id, 'read')],
      'known' => [...s.cards.keys]..sort((a, b) => s.strength(a.$1).compareTo(s.strength(b.$1))),
      _ => s.due(ref.read(clockProvider)()),
    };
    // A word that was withdrawn from the content is skipped, and its history is kept.
    return keys.where((k) => items.containsKey(k.$1)).take(_atOnce).toList();
  }

  @override
  void initState() {
    super.initState();
    _start;
  }

  Future<void> _rate(Rating rating) async {
    final key = _queue[_at], learner = ref.read(learnerProvider.notifier);
    setState(() {
      if (rating == Rating.again) _queue.add(key);
      _at++;
      _open = false;
    });
    await learner.rate(key, rating);
    if (_at == _queue.length && !_saved) {
      _saved = true;
      await learner.addTime(ref.read(clockProvider)().difference(_start));
    }
  }

  void _close() => context.canPop() ? context.pop() : context.go('/practice');

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (_at == _queue.length) {
      return AppPage(
        area: Area.practice,
        plain: true,
        back: false,
        foot: FilledButton(onPressed: _close, child: Text(t.continueLabel)),
        children: [Empty(LucideIcons.check, _queue.isEmpty ? t.nothingToReview : t.reviewDone, hint: t.nothingToReviewHint)],
      );
    }
    final key = _queue[_at], item = ref.watch(contentProvider).items[key.$1]!, learner = ref.read(learnerProvider.notifier);
    String gap(Rating r) {
      final d = learner.nextGap(key, r);
      return d.inHours >= 24 ? t.gapDays(d.inDays) : d.inHours >= 1 ? t.gapHours(d.inHours) : t.minutes(d.inMinutes < 1 ? 1 : d.inMinutes);
    }

    return AppPage(
      area: Area.practice,
      plain: true,
      back: false,
      wall: Row(
        spacing: 8,
        children: [
          Transform.translate(offset: const Offset(-12, 0), child: IconButton(tooltip: t.close, onPressed: _close, icon: const Icon(LucideIcons.x))),
          Expanded(child: Weave(_at, _queue.length, quiet: true)),
          Text(t.stepOf(_at + 1, _queue.length), style: Type.small),
        ],
      ),
      foot: !_open
          ? FilledButton(
              onPressed: () {
                setState(() => _open = true);
                unawaited(SoundButton.play(ref, item));
              },
              child: Text(t.showMeaning),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                Text(t.howWell, textAlign: TextAlign.center, style: Type.small),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      for (final (rating, label) in [(Rating.again, t.rateAgain), (Rating.hard, t.rateHard), (Rating.good, t.rateGood), (Rating.easy, t.rateEasy)])
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8)),
                            onPressed: () => _rate(rating),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [Text(label, style: Type.small.copyWith(fontWeight: FontWeight.w600), textAlign: TextAlign.center), Text(gap(rating), style: Type.caption, textAlign: TextAlign.center)]),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
      children: [
        Builder(
          builder: (context) => Container(
            constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height * .42),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: context.look.a.tint, borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                const SampleTag(centre: true),
                Harari(item, key: ValueKey(_at), size: item.kind == 'word' ? 48 : 26, weight: FontWeight.w700, centre: true),
                SoundButton(item),
                if (_open) ...[
                  Divider(color: context.look.a.ink, indent: 100, endIndent: 100),
                  Semantics(liveRegion: true, child: Meaning(item, style: context.type.titleLarge, centre: true)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class WordsScreen extends ConsumerStatefulWidget {
  const WordsScreen({super.key});
  @override
  ConsumerState<WordsScreen> createState() => _WordsScreenState();
}

class _WordsScreenState extends ConsumerState<WordsScreen> {
  String _show = 'all';
  @override
  Widget build(BuildContext context) {
    final t = context.t, s = ref.watch(learnerProvider), content = ref.watch(contentProvider);
    final due = {for (final k in s.due(ref.watch(clockProvider)())) k.$1}, known = {for (final k in s.cards.keys) k.$1};
    final ids = switch (_show) { 'due' => due, 'saved' => s.saved, _ => {...known, ...s.saved} };
    final items = [for (final id in ids) ?content.items[id]]..sort((a, b) => a.id.compareTo(b.id));
    final strength = known.isEmpty ? 0.0 : known.map(s.strength).reduce((a, b) => a + b) / known.length;
    return AppPage(
      area: Area.practice,
      title: t.myWords,
      children: [
        Row(spacing: 20, children: [Basket(known.isEmpty ? 0 : (known.length / 100).clamp(.05, 1) * (.5 + strength / 2), size: 110), Expanded(child: Text(t.wordsCount(s.wordCount), style: context.type.displaySmall))]),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final (key, label) in [('all', t.filterAll), ('due', t.filterReview), ('saved', t.filterSaved)]) Pill(label, chosen: _show == key, onTap: () => setState(() => _show = key))]),
        if (items.isEmpty) Empty(LucideIcons.shoppingBasket, t.emptyWords) else const SampleTag(),
        for (final item in items) ItemRow(item, end: known.contains(item.id) ? SizedBox(width: 44, child: Weave((s.strength(item.id) * 4).ceil().clamp(1, 4), 4, height: 8)) : null),
      ],
    );
  }
}
