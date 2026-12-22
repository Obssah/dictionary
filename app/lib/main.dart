import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/parts.dart';
import 'data/open/open.dart';
import 'data/start.dart';

/// Set for builds that go to a store: `flutter build appbundle --dart-define=STORE=true`.
const isStoreBuild = bool.fromEnvironment('STORE');

/// A store build never opens with stand-in letters in place of Harari.
void refuseSample({required bool isSample, required bool isStoreBuild}) {
  if (isSample && isStoreBuild) throw StateError('This build has sample letters instead of Harari. Build a signed pack first: docs/07-content-pipeline.md');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (font, file) in [('Onest', 'onest'), ('Noto Sans', 'notosans'), ('Noto Sans Ethiopic', 'notosansethiopic'), ('Noto Naskh Arabic', 'notonaskharabic')]) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/OFL-$file.txt'));
    }
  });
  try {
    final content = await Content.load(await openPack('assets/content/content.sqlite'));
    refuseSample(isSample: content.isSample, isStoreBuild: isStoreBuild);
    final start = await openLearner(openUserDatabase, putProgressAside, exists: content.items.containsKey);
    var state = start.state;
    // The first time, the app speaks the phone's language if it can.
    if (!state.settings.containsKey('language')) {
      final phone = WidgetsBinding.instance.platformDispatcher.locales.map((l) => l.languageCode).where(baseLanguages.contains).firstOrNull;
      state = state.copyWith(settings: {...state.settings, 'language': phone ?? 'en'});
    }
    runApp(ProviderScope(overrides: [contentProvider.overrideWithValue(content), userDatabaseProvider.overrideWithValue(start.db), firstStateProvider.overrideWithValue(state)], child: HarariApp(startedFresh: start.damaged)));
    unawaited(WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) => content.prepareSearch()));
  } catch (error, stack) {
    FlutterError.reportError(FlutterErrorDetails(exception: error, stack: stack));
    runApp(const _CouldNotOpen());
  }
}

/// Says what happened and what to do. It needs nothing from the content.
class _CouldNotOpen extends StatelessWidget {
  const _CouldNotOpen();
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    supportedLocales: Texts.supportedLocales,
    localizationsDelegates: localizations,
    home: Builder(builder: (context) => Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Empty(LucideIcons.triangleAlert, context.t.errorTitle, hint: context.t.errorBody)))))),
  );
}
