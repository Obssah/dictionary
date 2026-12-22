import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;

import 'features/culture/culture.dart';
import 'features/culture/scene.dart';
import 'features/dictionary/dictionary.dart';
import 'features/dictionary/report.dart';
import 'features/dictionary/share.dart';
import 'features/first_run/first_run.dart';
import 'features/learn/learn.dart';
import 'features/learn/lesson_screen.dart';
import 'features/learn/speak.dart';
import 'features/me/extras.dart';
import 'features/me/me.dart';
import 'features/practice/practice.dart';
import 'core/ahead.dart';
import 'core/oromo.dart';
import 'core/parts.dart';
import 'core/phone.dart';

/// The only file that knows every feature.
GoRouter makeRouter(WidgetRef ref, {String? at}) {
  final root = GlobalKey<NavigatorState>();
  String id(GoRouterState s) => s.pathParameters['id']!;
  GoRoute page(String path, Widget Function(GoRouterState) build) => GoRoute(path: path, parentNavigatorKey: root, builder: (_, s) => build(s));
  StatefulShellBranch tab(String path, Widget Function(GoRouterState) build) => StatefulShellBranch(routes: [GoRoute(path: path, builder: (_, s) => build(s))]);
  return GoRouter(
    navigatorKey: root,
    initialLocation: at ?? (ref.read(learnerProvider).onboarded ? '/learn' : '/welcome'),
    errorBuilder: (_, _) => const NotFound(area: Area.learn),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => ref.read(learnerProvider).onboarded ? '/learn' : '/welcome'),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => Tabs(shell),
        branches: [
          tab('/learn', (_) => const HomeScreen()),
          tab('/dictionary', (s) => DictionaryScreen(focus: s.uri.queryParameters.containsKey('find'))),
          tab('/practice', (_) => const PracticeScreen()),
          tab('/culture', (_) => const CultureScreen()),
          tab('/me', (_) => const MeScreen()),
        ],
      ),
      page('/welcome', (_) => const FirstRun()),
      page('/journey', (_) => const JourneyScreen()),
      page('/unit/:id', (s) => UnitScreen(id(s))),
      page('/letters', (_) => const LettersScreen()),
      page('/lesson/:id', (s) => LessonScreen(id(s), key: ValueKey(id(s)))),
      page('/topic/:id', (s) => TopicScreen(id(s))),
      page('/word/:id', (s) => WordScreen(id(s))),
      page('/sentence/:id', (s) => SentenceScreen(id(s))),
      page('/alphabet', (_) => const AlphabetScreen()),
      page('/letter/:id', (s) => LetterScreen(id(s))),
      page('/verbs', (_) => const VerbsScreen()),
      page('/verb/:id', (s) => VerbScreen(int.tryParse(id(s)) ?? -1)),
      page('/grammar', (_) => const GrammarScreen()),
      page('/review', (s) => ReviewScreen(from: s.uri.queryParameters['from'])),
      page('/words', (_) => const WordsScreen()),
      page('/note/:id', (s) => NoteScreen(id(s))),
      page('/proverbs', (_) => const ProverbsScreen()),
      page('/baskets', (_) => const BasketsScreen()),
      page('/speak/:id', (s) => SpeakScreen(id(s))),
      page('/share/:id', (s) => ShareScreen(id(s))),
      page('/report/:id', (s) => ReportScreen(id(s))),
      page('/house', (_) => const SceneScreen()),
      page('/icon', (_) => const IconScreen()),
      page('/widget', (_) => const WidgetScreen()),
      page('/help', (_) => const HelpScreen()),
      page('/privacy', (_) => const PrivacyScreen()),
      page('/credits', (_) => const CreditsScreen()),
      page('/settings', (_) => const SettingsScreen()),
    ],
  );
}

