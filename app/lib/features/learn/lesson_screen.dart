import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';

import '../../core/parts.dart';
import 'engine.dart';
import 'speak.dart';

/// Runs one lesson. A missed step comes back at the end, and nobody loses a turn.
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen(this.id, {super.key, this.random});
  final String id;
  final Random? random;
  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

enum _Result { right, close, notYet }

class _LessonScreenState extends ConsumerState<LessonScreen> {
  late final Lesson? _lesson = findLesson(ref.read(contentProvider), widget.id);
  late final String _language = ref.read(learnerProvider).language;
  late final List<LessonStep> _steps = _lesson == null ? [] : _chosen(stepsFor(_lesson, ref.read(contentProvider), _language, random: widget.random));

  /// Leaves out what the learner turned off in the settings.
  List<LessonStep> _chosen(List<LessonStep> steps) {
    final s = ref.read(learnerProvider);
    return [for (final step in steps) if (s.speaks || step is! SpeakStep) s.listens ? step : step.quiet];
  }

  /// For now only: the next lesson asks to listen again.
  void _cannotListen() => setState(() {
    for (var i = _at; i < _steps.length; i++) {
      _steps[i] = _steps[i].quiet;
    }
  });
  late final DateTime _start = ref.read(clockProvider)();
  late final int _asked = _steps.where((s) => s.item != null).length;
  final Map<String, bool> _first = {};
  int _at = 0, _done = 0;
  _Result? _result;
  bool _finished = false;

  // The answer being given.
  Item? _picked;
  final List<int> _built = [];
  final _typed = TextEditingController();

  LessonStep get _step => _steps[_at];

