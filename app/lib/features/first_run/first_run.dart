import '../../core/parts.dart';

/// Welcome, language, reason, then script and goal. Under a minute, with no account.
class FirstRun extends ConsumerStatefulWidget {
  const FirstRun({super.key});
  @override
  ConsumerState<FirstRun> createState() => _FirstRunState();
}

class _FirstRunState extends ConsumerState<FirstRun> {
  int _step = 0;
  String? _reason;
  Reading _reading = Reading.always;
  int _goal = 5;

  Future<void> _finish(String to) async {
    final learner = ref.read(learnerProvider.notifier);
    if (_reason != null) await learner.set('reason', _reason!);
    await learner.set('reading', _reading.name);
    await learner.set('goal', '$_goal');
    await learner.set('onboarded', '1');
    if (mounted) context.go(to);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _step--);
      },
      child: _step == 0 ? _welcome(t) : _page(t),
    );
  }

  Widget _welcome(Texts t) => InArea(
    Area.learn,
    child: Builder(
      builder: (context) => Scaffold(
        body: Column(
          children: [
            const Expanded(flex: 4, child: SizedBox(width: double.infinity, child: Alley())),
            Expanded(
              flex: 5,
              child: SafeArea(
                top: false,
                child: Narrow(
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                          children: [Semantics(header: true, child: Text(t.welcomeTitle, style: context.type.displaySmall)), const SizedBox(height: 12), Text(t.welcomeBody, style: TextStyle(color: context.look.c.muted))],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 4,
                          children: [FilledButton(onPressed: () => setState(() => _step = 1), child: Text(t.startLearning)), TextButton(onPressed: () => _finish('/dictionary'), child: Text(t.lookUpFirst))],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _page(Texts t) {
    final settings = ref.watch(learnerProvider);
    final (title, body, children) = switch (_step) {
      1 => (
        t.languageTitle,
        t.languageBody,
        [
          for (final (code, name, hint) in languageNames) Option(chosen: settings.language == code, onTap: () => ref.read(learnerProvider.notifier).set('language', code), child: _label(name, hint)),
        ],
      ),
      2 => (
        t.whyTitle,
        t.whyBody,
        [
          for (final (key, text) in [('family', t.whyFamily), ('live', t.whyLive), ('visit', t.whyVisit), ('school', t.whySchool), ('love', t.whyLove)]) Option(chosen: _reason == key, onTap: () => setState(() => _reason = key), child: Text(text)),
        ],
      ),
      _ => (
        t.readTitle,
        null,
        [
          Note(tint: true, child: Center(child: harariText('ሀ ለ ሐ መ ሠ', size: 30))),
          const SizedBox(height: 16),
          for (final (value, text, hint) in [(Reading.always, t.readNotYet, t.readNotYetHint), (Reading.fades, t.readLittle, t.readLittleHint), (Reading.hidden, t.readYes, t.readYesHint)])
            Option(chosen: _reading == value, onTap: () => setState(() => _reading = value), child: _label(text, hint)),
          Heading(t.dailyGoal),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final n in [5, 10, 15]) Pill(t.minutes(n), chosen: _goal == n, onTap: () => setState(() => _goal = n))]),
        ],
      ),
    };
    return AppPage(
      area: Area.learn,
      plain: true,
      back: false,
      wall: Row(
        spacing: 8,
        children: [
          Transform.translate(offset: const Offset(-12, 0), child: IconButton(tooltip: t.back, onPressed: () => setState(() => _step--), icon: const Icon(LucideIcons.arrowLeft))),
          Expanded(child: Weave(_step, 3, quiet: true)),
          Text(t.stepOf(_step, 3), style: Type.small),
        ],
      ),
      foot: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          FilledButton(onPressed: () => _step == 3 ? _finish('/learn') : setState(() => _step++), child: Text(_step == 3 ? t.createPlan : t.continueLabel)),
          if (_step == 2) TextButton(onPressed: () => setState(() => _step = 3), child: Text(t.skip)),
        ],
      ),
      children: [
        Semantics(header: true, child: Text(title, style: context.type.displaySmall)),
        if (body != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(body, style: TextStyle(color: context.look.c.muted))),
        const SizedBox(height: 20),
        ...children,
      ],
    );
  }

  Widget _label(String text, String? hint) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [mixedText(text), if (hint != null) Text(hint, style: context.type.bodySmall)]);
}
