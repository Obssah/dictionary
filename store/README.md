# For the app store

What the owner needs to put the Android app in Google Play. iPhone [comes later](../docs/decisions/0012-android-first.md).

**Not before the real Harari is in the app.** Google's pages could not be opened while this was written, so check the rules marked ✳ in the Play Console.

## Start early: 12 testers for 14 days ✳

A new personal account may only publish after a closed test with at least 12 people who stay signed up for 14 days in a row. An organisation's account does not need this. Ask the people who [try the app](../docs/try-the-app.md) now to join that test later.

## What to upload

| Field | Take |
|---|---|
| Name, short text, long text | [en](en), [am](am). Most at 30, 80 and 4,000 characters ✳ |
| Icon, 512 × 512 | [Icon-maskable-512.png](../app/web/icons/Icon-maskable-512.png) |
| Wide picture, 1024 × 500 | [feature.png](feature.png) |
| Phone pictures, 1080 × 1920 | Make them from the app, see below |
| Privacy policy | `https://github.com/Obssah/dictionary/blob/main/docs/privacy.md` |

The Amharic and Afaan Oromo texts are drafts until a [native reader](../HANDOFF.md) has approved them. We did not find Afaan Oromo in the languages of the store ✳. Its text is ready for posts and the website.

```bash
cd app && flutter test tool/store_pictures.dart
```

The pictures land in `app/build/store`. Do not upload any that say "Sample letters, not Harari".

## What to answer

| Question | Answer |
|---|---|
| Does the app collect or share user data? | No. Everything stays on the phone, and the app cannot use the internet |
| Ads | No |
| Is there a login? | No |
| Category | Education |
| Is it made only for children? | No, for everyone |
| Price | Free. It cannot be changed to paid later ✳ |

## Your signing key

The key proves that updates come from you. **If you lose it, or somebody copies it, that is hard to repair.** Keep two copies in different places, and never put it in a repository or a chat.

1. Make it once, on your own computer:

```bash
keytool -genkeypair -v -keystore ~/harari-store.jks -alias harari -keyalg RSA -keysize 4096 -validity 10000
```

2. Write the file `app/android/key.properties`. Git ignores it:

```
storeFile=/Users/you/harari-store.jks
storePassword=your password
keyAlias=harari
keyPassword=your password
```

3. Build the file for the store. An app built this way refuses to open while its content is still the sample:

```bash
cd app && flutter build appbundle --release --dart-define=STORE=true
```

Raise `version` in `app/pubspec.yaml` before each upload.

## Before you press publish

- [ ] The real Harari is in, and [names to thank](../docs/07-content-pipeline.md#building-a-pack) with it.
- [ ] Both native readers have approved their sheets.
- [ ] An address for support is in the store, and in [privacy.md](../docs/privacy.md).
- [ ] The final name is chosen, and is the same in the app and here.
- [ ] Somebody has used the store version on a low-cost phone.
