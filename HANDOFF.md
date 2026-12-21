# Handoff

Last updated: 21 December 2026. Phase 0 is merged into `main`.

Read this first if you are picking up the project. The full blueprint is in [docs/00-master-plan.md](docs/00-master-plan.md). Facts and sources are in [docs/research/findings.md](docs/research/findings.md).

## Where things stand

**Done**
- The main product decisions and the [master plan](docs/00-master-plan.md).
- [Fact check](docs/research/findings.md): each item has a source, or is marked for Harari advisers.
- [Design system](docs/05-brand-design-system.md): tokens, component library, and 92 of 92 colour pairs meeting WCAG AA.
- [41 app screens](docs/04-ux-ui.md), five dark versions, and a [clickable prototype](design/README.md).
- [Harari workbook](content/templates/HOW-TO-FILL.md): 1,116 rows, CSV copies and a checker. Every Harari cell is empty, on purpose.
- Documents `01` to `08` and nine [decision records](docs/decisions/README.md).
- [Technical trials](docs/research/trials.md) on a computer: scripts, search, web, review, Afaan Oromo.
- [Content tools](docs/07-content-pipeline.md#building-a-pack): recording checks and signed packs, with tests.
- Automatic checks on GitHub for documents, content tools, screens and trials.

**Not done, and why**
- The source web pages were not read in full. The network of the work environment blocked them, so facts rest on search results that quote them.
- The Amharic and Afaan Oromo drafts have not been read by native readers.
- The workbook was saved and reopened in LibreOffice without loss, but not yet in Microsoft Excel itself.
- Nothing has been tested with people or on real phones.
- No app code. This is Phase 2, after the foundations below.
- Nothing has been collected, licensed or sent to anyone. That waits for the owner.

## Decisions already made

| Topic | Decision |
|---|---|
| Technology | Flutter: iPhone, Android and web from one codebase |
| Money | Free, no ads, funded by donations, sponsors and heritage grants |
| Main goal | Teach Harari, through English (default), Amharic or Afaan Oromo |
| Harari content | Supplied by the project owner and reviewed by native speakers, never generated |
| Look | Clean, modern, solid colours, no gradients, rooted in Harar's culture |
| Name | Not chosen; "Harari Dictionary" is a working title |

## Next tasks, in order

**Tasks 1 to 5 need people. None of them can be done by writing more code or documents.**

### 1. Confirm the working answers
Read decision [0009](docs/decisions/0009-provisional-answers.md) and confirm or change each line.

**Done when:** its status is "Accepted".

### 2. Agree the spelling key
Language lead and reviewers fill in the sheet **Latin spelling**, then **Alphabet**.

**Done when:** every row has an answer and a reviewer name.

### 3. Complete Unit 1
Harari for 30 words and 10 sentences, reviewed, approved and recorded in two voices. Follow the [content pipeline](docs/07-content-pipeline.md).

**Done when:** all 40 rows are `approved` and a pack builds without problems.

### 4. Test the prototype
Use the [test script](docs/04-ux-ui.md#usability-test-script) with five people from each main audience.

**Done when:** problems seen by two or more people are fixed in the screens.

### 5. Finish the trials on real phones
Three scripts, search speed and start-up on a low-cost Android phone; Opus sound on an iPhone.

**Done when:** the last two lines of the [trials table](docs/research/trials.md) have results.

### 6. Start the app
Follow the [architecture](docs/06-architecture.md). Begin with the theme from `design/tokens.json`, then Dictionary with the Unit 1 pack.

**Done when:** a tester can look up and hear a Unit 1 word without internet.

## Open questions for the project owner

1. **Name.** Shortlist so far: Gey Sinan, Sinan, Five Gates, Jugol, Bari. The [comparison](docs/05-brand-design-system.md#name) suggests testing "Gey Sinan".
2. **Where should real Harari data live?** This repository is public, so anything committed here can be copied by anyone. Recommendation: a separate private repository until the licence is chosen. See decision [0005](docs/decisions/0005-keep-harari-data-private.md).
3. **Who reviews the Harari?** We need at least one language reviewer, plus one male and one female voice for audio.
4. **Spelling rules.** Reviewers must confirm how long vowels and doubled consonants are written, and which Latin spelling to use. Do this before anyone fills in words.
5. **Partnership.** Should we contact the team behind the existing *Harari Word Translate* app?

## Known pitfalls

- **Flutter has split up.** Use `material_ui` and `cupertino_ui`. Most guides show the old imports.
- **Never commit a signing key, a filled workbook or recordings.**
- **Online sources disagree on Harari.** Two of them give different forms for basic pronouns. Do not copy Harari from the web into the app or the workbook.
- **Amharic and Afaan Oromo drafts also need a native reader** before release.
- **Check dictionary licences.** Several Amharic word lists come from printed dictionaries that may be under copyright.
- **Do not add `sqlite3_flutter_libs`.** Its latest version is marked end-of-life.
- **Arabic runs right to left,** and Ethiopic needs more line height than Latin. Test all three scripts together from the first screen.
- **Do not rely on phone fonts.** Bundle the fonts so letters and vowel marks look the same on every device.
