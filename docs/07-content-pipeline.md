# Content pipeline

From a native speaker's words to the phone. Part of the [master plan](00-master-plan.md).

```mermaid
flowchart LR
  A[Workbook] --> B[validate.py]
  B -->|problems| A
  B --> C[Review meeting]
  C --> D[Record audio]
  D --> E[Build pack]
  E --> F[Beta group]
  F --> G[Publish]
```

## Workbook

- Blank file: [harari-content-template.xlsx](../content/templates/harari-content-template.xlsx)
- Guide for contributors: [HOW-TO-FILL.md](../content/templates/HOW-TO-FILL.md)
- The same rows as CSV: [content/templates/csv](../content/templates/csv)

One person at a time owns the master copy. Others send their rows to that person.

**Filled workbooks never go into this repository.** They go into [harari-data](https://github.com/Obssah/harari-data), which is [public for now](decisions/0010-data-public-for-now.md).

## Checks

```bash
python3 content/tools/validate.py path/to/workbook.xlsx
```

| Check | Built |
|---|---|
| Sheets and headings unchanged | Yes |
| IDs valid and used once | Yes |
| English, Amharic and Afaan Oromo not empty | Yes |
| Values are in the lists | Yes |
| Letters belong to the script of the column, so no Russian “а” in Latin | Yes |
| One form in each cell, and no dates, formulas or lone dashes | Yes |
| No column was sorted, moved or copied down by itself | Yes |
| Reviewed or approved rows have Harari and a reviewer | Yes |
| Audio file names are valid | Yes |
| Recordings: format, length, loudness, silence at both ends, none saved twice under two names, one voice for each speaker | Yes, when a pack is built |
| Every approved row has a recording | Phase 1 |
| Latin reading follows the agreed key | Phase 1, after the key is agreed |

The checker gives three answers:

- **Problems** stop a pack. A person corrects them.
- **Please look** does not stop anything. It lists what may be right but looks odd: rows that are filled but not approved, a word with the Harari of another word, rows that are gone, an example word without its letter, Ethiopic and Latin that begin with different sounds.
- **Nothing at all** about what cannot be seen. Stray spaces, hidden marks and dots typed as separate letters are put right when the workbook is read. Dropdowns lost in another program do not matter either.

### What stays out of the app

Anybody can open a pack, so it holds no names except those in `credits.txt`. These never go in: `reviewer`, `notes`, and columns that people added. `your_source` of a culture note goes in only if exactly the same name is in `credits.txt`.

To rebuild the **blank** template after a planned change:

```bash
python3 content/tools/build_template.py
```

This overwrites the template. Never point it at a filled workbook.

## Work in batches

One unit is one batch: 30 words and 10 sentences.

1. A contributor fills in the unit.
2. The checker runs. Problems go back the same day.
3. A reviewer reads every row aloud with the contributor.
4. The language lead approves.
5. Two voices record.
6. The pack is built and the beta group tries it.

Do U01 completely, audio included, before starting U02. It will show every weak point in the process.

### The simple list

The workbook has many columns. Somebody who only wants to translate gets [harari-words.xlsx](../content/speakers/harari-words.xlsx) instead: English, Amharic, Afaan Oromo, and an empty place for the Harari. They sign the [consent form](https://github.com/Obssah/harari-data/blob/main/consent/README.md) first.

What comes back goes into the workbook in `harari-data`, as drafts:

```bash
python3 content/tools/speaker.py apply harari-words.xlsx --workbook ../harari-data/harari-content.xlsx
```

Harari that is already there is never replaced; the tool names the rows where two speakers differ. A reviewer still reads and approves every row. **The filled list never goes into this repository.**

## Recording guide

**Before**

- Written consent: name, what is recorded, where it is used, licence, payment, and how to withdraw.
- At least one woman and one man, both native speakers.
- Only `approved` rows are recorded.

**Setting up**

| Item | Choice |
|---|---|
| Room | Small, quiet, with soft surfaces. No fan or fridge |
| Microphone | Any good USB or phone microphone, 15 to 20 cm away, slightly to the side |
| Format | WAV, 48 kHz, 24-bit, mono |
| Level | Peaks between −12 and −6 dB. Never clipped |

**Recording**

- Say each word twice at normal speed, then once slowly.
- Speak as you would to a friend, not as in a speech.
- Leave half a second of silence at both ends.
- Be quiet for two seconds after every time, so that a whole list can be recorded in one go.
- Name files `W0001_f.wav`, or `W0001_f_slow.wav`.
- Put them in a folder named after the speaker's consent form: `recordings/C001/W0001_f.wav`.

**After**

- Listen once with the text in front of you.
- Trim, set all files to the same loudness (−19 LUFS for mono speech), and keep the original.
- A second speaker approves each file.

### Cutting a long recording

Nobody needs to cut and name hundreds of files by hand. This makes a page to read from, for the approved rows of a unit:

```bash
python3 content/tools/cut.py list U01 --workbook ../harari-data/harari-content.xlsx --out ../harari-data/sessions/U01
```

This cuts the recording, sets the level and names the files:

```bash
python3 content/tools/cut.py cut session.wav ../harari-data/sessions/U01.tsv --speaker C001 --voice f --recordings ../harari-data/recordings
```

- **A cough or a word left out does not shift the names.** The slow one must be the longest of each three. If the order is lost, nothing is cut, and a label file waits to be corrected in [Audacity](https://www.audacityteam.org). `python3 content/tools/cut.py -h` says how.
- **Listen to every file** on the page that it makes. A word that was skipped while another was said six times can only be heard.
- Files that crackle or are too quiet are not written. The tool lists what to record again.
- Tried with a computer voice reading English, not yet with a person.

## Building a pack

Install what the tools need. Sound also needs `ffmpeg`:

```bash
pip install -r content/tools/requirements.txt
```

Make a signing key once. Keep it out of every repository, with a safe copy. The command prints the public key that goes into the app:

```bash
python3 content/tools/build_pack.py --new-key ~/harari-pack.key
```

Build:

```bash
python3 content/tools/build_pack.py workbook.xlsx --key ~/harari-pack.key --version 2027.03.1 --out packs --audio recordings --credits credits.txt
```

The builder:

1. Stops if the workbook or a recording has a problem.
2. Takes only rows where the Harari is `approved`. Amharic and Afaan Oromo go in only when `translation_status` is `approved` too.
3. Leaves out `notes`.
4. Evens out loudness and converts sound to Opus.
5. Writes `manifest.json` with sizes and SHA-256, and signs it.
6. Never overwrites a published version.
7. Refuses a recording that is not in a consent folder, and stores the form number as `consent_id`.

## Amharic and Afaan Oromo

Each language has one sheet for a native reader, in [content/readers](../content/readers). The reader needs only Excel or LibreOffice, no GitHub. They write where a draft is wrong, and say when a part is read.

Apply the file that comes back. Add `--workbook` with the path of `harari-content.xlsx`, so that words and sentences go into the real workbook:

```bash
python3 content/tools/readers.py apply content/readers/amharic.xlsx --workbook ../harari-data/harari-content.xlsx
```

```bash
cd app && flutter gen-l10n && flutter test
```

If the file has a mistake, such as a lost `{n}`, nothing changes and the tool names the row. A draft corrected in its own place counts too.

**Read what the tool prints.** It shows the comments of the reader, their answer to the first question, and rows that nobody has read. Rows that nobody has read are not approved.

When both languages have read all words, or all sentences, those rows become `approved`. After any change to the texts of the app, make new sheets with `python3 content/tools/readers.py make`; a test reminds you. Do not do that while a reader is still working on one.

`credits.txt` is a list of names, one on each line, for the page **Thanks to** in the app. Only people who ticked "Show my name" on the consent form belong there, written as they wrote it.

## Into the app

Until real Harari exists, the app holds a [sample pack](decisions/0011-app-first-harari-last.md). One command puts the real one in its place, after checking its signature and every file:

```bash
python3 content/tools/build_pack.py --install packs/2027.03.1 --public-key <public key> --app app
```

Then build for the stores. This build refuses to open if it still has sample letters:

```bash
cd app && flutter build appbundle --dart-define=STORE=true
```

- Not everything must be ready. A unit appears when its first words are approved, a dialogue when all its lines are, and a letter that Harari does not use is left out.
- Open every new item once in the app before release.
- **Do not commit the real pack here** while the licence for it is not agreed with the speakers. The sample stays in the repository.

The whole step is rehearsed on every change, with letters and a plain tone. It makes three packs: a full one, a rich one where the cells that may stay empty are filled too, and an early one with a handful of words:

```bash
python3 content/tools/rehearse.py /tmp/rehearsal
```


Version numbers are dates: `2027.03.1`. A bad pack is fixed by publishing the previous one under a new number.

## Corrections

Every word and sentence has "Report a problem". A report carries the item ID, the pack version, what is wrong and a message, and nothing about the learner. It opens a new [issue](https://github.com/Obssah/dictionary/issues) with the text filled in, which needs a GitHub account. "Send it another way" shares the same text by message or email. The item goes back to `draft` if the report is right.

## Withdrawing consent

If a speaker withdraws, delete their folder, such as `recordings/C001`, and publish a new pack within 14 days. `consent_id` on each audio row shows which files are theirs.
