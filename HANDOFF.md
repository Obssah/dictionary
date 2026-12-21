# Handoff

Last updated: 21 December 2026. Branch: `blueprint/phase-0`.

Read this first if you are picking up the project. The full blueprint is in [docs/00-master-plan.md](docs/00-master-plan.md). Facts and sources are in [docs/research/findings.md](docs/research/findings.md).

## Where things stand

**Done**
- The main product decisions (table below).
- The master plan: product, learning design, UI/UX scope, architecture, content workbook, roadmap.
- Font coverage tests for Ethiopic, Latin and Arabic.
- Current versions of Flutter and the main packages.
- Part of the fact check on Harar and the Harari language.

**Not started**
- Design system (colours, type, components).
- App screens and clickable prototype.
- The Excel/CSV workbook for Harari words.
- Detailed documents `01` to `08` and the decision records.
- App code. This waits until Phase 0 is finished.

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

Task 4 does not depend on the design work, so a second person can do it in parallel. It is the most urgent one, because collecting Harari words takes the longest.

### 1. Finish the fact check
Open the pages listed under "Pages still to read" in the findings file. Confirm or correct each item marked *reported* or *unverified*.

**Done when:** every cultural or language fact we plan to show has a source, or is marked "confirm with Harari advisers".

### 2. Design system
Fix the colour, type, spacing and radius tokens for light and dark themes, then the component library.

**Done when:** `design/tokens.json` exists, every text and background pair has a computed contrast that meets WCAG AA, and the chosen fonts show Ethiopic, the Latin reading and Arabic correctly.

### 3. App screens
About 35 phone screens at 390×844, listed by group in the master plan, plus a clickable prototype of the main journeys.

**Done when:** every screen is saved in `docs/assets/screens/`, someone has looked at each one for clipped or overlapping text, touch targets are at least 44px, and key screens also exist in the dark theme.

### 4. Harari content workbook
Build `content/templates/harari-content-template.xlsx`, matching CSV files, and `HOW-TO-FILL.md`. English, Amharic and Afaan Oromo are filled in as drafts. The Harari columns stay empty for the project owner.

**Done when:** all sheets in the master plan exist, IDs are unique, dropdowns work, no draft cell is blank, and Ethiopic text survives saving and reopening in Excel.

### 5. Detailed documents
Write `docs/01` to `docs/08` and the decision records, using the outline in the master plan.

**Done when:** every internal link and image works, diagrams show on GitHub, and the screens from task 3 are embedded.

### 6. Review and merge
Open pull requests into `main` in small, readable steps.

## Open questions for the project owner

1. **Name.** Shortlist so far: Gey Sinan, Sinan, Five Gates, Jugol, Bari.
2. **Where should real Harari data live?** This repository is public, so anything committed here can be copied by anyone. Choose an open licence here, or a separate private repository, before the first import.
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
