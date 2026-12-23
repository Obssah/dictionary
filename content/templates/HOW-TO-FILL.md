# How to fill in the Harari workbook

Open `harari-content-template.xlsx`. The files in `csv/` hold the same rows for people who cannot use Excel.

**Save your own copy first,** for example `harari-content-2027-01.xlsx`. Never upload a filled copy to this repository. Filled copies go into [harari-data](https://github.com/Obssah/harari-data).

## Three rules

1. **Only native speakers write the Harari.** No AI, no machine translation, no copying from websites.
2. **An empty cell is better than a guess.** Say why in `notes`.
3. **Do not change the `id`.** Everything is linked by it, including audio.

## Order of work

1. **Latin spelling.** Agree this with the other reviewers before anything else.
2. **Alphabet.** Mark which letters Harari uses.
3. **Words**, then **Sentences**, for unit U01. Then U02, and so on.
4. **Grammar** and **Verb forms**.
5. **Dialogues, Culture notes, Proverbs.**

## Colours

| Colour | Meaning |
|---|---|
| White | Already filled in |
| Yellow | Please fill in |
| Grey | Optional |
| Blue | For the reviewer |

## Easy to avoid

- **Sort the whole sheet, never one column.** Otherwise every word gets the meaning of another.
- **One form in each cell.** Others go into `variants`.
- **Not sure? Leave the cell empty.** Do not write `?` or `-`.
- Do not pull a cell down over other rows. That copies it.
- New rows go at the end, with the next free `id`.

## Typing Ethiopic

- Put spaces between words, not `፡`.
- Use an Ethiopic keyboard, such as Amharic on the phone or computer.
- For a long vowel, reviewers must first agree which dot to use and how to type it. Until then, write the word without the dot and put "long" in `notes`.
- If the letters look like boxes, install the free font [Noto Sans Ethiopic](https://fonts.google.com/noto/specimen/Noto+Sans+Ethiopic).

## Columns used on many sheets

| Column | What to write |
|---|---|
| `harari_ethiopic` | The Harari word or sentence in Ethiopic letters |
| `harari_latin` | The same in Latin letters, using the agreed spelling |
| `harari_arabic` | Optional. The same in Arabic script |
| `tone` | neutral, informal, respectful or religious |
| `variants` | Other forms people use. Separate them with a semicolon and say who uses them in brackets: `form (who uses it); form`. The app accepts them as right answers |
| `word_by_word` | The meaning of each Harari word, in Harari order, separated by a line: `I \| water \| drink`. As many parts as Harari words |
| `literal_meaning` | What it says exactly, if that differs from the English |
| `audio_file` | The file name, such as `W0001_f.wav` |
| `translation_status` | Status of the Amharic and Afaan Oromo |
| `harari_status` | Status of the Harari |
| `reviewer` | Name of the person who checked it. The app does not show it |

## Each sheet

| Sheet | Rows | What to do |
|---|---|---|
| Latin spelling | 48 | In `your_answer`, choose confirm, change, or not used in Harari. For "change", write the spelling in `correct_latin`. The proposals follow common use of the Ethiopic script. They are not based on Harari data |
| Words | 302 | Add the Harari, `gender`, `plural_ethiopic` and `tone`. Give verbs in the form you would look up in a dictionary, and say in `notes` which form it is |
| Sentences | 100 | Look at `addressed_to` first. The form may change for a man, a woman or an elder |
| Verb forms | 264 | Twelve verbs, in the present, past and command |
| Grammar | 92 | Translate each example. The app uses them to explain a rule |
| Alphabet | 258 | Choose yes, no, loanwords only, or not sure. `family` is the first letter of the row, and `form` is the column |
| Dialogues | 30 | Change the lines if a Harari speaker would say something else |
| Culture notes | 12 | Answer in English, Amharic or Afaan Oromo. Say who told you in `your_source`. The app shows the name only if that person agreed to be named |
| Proverbs | 10 | The theme is only an idea. Any proverb is welcome |

## Status

| Status | Meaning |
|---|---|
| `draft` | Nobody has checked it yet. Every row starts here |
| `reviewed` | A second native speaker has checked it. Add the name |
| `approved` | Ready for learners. Add the name |

The Amharic and Afaan Oromo are drafts and may contain mistakes. Please correct them.

## Audio file names

`id` + `_f` for a woman or `_m` for a man + `_slow` if spoken slowly. Examples: `W0001_f.wav`, `S0012_m_slow.wav`. The [content pipeline](../../docs/07-content-pipeline.md) has the recording guide.

## Check your file

This finds repeated ids, empty cells, letters of the wrong script, columns that slipped, and approved rows without a reviewer. It also lists what a person should look at. It needs Python and `openpyxl`:

```bash
python3 content/tools/validate.py harari-content-2027-01.xlsx
```