  @override
  void initState() {
    super.initState();
    _start;
    _playIfListening();
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _playIfListening() {
    if (_steps.isEmpty) return;
    if (_step case PickStep(listen: true, :final item) || TypeStep(listen: true, :final item)) unawaited(SoundButton.play(ref, item));
  }

  void _answer(_Result result) {
    final item = _step.item!, right = result != _Result.notYet;
    HapticFeedback.selectionClick();
    setState(() {
      _result = result;
      _first.putIfAbsent(item.id, () => right);
      // A missed step comes back at the end. Tests ask each word once.
      if (!right && _lesson!.kind != LessonKind.test) _steps.add(_step);
    });
  }

  void _check() {
    switch (_step) {
      case PickStep(:final item) || DialogueStep(:final item):
        _answer(_picked!.id == item.id ? _Result.right : _Result.notYet);
      case BuildStep(:final item, :final tiles):
        _answer(_built.map((i) => tiles[i]).join(' ') == item.ethiopic ? _Result.right : _Result.notYet);
      case TypeStep(:final item):
        FocusScope.of(context).unfocus();
        _answer(switch (checkTyped(item, _typed.text)) { Typed.right => _Result.right, Typed.close => _Result.close, Typed.wrong => _Result.notYet });
      case MeetStep() || MatchStep() || TraceStep() || SpeakStep():
        _next();
    }
  }

  void _next() {
    if (_at + 1 == _steps.length) {
      unawaited(_finish());
      return;
    }
    setState(() {
      _at++;
      _done++;
      _result = null;
      _picked = null;
      _built.clear();
      _typed.clear();
    });
    _playIfListening();
  }

  int get _rightFirst => _first.values.where((v) => v).length;

  Future<void> _finish() async {
    final lesson = _lesson!, learner = ref.read(learnerProvider.notifier), spent = ref.read(clockProvider)().difference(_start);
    if (lesson.kind == LessonKind.test) {
      if (_rightFirst >= testPass(_asked)) {
        for (final l in lessonsOf(ref.read(contentProvider), lesson.unit!)) {
          await learner.finishLesson(l.id, const {}, Duration.zero);
        }
      }
      await learner.addTime(spent);
    } else {
      await learner.finishLesson(lesson.id, {if (lesson.kind == LessonKind.words) for (final w in lesson.items) w.id: _first[w.id] ?? true}, spent);
    }
    if (mounted) setState(() => _finished = true);
  }

  Future<void> _leave() async {
    final t = context.t;
    if (_done == 0 && _result == null) return context.closeLesson();
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.leaveTitle),
        content: Text(t.leaveBody),
        actions: [TextButton(onPressed: () => Navigator.pop(context, true), child: Text(t.leave)), FilledButton(onPressed: () => Navigator.pop(context, false), child: Text(t.stay))],
      ),
    );
    if ((leave ?? false) && mounted) context.closeLesson();
  }

  @override
  Widget build(BuildContext context) {
    if (_steps.isEmpty) return const NotFound(area: Area.learn);
    if (_finished) return _summary(context);
    final t = context.t, step = _step;
    final (title, body) = _body(context, step);
    final ready = switch (step) {
      PickStep() || DialogueStep() => _picked != null,
      BuildStep() => _built.isNotEmpty,
      TypeStep() => _typed.text.trim().isNotEmpty,
      _ => true,
    };
    // Matching, tracing and speaking move on by themselves.
    final ownButton = step is MatchStep || step is TraceStep || step is SpeakStep;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_leave());
      },
      child: AppPage(
        area: Area.learn,
        plain: true,
        back: false,
        wall: Row(
          spacing: 8,
          children: [
            Transform.translate(offset: const Offset(-12, 0), child: IconButton(tooltip: t.close, onPressed: _leave, icon: const Icon(LucideIcons.x))),
            Expanded(child: Weave(_done, _steps.length, quiet: true)),
            Text(t.stepOf(_at + 1, _steps.length), style: Type.small),
          ],
        ),
        foot: _result != null
            ? _Feedback(_result!, step.item!, _language, comesBack: _lesson!.kind != LessonKind.test, onNext: _next)
            : ownButton
            ? null
            : FilledButton(onPressed: ready ? _check : null, child: Text(step is MeetStep ? t.continueLabel : t.check)),
        children: [Semantics(header: true, child: Text(title, style: context.type.titleLarge)), const SampleTag(), const SizedBox(height: 8), ...body],
      ),
    );
  }

  (String, List<Widget>) _body(BuildContext context, LessonStep step) {
    final t = context.t;
    return switch (step) {
      MeetStep(:final items) => (
        switch (_lesson!.kind) { LessonKind.letters => t.newLetters, LessonKind.dialogue => t.readDialogue, _ => t.newWords },
        [
          if (_lesson.kind == LessonKind.letters)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final l in items)
                  Container(
                    width: 96,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(color: context.look.a.tint, borderRadius: BorderRadius.circular(12)),
                    child: Column(children: [harariText(l.ethiopic, size: 40), latinText(l.latin), SoundButton(l, filled: false)]),
                  ),
              ],
            )
          else
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Note(
                  tint: item.detail('speaker') == 'B',
                  child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Harari(item, size: item.kind == 'word' ? 32 : 20), Meaning(item, style: context.type.titleMedium)])), SoundButton(item)]),
                ),
              ),
        ],
      ),
      PickStep(:final item, :final choices, :final toHarari, :final listen) => (
        listen ? t.whatHear : item.kind == 'letter' ? (toHarari ? t.whichLetter : t.whichSound) : (toHarari ? t.whichWord : t.whatMeans),
        [
          if (listen)
            Center(child: Row(mainAxisSize: MainAxisSize.min, spacing: 12, children: [SoundButton(item, size: 96), SoundButton(item, slow: true, filled: false)]))
          else if (toHarari)
            item.kind == 'letter' ? latinText(item.latin, style: context.type.displaySmall) : Meaning(item, style: context.type.displaySmall)
          else
            Row(spacing: 12, children: [SoundButton(item), Expanded(child: item.kind == 'letter' ? harariText(item.ethiopic, size: 48) : Harari(item, size: 36))]),
          const SizedBox(height: 20),
          for (final c in choices)
            Option(
              chosen: _picked == c,
              state: _result == null ? null : c.id == item.id ? true : _picked == c ? false : null,
              onTap: _result == null ? () => setState(() => _picked = c) : null,
              child: toHarari ? harariText(c.ethiopic) : item.kind == 'letter' ? latinText(c.latin) : Meaning(c),
            ),
          if (listen && _result == null) _cannotListenButton(t),
        ],
      ),
      MatchStep(:final items) => (t.matchPairs, [_Match(items, key: ValueKey(_at), random: widget.random, onDone: _next)]),
      BuildStep(:final item, :final tiles) => (
        t.buildSentence,
        [
          Text('“${item.meaning(_language)}”', style: context.type.titleMedium),
          const SizedBox(height: 16),
          Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.look.c.control, width: 2))),
            child: _built.isEmpty
                ? Align(alignment: Alignment.bottomLeft, child: Text(t.tapWords, style: context.type.bodySmall))
                : Wrap(spacing: 8, runSpacing: 8, children: [for (final i in _built) Tile(tiles[i], onTap: _result == null ? () => setState(() => _built.remove(i)) : null)]),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [for (final (i, tile) in tiles.indexed) Tile(tile, gone: _built.contains(i), onTap: _result == null && !_built.contains(i) ? () => setState(() => _built.add(i)) : null)],
          ),
        ],
      ),
      TypeStep(:final item, :final listen) => (
        listen ? t.typeHear : t.typeWord,
        [
          if (listen) Row(spacing: 12, children: [SoundButton(item, size: 64), SoundButton(item, slow: true, filled: false)]) else Meaning(item, style: context.type.displaySmall),
          const SizedBox(height: 16),
          FieldName(listen ? t.typeHear : t.typeWord, child: TextField(controller: _typed, enabled: _result == null, autocorrect: false, enableSuggestions: false, style: const TextStyle(fontSize: 22), onChanged: (_) => setState(() {}), onSubmitted: (_) => _result == null && _typed.text.trim().isNotEmpty ? _check() : null)),
          const SizedBox(height: 8),
          Text(t.typeHint, style: context.type.bodySmall),
          if (listen && _result == null) _cannotListenButton(t),
        ],
      ),
      SpeakStep(:final word) => (t.sayIt, [SpeakPad(word, key: ValueKey(_at), onDone: _next)]),
      TraceStep(:final item) => (t.traceLetter, [_Trace(item, key: ValueKey(_at), onDone: _next)]),
      DialogueStep(:final before, :final item, :final choices) => (
        t.yourTurn,
        [
          for (final line in before.length > 3 ? before.sublist(before.length - 3) : before) _Bubble(line),
          const SizedBox(height: 8),
          Text('“${item.meaning(_language)}”', style: context.type.titleMedium),
          const SizedBox(height: 12),
          for (final c in choices)
            Option(chosen: _picked == c, state: _result == null ? null : c.id == item.id ? true : _picked == c ? false : null, onTap: _result == null ? () => setState(() => _picked = c) : null, child: harariText(c.ethiopic, size: 18)),
        ],
      ),
    };
  }

  Widget _cannotListenButton(Texts t) => Center(child: TextButton(onPressed: _cannotListen, child: Text(t.cannotListen)));

  Widget _summary(BuildContext context) {
    final t = context.t, s = ref.watch(learnerProvider), test = _lesson!.kind == LessonKind.test, passed = _rightFirst >= testPass(_asked), streak = s.streak(ref.read(clockProvider)());
    final title = test ? (passed ? t.testPassed : t.testNotPassed) : _lesson.kind == LessonKind.words ? t.basketGrew(_lesson.items.length) : t.lessonFinished;
    return AppPage(
      area: Area.learn,
      plain: true,
      back: false,
      foot: FilledButton(onPressed: () => context.closeLesson(), child: Text(t.continueLabel)),
      children: [
        const SizedBox(height: 16),
        Center(child: Basket(test ? _rightFirst / max(1, _asked) : ((s.wordCount % 50) / 50).clamp(.08, 1), size: 200)),
        const SizedBox(height: 24),
        Semantics(header: true, liveRegion: true, child: Text(title, style: context.type.displaySmall, textAlign: TextAlign.center)),
        const SizedBox(height: 20),
        if (test)
          Text(t.testResult(_rightFirst, _asked), textAlign: TextAlign.center)
        else ...[
          IntrinsicHeight(
            child: Row(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_first.isNotEmpty) Expanded(child: _Figure(t.stepOf(_rightFirst, _first.length), t.firstTry)),
                Expanded(child: _Figure(t.daysInRow(max(1, streak)), t.inARow)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_lesson.kind == LessonKind.words) Text(t.comeBackTomorrow, textAlign: TextAlign.center, style: TextStyle(color: context.look.c.muted)),
        ],
      ],
    );
  }
}

