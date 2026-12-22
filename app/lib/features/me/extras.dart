import '../../core/ahead.dart';
import '../../core/parts.dart';
import '../../core/phone.dart';

/// The gates to choose from: name, wall and gate colour. The same list is in app/tool/icons.mjs.
const gates = [('teal', Color(0xFF00776B), Color(0xFFFFFFFF)), ('pink', Color(0xFFB3206A), Color(0xFFFFFFFF)), ('saffron', Color(0xFFF5B21A), Color(0xFF1B1A17)), ('clay', Color(0xFFBF431D), Color(0xFFFFFFFF)), ('blue', Color(0xFF3F4DA8), Color(0xFFFFFFFF)), ('night', Color(0xFF14171A), Color(0xFFF5B21A))];

class IconScreen extends ConsumerStatefulWidget {
  const IconScreen({super.key});
  @override
  ConsumerState<IconScreen> createState() => _IconScreenState();
}

class _IconScreenState extends ConsumerState<IconScreen> {
  late String _picked = _used;
  String get _used => ref.read(learnerProvider).settings['icon'] ?? 'teal';

  @override
  Widget build(BuildContext context) {
    final t = context.t, across = context.bigText ? 1 : 2;
    return AppPage(
      area: Area.me,
      plain: true,
      title: t.appIcon,
      foot: FilledButton(
        onPressed: _picked == _used
            ? null
            : () async {
                final messenger = ScaffoldMessenger.of(context);
                if (await ref.read(phoneProvider).setIcon(_picked)) {
                  await ref.read(learnerProvider.notifier).set('icon', _picked);
                } else {
                  messenger.showSnackBar(SnackBar(content: Text(t.iconNotChanged)));
                }
                if (mounted) setState(() {});
              },
        child: Text(t.useIcon),
      ),
      children: [
        Text(t.appIconBody),
        const SizedBox(height: 16),
        for (var i = 0; i < gates.length; i += across)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              spacing: 12,
              children: [
                for (final (name, wall, gate) in gates.sublist(i, i + across))
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: _picked == name,
                      child: Material(
                        color: context.look.c.bg,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: _picked == name ? context.look.a.ink : context.look.c.line, width: 2)),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => setState(() => _picked = name),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              spacing: 8,
                              children: [
                                Container(width: 92, height: 92, alignment: Alignment.center, decoration: BoxDecoration(color: wall, borderRadius: BorderRadius.circular(22)), child: Gate(size: 60, colour: gate, inside: wall)),
                                Text(t.gateName(name), textAlign: TextAlign.center, style: Type.small.copyWith(fontWeight: _picked == name ? FontWeight.w700 : null)),
                              ],
                            ),
                          ),
                        ),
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

class WidgetScreen extends ConsumerWidget {
  const WidgetScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, phone = ref.watch(phoneProvider), word = ref.watch(contentProvider).wordOf(ref.watch(clockProvider)());
    Future<void> byHand() => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(content: Text(t.addWidgetHow), actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(t.gotIt))]),
    );
    return AppPage(
      area: Area.me,
      plain: true,
      title: t.homeWidget,
      foot: FilledButton(
        onPressed: () async {
          if (!await phone.addWidget() && context.mounted) await byHand();
        },
        child: Text(t.addWidget),
      ),
      children: [
        Text(t.homeWidgetBody),
        const SizedBox(height: 20),
        if (word != null) ...[
          // A picture of the widget, so its text grows only a little.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Column(spacing: 16, children: [_Preview(word), _Preview(word, wide: true)]),
          ),
        ],
      ],
    );
  }
}

/// Looks like the two sizes on the home screen, which are drawn by the phone itself.
class _Preview extends ConsumerWidget {
  const _Preview(this.word, {this.wide = false});
  final Item word;
  final bool wide;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, s = ref.watch(learnerProvider), l = context.lookOf(Area.dictionary), due = s.due(ref.watch(clockProvider)()).length;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ref.watch(contentProvider).isSample) Text(t.sampleLetters, style: Type.caption),
        harariText(word.ethiopic, size: wide ? 40 : 34, weight: FontWeight.w700),
        if (s.reading != Reading.hidden) Text(word.latin, style: Type.small),
        Text(word.meaning(s.language), style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
    return Container(
      width: wide ? null : 164,
      constraints: const BoxConstraints(minHeight: 164),
      padding: const EdgeInsets.all(16),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(color: wide ? l.c.surface : l.a.wall, borderRadius: BorderRadius.circular(20)),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: wide ? l.c.text : l.a.on),
        child: wide
            ? Row(
                spacing: 16,
                children: [
                  Expanded(child: text),
                  SizedBox(width: 88, child: Column(children: [const ExcludeSemantics(child: InArea(Area.dictionary, child: Basket(1, size: 80))), if (due > 0) Text(t.wordsToReview(due), textAlign: TextAlign.center, style: Type.caption)])),
                ],
              )
            : text,
      ),
    );
  }
}

/// Reminders are off until the learner turns them on, and never come after nine in the evening.
class ReminderRow extends ConsumerWidget {
  const ReminderRow({super.key});

  Future<void> _change(BuildContext context, WidgetRef ref, {required bool on}) async {
    final learner = ref.read(learnerProvider.notifier), phone = ref.read(phoneProvider), messenger = ScaffoldMessenger.of(context), t = context.t;
    if (!on) return learner.set('reminder', '');
    final now = reminderTime(ref.read(learnerProvider));
    final time = await showTimePicker(context: context, initialTime: TimeOfDay(hour: now?.$1 ?? 19, minute: now?.$2 ?? 0));
    if (time == null) return;
    if (time.hour < firstHour || time.hour > lastHour || (time.hour == lastHour && time.minute > 0)) {
      messenger.showSnackBar(SnackBar(content: Text(t.reminderLimit)));
      return;
    }
    if (!await phone.askForReminders()) {
      messenger.showSnackBar(SnackBar(content: Text(t.reminderDenied)));
      return;
    }
    await learner.set('reminder', '${time.hour}:${'${time.minute}'.padLeft(2, '0')}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, time = reminderTime(ref.watch(learnerProvider));
    final shown = time == null ? t.reminderOff : t.reminderAt(TimeOfDay(hour: time.$1, minute: time.$2).format(context));
    return MergeSemantics(
      child: LineRow(
        title: t.reminder,
        hint: shown,
        onTap: () => _change(context, ref, on: true),
        end: ExcludeFocus(child: Switch(value: time != null, onChanged: (on) => _change(context, ref, on: on))),
      ),
    );
  }
}