class Tabs extends StatelessWidget {
  const Tabs(this.shell, {super.key});
  final StatefulNavigationShell shell;
  @override
  Widget build(BuildContext context) {
    final t = context.t, items = [(LucideIcons.house, t.tabLearn), (LucideIcons.bookOpen, t.tabDictionary), (LucideIcons.dumbbell, t.tabPractice), (LucideIcons.landmark, t.tabCulture), (LucideIcons.user, t.tabMe)];
    return Scaffold(
      body: shell,
      bottomNavigationBar: InArea(
        Area.values[shell.currentIndex],
        child: Builder(
          builder: (context) {
            final l = context.look;
            return Material(
              color: l.c.bg,
              child: SafeArea(
                top: false,
                child: Container(
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: l.c.line))),
                  // Labels may grow, but a menu that fills the screen helps nobody.
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.4,
                    child: Row(
                      children: [
                        for (final (i, (icon, label)) in items.indexed)
                          Expanded(
                            child: Semantics(
                              button: true,
                              selected: i == shell.currentIndex,
                              child: InkWell(
                                onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                                child: Container(
                                  constraints: const BoxConstraints(minHeight: 64),
                                  decoration: BoxDecoration(border: Border(top: BorderSide(width: 4, color: i == shell.currentIndex ? l.a.wall : Colors.transparent))),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    spacing: 4,
                                    children: [
                                      Icon(icon, color: i == shell.currentIndex ? l.a.ink : l.c.muted),
                                      FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: Type.caption.copyWith(color: i == shell.currentIndex ? l.a.ink : l.c.muted, fontWeight: i == shell.currentIndex ? FontWeight.w700 : null))),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

const localizations = <LocalizationsDelegate<dynamic>>[Texts.delegate, OromoDelegate(), OromoWidgetsDelegate(), OromoCupertinoDelegate(), GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate];

class HarariApp extends ConsumerStatefulWidget {
  const HarariApp({super.key, this.at, this.startedFresh = false});

  /// The old progress was damaged and is put aside. The learner is told once.
  final bool startedFresh;

  /// Opens at this place instead of the usual one. For tests.
  final String? at;
  @override
  ConsumerState<HarariApp> createState() => _HarariAppState();
}

class _HarariAppState extends ConsumerState<HarariApp> {
  late final GoRouter _router = makeRouter(ref, at: widget.at);

  Timer? _soon;

  @override
  void initState() {
    super.initState();
    if (widget.startedFresh) WidgetsBinding.instance.addPostFrameCallback((_) => _sayStartedFresh());
    if (!ref.read(phoneProvider).isMobile) return;
    _planAhead();
    ref.listenManual(learnerProvider, (_, _) => _planAhead());
  }

  void _sayStartedFresh() {
    final first = _router.routerDelegate.navigatorKey.currentContext;
    if (!mounted) return;
    // The first page takes a frame or two to arrive.
    if (first == null) return WidgetsBinding.instance.addPostFrameCallback((_) => _sayStartedFresh());
    showDialog<void>(
      context: first,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(context.t.damagedTitle),
        content: Text(context.t.damagedBody),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).okButtonLabel))],
      ),
    );
  }

  /// Brings reminders and the widget up to date, once things have been quiet for a moment.
  void _planAhead() {
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 1), () async {
      final phone = ref.read(phoneProvider), s = ref.read(learnerProvider), now = ref.read(clockProvider)(), t = lookupTexts(Locale(s.language));
      try {
        await phone.fillWidget(widgetContent(ref.read(contentProvider), s, now, t));
        await phone.plan(remindersFor(s, now, t), t.reminder);
      } catch (error, stack) {
        // Learning goes on without them.
        FlutterError.reportError(FlutterErrorDetails(exception: error, stack: stack, library: 'reminders and widget'));
      }
    });
  }

  @override
  void dispose() {
    _soon?.cancel();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (language, theme) = ref.watch(learnerProvider.select((s) => (s.language, s.theme)));
    final still = MediaQuery.disableAnimationsOf(context);
    ThemeData look(Brightness b) => still ? themeFor(b).copyWith(pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: StillPages()})) : themeFor(b);
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.t.appName,
      locale: Locale(language),
      supportedLocales: Texts.supportedLocales,
      localizationsDelegates: localizations,
      theme: look(Brightness.light),
      darkTheme: look(Brightness.dark),
      themeMode: ThemeMode.values.asNameMap()[theme],
    );
  }
}
