# Handoff

Last updated: 22 December 2026. Phase 0 is merged into `main`.

Read this first if you are picking up the project. The full blueprint is in [docs/00-master-plan.md](docs/00-master-plan.md). Facts and sources are in [docs/research/findings.md](docs/research/findings.md).

## Where things stand

**Done**
- The main product decisions and the [master plan](docs/00-master-plan.md).
- [Fact check](docs/research/findings.md): each item has a source, or is marked for Harari advisers.
- [Design system](docs/05-brand-design-system.md): tokens, component library, and 92 of 92 colour pairs meeting WCAG AA.
- [41 app screens](docs/04-ux-ui.md), five dark versions, and a [clickable prototype](design/README.md).
- [Harari workbook](content/templates/HOW-TO-FILL.md): 1,116 rows, CSV copies and a checker. Every Harari cell is empty, on purpose.
- Documents `01` to `08` and ten [decision records](docs/decisions/README.md).
- [Technical trials](docs/research/trials.md) on a computer: scripts, search, web, review, Afaan Oromo.
- [Content tools](docs/07-content-pipeline.md#building-a-pack): recording checks and signed packs, with tests.
- Automatic checks on GitHub for documents, content tools, screens and trials.

**Not done, and why**
- The source web pages were not read in full. The network of the work environment blocked them, so facts rest on search results that quote them.
- The Amharic and Afaan Oromo drafts have not been read by native readers.
- The workbook was saved and reopened in LibreOffice without loss, but not yet in Microsoft Excel itself.
- Nothing has been tested with people or on real phones.
- No app code. This is Phase 2, after the foundations below.
- No Harari has been collected and nobody has been contacted. That needs the owner.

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

### 1. Find the people
[harari-data](https://github.com/Obssah/harari-data) holds the workbook, consent form and recordings. It has no Harari in it yet. It is [public for now](docs/decisions/0010-data-public-for-now.md) by the owner's choice, and the owner makes it private later. Invitations and a plan for the first meeting are [ready to use](https://github.com/Obssah/harari-data/blob/main/start/README.md). The owner finds a language lead, a reviewer, and one woman and one man for the voices.

**Done when:** all four people have agreed, knowing that the data is public for now, and the language lead can edit the repository.

### 2. Agree the spelling key
Language lead and reviewers fill in the sheet **Latin spelling**, then **Alphabet**.

**Done when:** every row has an answer and a reviewer name.

### 3. Complete Unit 1
Harari for 30 words and 10 sentences, reviewed, approved and recorded in two voices. Follow the [content pipeline](docs/07-content-pipeline.md).

**Done when:** all 40 rows are `approved` and a pack builds without problems.

### 4. Test the prototype
Use the [test script](docs/04-ux-ui.md#usability-test-script) with five people from each main audience, and write results in the [test sheet](docs/assets/usability-test-sheet.csv). Testers open the [prototype](https://obssah.github.io/dictionary/) on their phones.

**Done when:** problems seen by two or more people are fixed in the screens.

### 5. Finish the trials on real phones
Three scripts, search speed and start-up on a low-cost Android phone; Opus sound on an iPhone.

**Done when:** the last two lines of the [trials table](docs/research/trials.md) have results.

### 6. Start the app
Follow the [architecture](docs/06-architecture.md). Begin with the theme from `design/tokens.json`, then Dictionary with the Unit 1 pack.

**Done when:** a tester can look up and hear a Unit 1 word without internet.

## Open questions for the project owner

The first questions are [answered](docs/decisions/0009-provisional-answers.md). These remain:

1. **Who are the language lead, the reviewer and the two voices?**
2. **Final name.** "Harari Dictionary" stays until "Gey Sinan" is tested with Harari speakers. See the [comparison](docs/05-brand-design-system.md#name).
3. **Partnership.** Contact the team behind *Harari Word Translate* before Unit 1.

## Known pitfalls

- **Flutter has split up.** Use `material_ui` and `cupertino_ui`. Most guides show the old imports.
- **Never commit a signing key, a filled workbook or recordings.**
- **Online sources disagree on Harari.** Two of them give different forms for basic pronouns. Do not copy Harari from the web into the app or the workbook.
- **Amharic and Afaan Oromo drafts also need a native reader** before release.
- **Check dictionary licences.** Several Amharic word lists come from printed dictionaries that may be under copyright.
- **Do not add `sqlite3_flutter_libs`.** Its latest version is marked end-of-life.
- **Arabic runs right to left,** and Ethiopic needs more line height than Latin. Test all three scripts together from the first screen.
- **Do not rely on phone fonts.** Bundle the fonts so letters and vowel marks look the same on every device.