extension on BuildContext {
  void closeLesson() => canPop() ? pop() : go('/learn');
}

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.label);
  final String value, label;
  @override
  Widget build(BuildContext context) => Note(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(value, style: context.type.titleLarge, textAlign: TextAlign.center), Text(label, style: context.type.bodySmall, textAlign: TextAlign.center)]));
}

class _Feedback extends StatelessWidget {
  const _Feedback(this.result, this.item, this.language, {required this.comesBack, required this.onNext});
  final _Result result;
  final Item item;
  final String language;
  final bool comesBack;
  final VoidCallback onNext;
  @override
  Widget build(BuildContext context) {
    final t = context.t, c = context.look.c, right = result != _Result.notYet, ink = right ? c.successInk : c.errorInk;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: right ? c.successTint : c.errorTint, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(spacing: 8, children: [Icon(right ? LucideIcons.check : LucideIcons.x, color: ink), Expanded(child: Text(right ? t.answerRight : t.answerNotYet, style: Type.title.copyWith(color: ink)))]),
            if (result == _Result.close) Text(t.answerClose),
            if (result == _Result.notYet) Text(t.theAnswerIs),
            if (result != _Result.right)
              Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [harariText(item.ethiopic, size: 20), if (item.latin.isNotEmpty) latinText(item.latin), if (item.kind != 'letter') Text(item.meaning(language), style: const TextStyle(fontWeight: FontWeight.w600))]),
            if (!right && comesBack) Text(t.comesBack, style: Type.small),
            FilledButton(autofocus: true, style: FilledButton.styleFrom(backgroundColor: right ? c.success : c.error, foregroundColor: c.onFeedback), onPressed: onNext, child: Text(right ? t.continueLabel : t.gotIt)),
          ],
        ),
      ),
    );
  }
}

