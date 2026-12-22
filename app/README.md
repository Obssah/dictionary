# The app

Flutter, for Android, iPhone and web. How it is built: [architecture](../docs/06-architecture.md).

**The Harari is not there yet.** Its place is taken by letters of the alphabet in order, and the app says so. Why: [decision 0011](../docs/decisions/0011-app-first-harari-last.md).

## Run and test

```bash
flutter run
```

```bash
flutter analyze && flutter test
```

Web, then use it as a learner would. This needs Node and Playwright:

```bash
flutter build web --no-web-resources-cdn && node tool/try_web.mjs
```

On a phone or simulator, with content that has recordings (see `.github/workflows/phones.yml`):

```bash
flutter test integration_test/phone_test.dart
```

For people who test: [Try the app](../docs/try-the-app.md).

To try it on an Android phone without a computer: open the latest [Checks](https://github.com/Obssah/dictionary/actions/workflows/checks.yml) run on GitHub and download `harari-dictionary-sample-apk`.

## Bring in the real Harari

Follow [Into the app](../docs/07-content-pipeline.md#into-the-app). No code changes are needed.

## Files that are made, not written

| File | Made by |
|---|---|
| `assets/content/content.sqlite` | `python3 content/tools/build_pack.py --sample app/assets/content` |
| `lib/core/tokens.g.dart` | `node design/tools/build.mjs` |
| `lib/data/user_database.g.dart` | `dart run build_runner build` |
| `lib/l10n/texts*.dart` | `flutter gen-l10n`, from the `.arb` files |
| App icons, and the drawings for Android's widget and reminders | `node app/tool/icons.mjs` |
| Pictures for the store | `flutter test tool/store_pictures.dart` |
| `web/sqlite3.wasm` | [sqlite3.dart releases](https://github.com/simolus3/sqlite3.dart/releases), same version as in `pubspec.lock` |
| `web/drift_worker.js` | `dart compile js -O2` on `web/drift_worker.dart` from the drift package |
