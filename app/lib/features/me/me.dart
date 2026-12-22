import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;

import '../../core/parts.dart';
import '../../core/phone.dart';
import 'extras.dart';

class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, s = ref.watch(learnerProvider), now = ref.watch(clockProvider)();
    final month = s.days.entries.where((e) => e.key.startsWith(dayKey(now).substring(0, 7))).fold(0, (sum, e) => sum + e.value) ~/ 60;
    return AppPage(
      area: Area.me,
      back: false,
      title: t.progressTitle,
      actions: [Builder(builder: (context) => IconButton(tooltip: t.settings, onPressed: () => context.push('/settings'), icon: const Icon(LucideIcons.settings)))],
      wall: Flex(
        direction: context.bigText ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          for (final (value, label) in [(s.wordCount, t.statWords), (s.streak(now), t.statDays), (month, t.statMonth)])
            Flexible(
              flex: context.bigText ? 0 : 1,
              fit: context.bigText ? FlexFit.loose : FlexFit.tight,
              child: MergeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$value', style: Type.title), Text(label, style: Type.small)])),
            ),
        ],
      ),
      children: [
        Text(t.thisWeek, style: context.type.titleMedium),
        const SizedBox(height: 12),
        _Week(s, now),
        const SizedBox(height: 8),
        Text(s.days.isEmpty ? t.firstWeek : t.goalLine(s.goalMinutes), style: context.type.bodySmall),
        const SizedBox(height: 12),
        LineRow(icon: LucideIcons.star, title: t.achievements, onTap: () => context.push('/baskets')),
        LineRow(icon: LucideIcons.shoppingBasket, title: t.myWords, onTap: () => context.push('/words')),
        LineRow(icon: LucideIcons.settings, title: t.settings, last: true, onTap: () => context.push('/settings')),
        const SizedBox(height: 16),
        Note(child: Text(t.savedHere)),
      ],
    );
  }
}

