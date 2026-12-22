import '../../core/parts.dart';
import 'engine.dart';

String lessonTitle(BuildContext context, Lesson lesson, String language) => switch (lesson.kind) {
  LessonKind.words => lesson.items.take(3).map((w) => w.meaning(language)).join(', '),
  LessonKind.letters => lesson.items.map((l) => l.ethiopic).join(' '),
  LessonKind.dialogue => '${context.t.dialogueLesson}: ${lesson.items.first.meaning(language)}',
  LessonKind.test => context.t.takeTest,
};

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, s = ref.watch(learnerProvider), content = ref.watch(contentProvider), now = ref.watch(clockProvider)();
    final next = nextLesson(content, s.finished), due = s.due(now).length, streak = s.streak(now);
    final unitLessons = next == null ? const <Lesson>[] : lessonsOf(content, next.unit!);
    final unitsDone = content.units.where((u) => lessonsOf(content, u).every((l) => s.finished.contains(l.id))).length;
    final word = content.wordOf(now);
    final rows = letterLessons(content);
    final nextRow = rows.where((l) => !s.finished.contains(l.id)).firstOrNull;
    return AppPage(
      area: Area.learn,
      title: next == null ? t.allFinished : t.unitTitle(next.unit!.id),
      actions: [
        if (streak > 0)
          Semantics(
            label: '${t.daysInRow(streak)} ${t.inARow}',
            excludeSemantics: true,
            child: Padding(padding: const EdgeInsets.only(right: 4), child: Row(spacing: 4, children: [const Icon(LucideIcons.flame, size: 20), Text('$streak', style: Type.heading)])),
          ),
        IconButton(tooltip: t.searchHint, onPressed: () => context.go('/dictionary?find=1'), icon: Icon(LucideIcons.search, color: context.lookOf(Area.learn).a.on)),
      ],
      wall: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (next == null) Text(t.allFinishedHint) else ...[
            Text('${t.lessonNumber(next.number)}. ${t.aboutMinutes(6)}'),
            Row(spacing: 10, children: [Expanded(child: Weave(unitLessons.where((l) => s.finished.contains(l.id)).length, unitLessons.length, onWall: true, quiet: true)), Text(t.stepOf(unitLessons.where((l) => s.finished.contains(l.id)).length, unitLessons.length), style: Type.small)]),
            Builder(
              builder: (context) => FilledButton(
                style: FilledButton.styleFrom(backgroundColor: context.look.a.on, foregroundColor: context.look.a.wall),
                onPressed: () => context.push('/lesson/${next.id}'),
                child: Text(s.finished.isEmpty ? t.startLesson : t.continueLesson),
              ),
            ),
          ],
        ],
      ),
      children: [
        LineRow(
          lead: Basket(due == 0 ? 1 : 1 - (due / 40).clamp(0, 1), size: 56),
          title: due == 0 ? t.nothingToReview : t.wordsToReview(due),
          hint: due == 0 ? t.nothingToReviewHint : t.aboutMinutes((due / 4).ceil()),
          onTap: due == 0 ? null : () => context.push('/review'),
        ),
        const SizedBox(height: 16),
        if (word != null)
          Note(
            child: Semantics(
              container: true,
              button: true,
              child: InkWell(
                onTap: () => context.push('/word/${word.id}'),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.wordOfDay, style: context.type.bodySmall), Harari(word, size: 32), Meaning(word), const SampleTag()]),
                    ),
                    SoundButton(word),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        LineRow(icon: LucideIcons.landmark, title: t.yourJourney, hint: t.unitsDone(unitsDone, content.units.length), onTap: () => context.push('/journey')),
        LineRow(icon: LucideIcons.type, title: t.scriptTitle, hint: t.scriptHint, last: true, onTap: () => context.push(nextRow == null ? '/alphabet' : '/letters')),
      ],
    );
  }
}

class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, s = ref.watch(learnerProvider), content = ref.watch(contentProvider);
    final current = nextLesson(content, s.finished)?.unit;
    return AppPage(
      area: Area.learn,
      title: t.journeyTitle,
      wall: Text(t.journeyBody),
      children: [
        for (final (i, unit) in content.units.indexed)
          _Stop(unit, right: i.isOdd, last: i == content.units.length - 1, open: isOpen(content, unit, s.finished), now: unit == current, done: lessonsOf(content, unit).where((l) => s.finished.contains(l.id)).length, total: lessonsOf(content, unit).length),
      ],
    );
  }
}