class Tile extends StatelessWidget {
  const Tile(this.text, {super.key, this.gone = false, this.chosen = false, this.wrong = false, this.harari = true, required this.onTap});
  final String text;
  final bool gone, chosen, wrong, harari;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final l = context.look;
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: chosen,
      child: Material(
        color: gone ? l.c.surface : wrong ? l.c.errorTint : chosen ? l.a.tint : l.c.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: gone ? l.c.surface : wrong ? l.c.error : chosen ? l.a.ink : l.c.control, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52, minWidth: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Center(widthFactor: 1, heightFactor: 1, child: harari ? harariText(text, size: 20, centre: true, colour: gone ? l.c.muted.withValues(alpha: .4) : null) : Text(text, textAlign: TextAlign.center, style: TextStyle(color: gone ? l.c.muted.withValues(alpha: .4) : null))),
          ),
        ),
      ),
    );
  }
}

class _Match extends ConsumerStatefulWidget {
  const _Match(this.items, {super.key, required this.onDone, this.random});
  final List<Item> items;
  final Random? random;
  final VoidCallback onDone;
  @override
  ConsumerState<_Match> createState() => _MatchState();
}

class _MatchState extends ConsumerState<_Match> {
  late final List<Item> _right = [...widget.items]..shuffle(widget.random);
  final Set<Item> _matched = {};
  Item? _a, _b;
  bool _wrong = false;

  /// Said in words too, because a colour alone tells some people nothing.
  bool? _last;

