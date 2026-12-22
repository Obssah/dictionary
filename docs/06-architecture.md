# Architecture

How the app is built. Part of the [master plan](00-master-plan.md). Reasons are in the [decision records](decisions/README.md).

The app is [built](../app/README.md). Where this page and the code differ, this page says what comes later.

## Overview

```mermaid
flowchart TB
  subgraph Phone
    UI[Screens in Flutter] --> ST[State: Riverpod]
    ST --> L[Lesson engine]
    ST --> S[Search]
    ST --> R[Review: FSRS]
    L --> C[(Content database, read only)]
    S --> C
    L --> U[(User database)]
    R --> U
    P[Pack manager] --> C
  end
  W[Workbook] --> V[Checker] --> B[Pack builder] --> D[Static file host]
  D -->|signed packs| P
```

The app needs no server to teach. The only thing online is a folder of files.

## Main parts

| Part | Choice | Note |
|---|---|---|
| App | Flutter | iPhone, Android and web |
| State | flutter_riverpod | |
| Navigation | go_router | Links such as `/word/W0001` |
| Database | drift on SQLite, with FTS5 search | FTS5 also works on the web |
| Audio | just_audio, record | One recording of the learner at a time. It is deleted when they leave the screen |
| Reminders | flutter_local_notifications | Planned two weeks ahead, so nothing runs in the background |
| Sharing | share_plus, gal, url_launcher | Pictures, photos, the report page |
| Widget and app icons | A little Kotlin and Swift of our own | `lib/core/phone.dart` is the only door to them. The app hands a month of words to the widget |
| Drawings | Flutter's own canvas | Weave, basket and gate. `rive` was not needed |
| Languages | gen-l10n | English, Amharic, Afaan Oromo |
| Review | fsrs | Last release June 2025; check that it is maintained |