/// One stop on the way, joined to the next by a path that turns like the alleys.
class _Stop extends StatelessWidget {
  const _Stop(this.unit, {required this.right, required this.last, required this.open, required this.now, required this.done, required this.total});
  final Unit unit;
  final bool right, last, open, now;
  final int done, total;
  @override
  Widget build(BuildContext context) {
    final l = context.look, t = context.t, complete = done == total;
    final mark = Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: open ? l.a.ink : l.c.bg,
        border: Border.all(color: l.a.ink, width: 3),
        borderRadius: now ? const BorderRadius.vertical(top: Radius.circular(30), bottom: Radius.circular(8)) : BorderRadius.circular(12),
      ),
      child: Icon(complete ? LucideIcons.check : open ? LucideIcons.play : LucideIcons.lock, color: open ? l.c.bg : l.a.ink),
    );
    final text = Expanded(
      child: Column(
        crossAxisAlignment: right ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [Text(t.unitTitle(unit.id), style: context.type.titleMedium, textAlign: right ? TextAlign.end : null), Text(complete ? t.complete : t.lessonsDone(done, total), style: context.type.bodySmall)],
      ),
    );
    return CustomPaint(
      painter: last ? null : _PathPainter(l.c.line, right),
      child: Semantics(
        container: true,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push('/unit/${unit.id}'),
          child: Padding(padding: const EdgeInsets.only(bottom: 40), child: Row(spacing: 14, children: right ? [text, mark] : [mark, text])),
        ),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.colour, this.right);
  final Color colour;
  final bool right;
  @override
  void paint(Canvas canvas, Size size) {
    final from = right ? size.width - 30 : 30.0, to = size.width - from, turn = size.height - 20;
    canvas.drawPath(
      Path()..moveTo(from, 40)..lineTo(from, turn)..lineTo(to, turn)..lineTo(to, size.height + 20),
      Paint()..color = colour..style = PaintingStyle.stroke..strokeWidth = 16,
    );
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.colour != colour || old.right != right;
}

class UnitScreen extends ConsumerWidget {
  const UnitScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), unit = content.units.where((u) => u.id == id).firstOrNull;
    if (unit == null) return NotFound(area: Area.learn);
    final t = context.t, s = ref.watch(learnerProvider), lessons = lessonsOf(content, unit), open = isOpen(content, unit, s.finished);
    final next = lessons.where((l) => !s.finished.contains(l.id)).firstOrNull;
    return AppPage(
      area: Area.learn,
      title: t.unitTitle(unit.id),
      wall: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [Text(t.unitAim(unit.id)), Weave(lessons.where((l) => s.finished.contains(l.id)).length, lessons.length, onWall: true)],
      ),
      foot: next == null
          ? null
          : FilledButton(onPressed: () => context.push(open ? '/lesson/${next.id}' : '/lesson/${unit.id}-test'), child: Text(open ? '${s.finished.isEmpty ? t.startLesson : t.continueLesson}: ${t.lessonNumber(next.number)}' : t.takeTest, textAlign: TextAlign.center)),
      children: [
        if (!open) Padding(padding: const EdgeInsets.only(bottom: 8), child: Note(tint: true, child: Text(t.finishBefore))),
        for (final lesson in lessons) LessonRow(lesson, title: lessonTitle(context, lesson, s.language), open: open, done: s.finished.contains(lesson.id)),
      ],
    );
  }
}

class LessonRow extends StatelessWidget {
  const LessonRow(this.lesson, {super.key, required this.title, required this.open, required this.done});
  final Lesson lesson;
  final String title;
  final bool open, done;
  @override
  Widget build(BuildContext context) => LineRow(
    lead: Semantics(label: done ? context.t.complete : null, enabled: open ? null : false, child: Swatch(done ? LucideIcons.check : open ? LucideIcons.play : LucideIcons.lock, solid: open && !done)),
    title: title,
    hint: context.t.lessonNumber(lesson.number),
    onTap: open ? () => context.push('/lesson/${lesson.id}') : null,
  );
}

class LettersScreen extends ConsumerWidget {
  const LettersScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(learnerProvider), rows = letterLessons(ref.watch(contentProvider));
    return AppPage(
      area: Area.learn,
      title: context.t.scriptTitle,
      wall: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [Text(context.t.scriptHint), Weave(rows.where((l) => s.finished.contains(l.id)).length, rows.length, onWall: true)]),
      children: [for (final row in rows) LessonRow(row, title: lessonTitle(context, row, s.language), open: true, done: s.finished.contains(row.id))],
    );
  }
}