  Future<void> _tap({Item? a, Item? b}) async {
    if (_wrong) return;
    setState(() {
      _a = a ?? _a;
      _b = b ?? _b;
    });
    if (_a == null || _b == null) return;
    if (_a == _b) {
      setState(() {
        _matched.add(_a!);
        _last = true;
        _a = _b = null;
      });
      return;
    }
    setState(() {
      _wrong = true;
      _last = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() {
        _wrong = false;
        _a = _b = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(learnerProvider).language;
    Widget tile(Item i, String text, {required bool left}) {
      final chosen = (left ? _a : _b) == i, gone = _matched.contains(i);
      return Tile(text, harari: left, gone: gone, chosen: chosen, wrong: chosen && _wrong, onTap: gone ? null : () => _tap(a: left ? i : null, b: left ? null : i));
    }

    final t = context.t, c = context.look.c, ink = _last ?? true ? c.successInk : c.errorInk;
    return Column(
      children: [
        Semantics(
          liveRegion: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: MediaQuery.textScalerOf(context).scale(32)),
            child: _last == null ? null : Row(spacing: 8, children: [Icon(_last! ? LucideIcons.check : LucideIcons.x, size: 20, color: ink), Expanded(child: Text(_last! ? t.answerRight : t.answerNotYet, style: Type.small.copyWith(color: ink)))]),
          ),
        ),
        for (var i = 0; i < _right.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Expanded(child: tile(widget.items[i], widget.items[i].ethiopic, left: true)),
                  Expanded(child: tile(_right[i], _right[i].kind == 'letter' ? _right[i].latin : _right[i].meaning(language), left: false)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: _matched.length == widget.items.length ? widget.onDone : null, child: Text(t.continueLabel))),
      ],
    );
  }
}

class _Trace extends StatefulWidget {
  const _Trace(this.item, {super.key, required this.onDone});
  final Item item;
  final VoidCallback onDone;
  @override
  State<_Trace> createState() => _TraceState();
}

class _TraceState extends State<_Trace> {
  final List<List<Offset>> _lines = [];
  @override
  Widget build(BuildContext context) {
    final t = context.t, l = context.look, side = min(MediaQuery.sizeOf(context).width - 40, MediaQuery.sizeOf(context).height * .45).clamp(160.0, 420.0);
    return Column(
      spacing: 12,
      children: [
        Row(children: [Expanded(child: latinText(widget.item.latin, style: context.type.titleLarge)), SoundButton(widget.item)]),
        Semantics(
          label: '${t.traceLetter}: ${widget.item.latin}',
          child: Container(
            key: const ValueKey('trace'),
            width: side,
            height: side,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(border: Border.all(color: l.c.control, width: 2), borderRadius: BorderRadius.circular(12)),
            // An eager recogniser, so drawing never scrolls the page.
            child: Listener(
              onPointerDown: (e) => setState(() => _lines.add([e.localPosition])),
              onPointerMove: (e) => setState(() => _lines.last.add(e.localPosition)),
              child: GestureDetector(
                onVerticalDragUpdate: (_) {},
                onHorizontalDragUpdate: (_) {},
                behavior: HitTestBehavior.opaque,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ExcludeSemantics(child: FittedBox(child: Padding(padding: const EdgeInsets.all(8), child: harariText(widget.item.ethiopic, size: 200, colour: l.c.line)))),
                    CustomPaint(painter: _LinesPainter([for (final line in _lines) [...line]], l.a.ink)),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Someone who uses a screen reader may go on without drawing.
        Text(t.traceHint, style: context.type.bodySmall, textAlign: TextAlign.center),
        Row(
          spacing: 12,
          children: [
            Expanded(child: OutlinedButton(onPressed: _lines.isEmpty ? null : () => setState(_lines.clear), child: Text(t.clear))),
            Expanded(child: FilledButton(onPressed: _lines.isEmpty && !MediaQuery.accessibleNavigationOf(context) ? null : widget.onDone, child: Text(t.done))),
          ],
        ),
      ],
    );
  }
}

class _LinesPainter extends CustomPainter {
  _LinesPainter(this.lines, this.colour);
  final List<List<Offset>> lines;
  final Color colour;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = colour..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    for (final line in lines) {
      canvas.drawPath(Path()..addPolygon(line.length == 1 ? [line.first, line.first + const Offset(.1, 0)] : line, false), paint);
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) => true;
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.line);
  final Item line;
  @override
  Widget build(BuildContext context) {
    final mine = line.detail('speaker') == 'B', l = context.look;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: 10, left: mine ? 48 : 0, right: mine ? 0 : 48),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: mine ? l.a.wall : l.c.surface, borderRadius: BorderRadius.circular(12)),
        child: DefaultTextStyle.merge(style: TextStyle(color: mine ? l.a.on : l.c.text), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [harariText(line.ethiopic, size: 18), Meaning(line, style: Type.small)])),
      ),
    );
  }
}