Checked versions are in the [findings](research/findings.md#package-versions). Check them again on the first day of Phase 1. **Do not add `sqlite3_flutter_libs`:** its latest version is marked end-of-life.

**Trials are done on a computer.** Results are in [trials](research/trials.md). Two of them change how we start: use the separate `material_ui` and `cupertino_ui` packages, and add Afaan Oromo ourselves, because Flutter does not have it.

## Folders

```
app/lib/
  app.dart    routes and tabs; the only file that knows every feature
  core/       theme from tokens.json, fonts, shared parts, Afaan Oromo for Flutter
  data/       content database, search, user database, the learner's progress
  features/   first_run, learn, dictionary, practice, culture, me
  l10n/       en, am, om
app/test/     unit, widget and picture tests
content/tools pack builder and checker
```

A feature may use `core` and `data`, but not another feature. A test checks this.

## Content database

Read only. Replaced as a whole when a new pack arrives.

```mermaid
erDiagram
  ITEM ||--o{ TEXT : has
  ITEM ||--o{ AUDIO : has
  ITEM ||--o{ ITEM_LINK : "links to"
  UNIT ||--o{ ITEM : contains
  UNIT ||--o{ LESSON : contains
  LESSON ||--o{ STEP : contains
  STEP }o--|| ITEM : uses
  ITEM {
    text id PK "W0001"
    text kind "word, sentence, letter, note"
    text part_of_speech
    text tone
    text status
  }
  TEXT {
    text item_id FK
    text language "har, en, am, om"
    text script "Ethi, Latn, Arab"
    text value
    text role "main, plural, variant"
  }
  AUDIO {
    text item_id FK
    text voice "f, m"
    int slow
    text file
    text consent_id
  }
```

Built so far: `UNIT`, `ITEM`, `TEXT`, `AUDIO`, and `META` with the version and whether the content is a sample. Lessons are made by the app from the words of a unit, so they need no tables.

One `TEXT` table for every language means a new base language needs no change to the app. IDs come from the workbook and never change.

## User database

| Table | Holds |
|---|---|
| card | Item, skill, FSRS state, due date |
| review_log | Every answer: time, rating, duration |
| lesson_progress | Lesson, step, finished time |
| saved_word | Item, date |
| setting | Key, value |

Also `activity`: seconds of learning for each day. It stores item IDs, never copies of content. If an item is withdrawn, its card is hidden and its history is kept.

## Search

One box accepts Ethiopic, Latin, English, Amharic and Afaan Oromo.

1. Find the script of what was typed.
2. Make it simple: lower case, no dots or marks, letters that sound alike become one.
3. Look for exact, then starts-with, then full-text matches.
4. If nothing matches and typing has stopped, allow one wrong letter and offer "Did you mean".

The list of letters that sound alike comes from the agreed spelling key. **Target:** results within 100 ms on a low-cost phone with 5,000 entries.

## Offline packs

A pack is one database file and a folder of audio.

```mermaid
sequenceDiagram
  participant A as App
  participant H as File host
  A->>H: Get manifest.json
  H-->>A: Versions, sizes, SHA-256, signature
  A->>A: Check signature with built-in public key
  A->>H: Download changed packs
  A->>A: Check SHA-256 of each file
  A->>A: Swap to the new pack in one step
  Note over A: If any check fails, keep the old pack
```

- **Now:** the whole pack is inside the app. It is checked when it is [put there](07-content-pipeline.md#into-the-app).
- **Later, when audio grows:** the app ships with the dictionary text and Unit 1 audio, and downloads the rest as above.
- Audio is Opus at about 32 kbit/s, mono. It plays on an iPhone 17 simulator; older iPhones need a trial. AAC is the fallback.
- Downloads continue after a lost connection. Wi-Fi only is the default.

## Privacy and security

- No account, no advertising ID, no location.
- Voice recordings stay on the phone and are deleted when the learner leaves the screen.
- The Android app has no permission to use the internet. A check on GitHub guards this.
- Analytics are off until the learner says yes. We count events such as "lesson finished", never typed or spoken words.
- Children may use the app, so check store rules and the laws of launch countries before release.
- Packs are signed. Signing keys never enter this repository.
- The learner can delete everything, or save it as a file and open that file on another phone. The file is checked in full before it replaces anything.

**Later, with sync:** Supabase with row-level security. The review log only grows, so two phones can be joined without conflicts.

## Testing

| Test | Covers |
|---|---|
| Unit | Lesson order, answer checking, search rules, review dates |
| Database | Upgrades from every released version |
| Widget | Each screen in all of its states |
| Picture | Three scripts at 100% and 200% text, to catch broken Ethiopic |
| Every screen | Small phone at 200% text in each language, phone, tablet; both themes; three languages; names for screen readers; contrast |
| Browser | First run, lesson, search, sound, close and open again, no internet requests |
| Random use | Four made-up people tap, type and go back without sense, and one learns for a year |
| Size | 5,000 words open quickly and are found quickly |
| Phones | On GitHub's Android emulators, one usual and one old and small, and on an iPhone simulator [when somebody starts it](decisions/0012-android-first.md): sound, microphone, reminders, icons. On Android also the widget on the home screen and a saved picture |
| Damaged files | Half-copied content, a full phone, damaged progress, a withdrawn word: the app opens, and nothing is deleted |
| Accessibility | Every text is marked with its language, lessons without hearing, without speaking, with a screen reader, and with less motion |
| Last import | A filled workbook, and one with only a few words, become working apps |
| Content | `validate.py` on every import, and tests for the pack builder |
| By hand | Low-cost Android phone, old iPhone, screen reader, no internet |

## Delivery

```mermaid
flowchart LR
  PR[Pull request] --> T[Format, analyse, test, content check]
  T --> M[Merge to main]
  M --> B[Test build for beta group]
  B --> G[Person approves]
  G --> S[App Store and Google Play]
```

GitHub Actions runs each step. Text packs can be updated without an app release.
