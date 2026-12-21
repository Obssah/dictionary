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

**Filled workbooks do not go into this public repository** until the owner decides on the licence. See decision [0005](decisions/0005-keep-harari-data-private.md).

## Checks

```bash
python3 content/tools/validate.py path/to/workbook.xlsx
```

| Check | Built |
|---|---|
| Sheets and headings unchanged, dropdowns present | Yes |
| IDs valid and used once | Yes |
| English, Amharic and Afaan Oromo not empty | Yes |
| Values are in the lists | Yes |
| Script matches the column, standard Unicode form, no stray spaces | Yes |
| Reviewed or approved rows have Harari and a reviewer | Yes |
| Audio file names are valid | Yes |
| Audio files exist, with the right length and loudness | Phase 1 |
| Latin reading follows the agreed key | Phase 1, after the key is agreed |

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
- Name files `W0001_f.wav`, or `W0001_f_slow.wav`.

**After**

- Listen once with the text in front of you.
- Trim, set all files to the same loudness (−19 LUFS for mono speech), and keep the original.
- A second speaker approves each file.

## Building a pack (Phase 1)

1. Take only `approved` rows.
2. Write the database described in the [architecture](06-architecture.md#content-database).
3. Convert audio, and skip files that have not changed.
4. Write `manifest.json` with sizes and SHA-256, then sign it.
5. Install the pack in a test app and open every item.

Version numbers are dates: `2027.03.1`. A bad pack is fixed by publishing the previous one under a new number.

## Corrections

Every entry has "Report a problem". A report carries the item ID, the pack version and a message, and nothing about the learner. The item goes back to `draft` if the report is right.

## Withdrawing consent

If a speaker or contributor withdraws, remove their files from the next pack within 14 days. `consent_id` on each audio row shows which files are theirs.
