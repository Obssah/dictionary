# Handoff

Last updated: 21 December 2026. Branch: `blueprint/phase-0`.

Read this first if you are picking up the project. The full blueprint is in [docs/00-master-plan.md](docs/00-master-plan.md). Facts and sources are in [docs/research/findings.md](docs/research/findings.md).

## Where things stand

**Done**
- The main product decisions and the [master plan](docs/00-master-plan.md).
- [Fact check](docs/research/findings.md): each item has a source, or is marked for Harari advisers.
- [Design system](docs/05-brand-design-system.md): tokens, component library, and 92 of 92 colour pairs meeting WCAG AA.
- [41 app screens](docs/04-ux-ui.md), five dark versions, and a [clickable prototype](design/README.md).
- [Harari workbook](content/templates/HOW-TO-FILL.md): 1,116 rows, CSV copies and a checker. Every Harari cell is empty, on purpose.
- Documents `01` to `08` and eight [decision records](docs/decisions/README.md).

**Not done, and why**
- The source web pages were not read in full. The network of the work environment blocked them, so facts rest on search results that quote them.
- The Amharic and Afaan Oromo drafts have not been read by native readers.
- The workbook was saved and reopened in LibreOffice without loss, but not yet in Microsoft Excel itself.
- Nothing has been tested with people or on real phones.
- No app code. This is Phase 2, after the foundations below.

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

### 1. Review and merge Phase 0
Read the pull request and merge it into `main`.

**Done when:** `main` holds the whole blueprint.

### 2. Answer the open questions
The list is below. Questions 2, 3 and 4 block all content work.

**Done when:** each answer is written as a [decision record](docs/decisions/README.md).

### 3. Agree the spelling key
Language lead and reviewers fill in the sheet **Latin spelling**, then **Alphabet**.

**Done when:** every row has an answer and a reviewer name.

### 4. Complete Unit 1
Harari for 30 words and 10 sentences, reviewed, approved and recorded in two voices. Follow the [content pipeline](docs/07-content-pipeline.md).

**Done when:** `validate.py` reports no problems and all 40 rows are `approved`.

### 5. Test the prototype
Use the [test script](docs/04-ux-ui.md#usability-test-script) with five people from each main audience.

**Done when:** problems seen by two or more people are fixed in the screens.

### 6. Technical trials
Listed in the [roadmap](docs/08-roadmap.md#phase-1-in-order).

**Done when:** each trial has a result written down, and the app work can start.

Tasks 3 to 6 can run side by side.

## Open questions for the project owner

1. **Name.** Shortlist so far: Gey Sinan, Sinan, Five Gates, Jugol, Bari. The [comparison](docs/05-brand-design-system.md#name) suggests testing "Gey Sinan".
2. **Where should real Harari data live?** This repository is public, so anything committed here can be copied by anyone. Recommendation: a separate private repository until the licence is chosen. See decision [0005](docs/decisions/0005-keep-harari-data-private.md).
3. **Who reviews the Harari?** We need at least one language reviewer, plus one male and one female voice for audio.
4. **Spelling rules.** Reviewers must confirm how long vowels and doubled consonants are written, and which Latin spelling to use. Do this before anyone fills in words.
5. **Partnership.** Should we contact the team behind the existing *Harari Word Translate* app?

## Known pitfalls

- **Online sources disagree on Harari.** Two of them give different forms for basic pronouns. Do not copy Harari from the web into the app or the workbook.
- **Amharic and Afaan Oromo drafts also need a native reader** before release.
- **Check dictionary licences.** Several Amharic word lists come from printed dictionaries that may be under copyright.
- **Do not add `sqlite3_flutter_libs`.** Its latest version is marked end-of-life.
- **Arabic runs right to left,** and Ethiopic needs more line height than Latin. Test all three scripts together from the first screen.
- **Do not rely on phone fonts.** Bundle the fonts so letters and vowel marks look the same on every device.