class _Week extends StatelessWidget {
  const _Week(this.state, this.now);
  final LearnerState state;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final l = context.look, days = [for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i)];
    final minutes = [for (final d in days) ((state.days[dayKey(d)] ?? 0) / 60).ceil()], top = max(state.goalMinutes, minutes.reduce(max));
    final dates = MaterialLocalizations.of(context), names = dates.narrowWeekdays;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        for (final (i, m) in minutes.indexed)
          Expanded(
            child: Semantics(
              container: true,
              excludeSemantics: true,
              label: '${dates.formatMediumDate(days[i])}: ${context.t.minutes(m)}',
              child: Column(
                children: [
                  Text(m == 0 ? '' : '$m', style: Type.caption),
                  Container(height: 4 + 90 * m / top, margin: const EdgeInsets.symmetric(vertical: 4), decoration: BoxDecoration(color: m == 0 ? l.c.line : l.a.ink, borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))),
                  Text(names[days[i].weekday % 7], style: Type.caption),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class BasketsScreen extends ConsumerWidget {
  const BasketsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, s = ref.watch(learnerProvider), content = ref.watch(contentProvider);
    final rows = content.letterRows.length, letters = s.finished.where((l) => l.startsWith('letters-')).length;
    // The first unit's lessons: six words each, and its dialogue.
    final first = content.units.firstOrNull, unit = first == null ? 1 : (first.words.length / 6).ceil() + (content.dialogues.containsKey('At the gate') ? 1 : 0), unitDone = s.finished.where((l) => l.startsWith('U01-')).length;
    final strong = s.cards.keys.where((k) => s.strength(k.$1) >= 1 / 3).length;
    final baskets = [('words', s.wordCount, 10), ('week', s.streak(ref.watch(clockProvider)()), 7), ('letters', letters, rows), ('unit', unitDone, unit), ('hundred', s.wordCount, 100), ('reviews', strong, 50)];
    return AppPage(
      area: Area.me,
      title: t.achievements,
      wall: Text(t.achievementsBody),
      children: [
        for (var i = 0, across = context.bigText ? 1 : 2; i < baskets.length; i += across)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                for (final (key, done, total) in baskets.sublist(i, i + across))
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        children: [
                          Basket(total == 0 ? 0 : done / total, size: 120),
                          const SizedBox(height: 8),
                          Text(t.badge(key), style: context.type.titleMedium, textAlign: TextAlign.center),
                          Text(done >= total ? t.complete : t.stepOf(done, total), style: context.type.bodySmall, textAlign: TextAlign.center),
                        ],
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

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _choose(BuildContext context, WidgetRef ref, String key, String title, String now, List<(String, String)> options) async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => InArea(
        Area.me,
        child: SimpleDialog(
          title: Text(title),
          contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          children: [for (final (value, label) in options) Option(chosen: value == now, onTap: () => Navigator.pop(context, value), child: mixedText(label))],
        ),
      ),
    );
    if (chosen != null) await ref.read(learnerProvider.notifier).set(key, chosen);
  }

  Future<void> _bringBack(BuildContext context, WidgetRef ref) async {
    final t = context.t, messenger = ScaffoldMessenger.of(context), learner = ref.read(learnerProvider.notifier);
    final text = await ref.read(phoneProvider).openText();
    if (text == null || !context.mounted) return;
    final copy = ProgressCopy.read(text);
    if (copy == null) {
      messenger.showSnackBar(SnackBar(content: Text(t.notACopy)));
      return;
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(t.bringBackAsk),
        content: Text(t.bringBackBody(MaterialLocalizations.of(context).formatShortDate(copy.made), copy.words, copy.finished.length)),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)), FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.bringBackYes))],
      ),
    );
    if (!(yes ?? false)) return;
    await learner.bringBack(copy);
    // In the language of the copy, which may be another one.
    if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(lookupTexts(Locale(ref.read(learnerProvider).language)).broughtBack)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, s = ref.watch(learnerProvider), learner = ref.read(learnerProvider.notifier), content = ref.watch(contentProvider);
    final readings = [('always', t.readingAlways), ('fades', t.readingFades), ('hidden', t.readingHidden)], themes = [('system', t.themeSystem), ('light', t.themeLight), ('dark', t.themeDark)];
    String label(List<(String, String)> of, String key) => of.firstWhere((o) => o.$1 == key).$2;
    final languages = [for (final (code, name, _) in languageNames) (code, name)];
    return AppPage(
      area: Area.me,
      plain: true,
      title: t.settings,
      children: [
        LineRow(title: t.explainIn, hint: label(languages, s.language), onTap: () => _choose(context, ref, 'language', t.explainIn, s.language, languages)),
        LineRow(title: t.latinReading, hint: label(readings, s.reading.name), onTap: () => _choose(context, ref, 'reading', t.latinReading, s.reading.name, readings)),
        // One thing to a screen reader: the name and its switch.
        MergeSemantics(
          child: LineRow(
            title: t.showArabic,
            onTap: () => learner.set('arabic', s.arabic ? '0' : '1'),
            switches: true,
            end: ExcludeFocus(child: Switch(value: s.arabic, onChanged: (on) => learner.set('arabic', on ? '1' : '0'))),
          ),
        ),
        for (final (key, title, on) in [('listening', t.listeningSteps, s.listens), ('speaking', t.speakingSteps, s.speaks)])
          MergeSemantics(
            child: LineRow(
              title: title,
              onTap: () => learner.set(key, on ? '0' : '1'),
              switches: true,
              end: ExcludeFocus(child: Switch(value: on, onChanged: (on) => learner.set(key, on ? '1' : '0'))),
            ),
          ),
        LineRow(title: t.dailyGoal, hint: t.minutes(s.goalMinutes), onTap: () => _choose(context, ref, 'goal', t.dailyGoal, '${s.goalMinutes}', [for (final n in [5, 10, 15]) ('$n', t.minutes(n))])),
        LineRow(title: t.theme, hint: label(themes, s.theme), onTap: () => _choose(context, ref, 'theme', t.theme, s.theme, themes)),
        if (ref.watch(phoneProvider).isMobile) ...[
          const ReminderRow(),
          LineRow(title: t.homeWidget, onTap: () => context.push('/widget')),
          LineRow(title: t.appIcon, hint: t.gateName(s.settings['icon'] ?? 'teal'), onTap: () => context.push('/icon')),
        ],
        LineRow(
          title: t.exportProgress,
          hint: t.savedHere,
          end: const Icon(LucideIcons.share2),
          onTap: () async {
            final from = placeOf(context), phone = ref.read(phoneProvider), day = dayKey(ref.read(clockProvider)());
            await phone.shareFile(await learner.export(), 'harari-progress-$day.json', from);
          },
        ),
        LineRow(title: t.bringBack, end: const Icon(LucideIcons.folderOpen), onTap: () => _bringBack(context, ref)),
        LineRow(
          title: t.deleteProgress,
          end: const Icon(LucideIcons.trash2),
          onTap: () async {
            final yes = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(t.deleteAsk),
                content: Text(t.deleteBody),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
                  FilledButton(style: FilledButton.styleFrom(backgroundColor: context.look.c.error, foregroundColor: context.look.c.onFeedback), onPressed: () => Navigator.pop(context, true), child: Text(t.delete)),
                ],
              ),
            );
            if (yes ?? false) await learner.deleteProgress();
          },
        ),
        LineRow(title: t.help, onTap: () => context.push('/help')),
        LineRow(title: t.privacy, hint: t.privacyShort, onTap: () => context.push('/privacy')),
        LineRow(title: t.credits, onTap: () => context.push('/credits')),
        LineRow(title: t.licences, last: true, onTap: () => showLicensePage(context: context, applicationName: t.appName)),
        const SizedBox(height: 16),
        Text(t.contentVersion(content.version), style: context.type.bodySmall),
        const SampleTag(),
      ],
    );
  }
}

