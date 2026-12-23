# Handoff

Last updated: 22 December 2026. The app is built, with stand-in letters where Harari will go.

Read this first if you are picking up the project. The full blueprint is in [docs/00-master-plan.md](docs/00-master-plan.md). Facts and sources are in [docs/research/findings.md](docs/research/findings.md).

## Where things stand

**Done**
- The main product decisions and the [master plan](docs/00-master-plan.md).
- [Fact check](docs/research/findings.md): each item has a source, or is marked for Harari advisers.
- [Design system](docs/05-brand-design-system.md): tokens, component library, and 92 of 92 colour pairs meeting WCAG AA.
- [41 app screens](docs/04-ux-ui.md), five dark versions, and a [clickable prototype](design/README.md).
- [Harari workbook](content/templates/HOW-TO-FILL.md): 1,116 rows, CSV copies and a checker. Every Harari cell is empty, on purpose.
- Documents `01` to `08` and twelve [decision records](docs/decisions/README.md).
- [Technical trials](docs/research/trials.md) on a computer: scripts, search, web, review, Afaan Oromo.
- [Content tools](docs/07-content-pipeline.md#building-a-pack): recording checks and signed packs, with tests.
- [The app](app/README.md) for Android, iPhone and web: first run, lessons with eight kinds of exercise, speaking included, letters, dialogues, dictionary with search, verb tables, review, saved words, culture and a Harari house to explore, share cards, reminders, home-screen widget, choice of icon, "Report a problem", help, progress that can move to a new phone as a file, and settings, in English, Amharic and Afaan Oromo.
- The [last step](docs/07-content-pipeline.md#into-the-app), rehearsed: a filled workbook and recordings replace the stand-ins with one command. The checker finds the usual mistakes of people, and lists what a person must look at before every import.
- Automatic checks on GitHub for documents, content tools, screens, trials and the app. They also build an Android app to try.

**Not done, and why**
- The source web pages were not read in full. The network of the work environment blocked them, so facts rest on search results that quote them.
- The Amharic and Afaan Oromo drafts have not been read by native readers. This includes the menus and buttons of the app, in `app/lib/l10n`.
- The workbook was saved and reopened in LibreOffice without loss, but not yet in Microsoft Excel itself.
- Nothing has been tested with people or on real phones. The app was tried on Android emulators, one of them old and small, and an iPhone simulator. The iPhone widget is built, but nobody has seen it on a home screen yet.
- Downloads are designed but not in the app. The whole content is inside the app, so nothing needs downloading yet.
- Grammar rules and proverbs appear when reviewers write them.
- No Harari has been collected and nobody has been contacted. That needs the owner.

## Decisions already made

| Topic | Decision |
|---|---|
| Technology | Flutter: iPhone, Android and web from one codebase |
| Phones | [Android first](docs/decisions/0012-android-first.md), iPhone later |
| Money | Free, no ads, funded by donations, sponsors and heritage grants |
| Main goal | Teach Harari, through English (default), Amharic or Afaan Oromo |
| Harari content | Supplied by the project owner and reviewed by native speakers, never generated |
| Look | Clean, modern, solid colours, no gradients, rooted in Harar's culture |
| Name | Not chosen; "Harari Dictionary" is a working title |

## Next tasks, in order

The owner decided to [finish the app first and add the Harari last](docs/decisions/0011-app-first-harari-last.md). Tasks 1 and 2 need no Harari speaker.

### 1. Try the app
At least 12 people use the app on their own phones. Google later asks for [12 testers](store/README.md#start-early-12-testers-for-14-days-), so ask the same people to stay. Everything for it is ready: [Try the app](docs/try-the-app.md) says how to get the file, what to ask and where to write results. The [message to send](docs/invitations.md) is there too.

**Done when:** problems seen by two or more people are fixed, it has run on a low-cost Android phone, and the [trials table](docs/research/trials.md) has those results.

### 2. Have the Amharic and Afaan Oromo read
One native reader for each. The [message](docs/invitations.md) and the sheets to send them are ready: [amharic.xlsx](content/readers/amharic.xlsx) and [afaan-oromo.xlsx](content/readers/afaan-oromo.xlsx). They hold every text of the app, and the meanings of all words and sentences. [How to bring them back](docs/07-content-pipeline.md#amharic-and-afaan-oromo).

The first question is for the Amharic reader: the drafts speak to one man. Is that right for an app that women use too?

**Done when:** both sheets are back with "yes" for all three parts, and applied. That sets `translation_status` to `approved`.

### 3. Find the Harari speakers
[harari-data](https://github.com/Obssah/harari-data) holds the workbook, consent form and recordings. It has no Harari in it yet. It is [public for now](docs/decisions/0010-data-public-for-now.md) by the owner's choice, and the owner makes it private later. Invitations and a plan for the first meeting are [ready to use](https://github.com/Obssah/harari-data/blob/main/start/README.md). The owner finds a language lead, a reviewer, and one woman and one man for the voices.

**Done when:** all four people have agreed, knowing that the data is public for now, and the language lead can edit the repository.

### 4. Agree the spelling key
Language lead and reviewers fill in the sheet **Latin spelling**, then **Alphabet**.

**Done when:** every row has an answer and a reviewer name.

### 5. Fill in, record and import
Unit 1 first, all the way into the app, before the other units. It will show what the stand-ins could not: real word lengths, spelling variants, verb patterns. Follow the [content pipeline](docs/07-content-pipeline.md).

**Done when:** a tester looks up and hears a Unit 1 word without internet, and the app no longer says "Sample letters".

### 6. Release
Texts, pictures, answers and the steps for the signing key are [ready](store/README.md). The owner still needs a store account, a signing key and a support address. With an address, reports can go there instead of the public page on GitHub. For iPhone, later: on Apple's site, the app and its widget both need the App Group `group.com.obssah.harariDictionary`. See the [roadmap](docs/08-roadmap.md#launch).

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
- **Reminders can be late.** Android may take up to an hour, so 20:00 is the latest choice. A phone that was off shows the missed reminder when it is switched on.
- **Do not rely on phone fonts.** Bundle the fonts so letters and vowel marks look the same on every device.