/// Answers to what people ask most. The names of buttons come from the buttons themselves.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppPage(
      area: Area.me,
      title: t.help,
      children: [
        for (final (question, answer) in [
          (t.helpLettersQ, t.helpLettersA(t.latinReading, t.scriptTitle)),
          (t.helpSilentQ, t.helpSilentA),
          (t.helpQuietQ, t.helpQuietA(t.cannotListen, t.listeningSteps, t.speakingSteps)),
          (t.helpAgainQ, t.helpAgainA),
          (t.helpMissedQ, t.helpMissedA),
          (t.helpPhoneQ, t.helpPhoneA(t.exportProgress, t.bringBack)),
          if (!kIsWeb) (t.helpReminderQ, t.helpReminderA),
          (t.helpWrongQ, t.helpWrongA(t.reportProblem)),
        ]) ...[
          Semantics(header: true, child: Text(question, style: context.type.titleMedium)),
          Padding(padding: const EdgeInsets.only(top: 4, bottom: 20), child: Text(answer)),
        ],
      ],
    );
  }
}

/// What the app keeps, and where. The long form for the stores is docs/privacy.md. Both must say the same.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppPage(
      area: Area.me,
      title: t.privacy,
      wall: Text(t.privacyShort),
      children: [for (final (icon, text) in [(LucideIcons.smartphone, t.privacyProgress), (LucideIcons.mic, t.privacyVoice), (LucideIcons.eyeOff, t.privacyNone), (LucideIcons.share2, t.privacyShare)]) _Point(icon, text)],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 16, children: [Swatch(icon), Expanded(child: Text(text))]),
  );
}

/// The people behind the content. Names come with the content, and only from people who asked for it.
class CreditsScreen extends ConsumerWidget {
  const CreditsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t, names = ref.watch(contentProvider).credits;
    return AppPage(
      area: Area.me,
      title: t.credits,
      children: [
        if (names.isEmpty) Text(t.creditsNobody) else for (final name in names) Padding(padding: const EdgeInsets.only(bottom: 8), child: mixedText(name, style: context.type.titleMedium)),
        const SizedBox(height: 16),
        Text(t.creditsLicence, style: context.type.bodySmall),
      ],
    );
  }
}
