# Research findings

Checked on 21 December 2026.

**How to read this file**

| Label | Meaning |
|---|---|
| Confirmed | Stated by the official body or measured directly |
| Reported | Stated by a secondary source; needs a Harari adviser |
| Unverified | Sources disagree, or no source was found |

The web facts below come from search results, not from reading the full pages. The pages themselves could not be opened from the environment used. See [Pages still to read](#pages-still-to-read).

## Harar and its culture

| Fact | Label | Source |
|---|---|---|
| Harar Jugol was added to the World Heritage List in 2006 under criteria ii, iii, iv and v | Confirmed | [UNESCO 1189](https://whc.unesco.org/en/list/1189/) |
| It has 82 mosques, three from the 10th century, and 102 shrines | Confirmed | [UNESCO 1189](https://whc.unesco.org/en/list/1189/) |
| UNESCO calls the townhouse interiors the most spectacular part of the heritage | Confirmed | [UNESCO 1189](https://whc.unesco.org/en/list/1189/) |
| Shuwalid was inscribed as intangible heritage in 2023. It is an annual three-day festival marking the end of six days of fasting | Confirmed | [UNESCO 01845](https://ich.unesco.org/en/RL/shuwalid-festival-01845) |
| The wall dates from the 13th to 16th centuries; some sources credit Emir Nur (1551–68) | Reported | [UNESCO nomination file](https://whc.unesco.org/document/151989) |
| The wall has five historic gates (next table), and a sixth was added later, reportedly in 1889 | Reported | [Wikivoyage: Harar](https://en.wikivoyage.org/wiki/Harar) |
| Harari baskets (*ge mot*) are coiled and hung on house walls; about 30 types are recorded | Reported | [Harari people](https://en.wikipedia.org/wiki/Harari_people) and related pages; exact page to confirm |
| A traditional house (*gey gar*) has five raised platforms (*nadaba*) and seating by age and status | Reported | Search summary; exact page to confirm |

### The five gates

Spellings, sides and meanings all need a Harari adviser. Gate names differ between languages and even between speakers.

| Gate | Side | Reported meaning or origin |
|---|---|---|
| Assum Bari | North | Also called Fallana Gate |
| [Argob Bari](https://en.wikipedia.org/wiki/Argobba_Bari) | East | Gate of the Argobba |
| Suqutat Bari | Southeast | Named after farmland in front of the gate |
| [Badro Bari](https://en.wikipedia.org/wiki/Badro_Bari) | South | Named after the Battle of Badr |
| [Asmadin Bari](https://en.wikipedia.org/wiki/Asmadin_Bari) | West | Named after a 16th-century garad; also called Shoa Gate |

## The Harari language

| Topic | Label | What we know |
|---|---|---|
| ISO code | Reported | `har` |
| Scripts | Reported | Ethiopic is the main script today. Arabic was used earlier. Latin is used informally in the diaspora |
| Long vowels in Ethiopic | Reported | Written with a dot above the letter |
| Doubled consonants | Unverified | No clear rule found |
| Latin spelling | Unverified | No agreed standard found |
| Pronouns | Unverified | Two sources give different forms, for example for "he", "she" and plural "you" |
| Numbers, greetings, verb forms | Unverified | No reliable list found |
| Word order | Unverified | A thesis argues Harari is head-final; we have not read it |

**Conclusion:** the web is not good enough to teach from. All Harari must come from reviewed data.

## Existing apps

[Harari Word Translate](https://apps.apple.com/us/app/id6477797612) is on the App Store. Its listing describes translation between Harari, English, Amharic and Afaan Oromo, search by Latin or Ethiopic letters, favourites, and an experimental Harari pronunciation guide. The listing names a Cultural Heritage and Tourism Bureau.

It calls itself a translation and language-learning app, but the listing shows no structured course, exercises or review system. That is the gap this project fills. We found no Android app, but Google Play still needs a direct search.

## Amharic and Afaan Oromo resources

Check the licence of each one before using it.

| Resource | Notes |
|---|---|
| [DFS Glossary Dataset](https://akofada.shega.co/data) | English, Amharic and Afaan Oromo matched one to one; described as openly licensed; financial terms, so of limited use |
| [geezorg/data](https://github.com/geezorg/data) | Amharic word lists, some from printed dictionaries; licence unclear |
| [Amharic dictionaries at Cambridge](https://www.langcen.cam.ac.uk/resources/langa/data/am_104.html) | Listed as open access; terms not stated |
| [Lesan evaluation set](https://zenodo.org/record/3734260) | Amharic and English sentences; licence not checked |

No open Afaan Oromo dictionary turned up. Wiktionary extracts and Tatoeba still need checking.

**Synthetic voices.** Amharic voices appear to exist on Microsoft Azure, according to a third-party list. No native Azure voice for Afaan Oromo was found. Check the official language lists. No Harari voice was found, except the experimental guide in the app above.

## Fonts

Measured by reading each font file from [Google Fonts](https://github.com/google/fonts). The Ethiopic test covers the 355 characters of the main Ethiopic block, including the combining marks U+135D to U+135F. The extended Ethiopic blocks were not tested.

| Font | Ethiopic (of 355) | Arabic (of 37) | Latin reading letters missing |
|---|---|---|---|
| Noto Sans Ethiopic | 355 | 0 | Many |
| Noto Serif Ethiopic | 355 | 0 | Many |
| Noto Sans | 0 | 0 | None |
| Onest | 0 | 0 | ʾ ʿ ʃ |
| Alexandria | 0 | 36 | ʔ ǝ ɲ ʃ |
| Noto Naskh Arabic | 0 | 37 | Many |
| Noto Kufi Arabic | 0 | 37 | Many |
| Hanken Grotesk | 0 | 0 | ṭ ḥ ṣ ʾ ʿ ʼ ʔ ǝ ḍ ẓ ʃ |
| Figtree, Gabarito, Bricolage Grotesque, Atkinson Hyperlegible Next | 0 | 0 | ṭ ḥ ṣ and others |

**Suggested set:** Noto Sans Ethiopic for Ethiopic, Onest for Latin with Noto Sans as the fallback, and Noto Naskh Arabic for Arabic. Coverage is measured. How the marks look when drawn is not tested yet. Inter was not tested.

## Package versions

| Package | Version | Released |
|---|---|---|
| Flutter | 3.50.3 (newest tag found) | Not checked |
| flutter_riverpod | 3.5.0 | 2026-11-06 |
| go_router | 18.2.1 | 2026-12-14 |
| drift | 2.36.0 | 2026-12-09 |
| just_audio | 0.10.6 | 2026-06-29 |
| rive | 0.14.11 | 2026-08-03 |
| fsrs | 2.0.1 | 2025-06-20 |
| supabase_flutter | 2.18.5 | 2026-12-11 |
| record | 7.2.0 | 2026-11-11 |
| home_widget | 0.11.0 | 2026-12-14 |
| flutter_tts | 4.2.5 | 2026-01-05 |
| sqlite3_flutter_libs | 0.6.0+eol | 2026-02-15, end-of-life: do not use |

## Pages still to read

- [Harari language, Wikipedia](https://en.wikipedia.org/wiki/Harari_language): scripts, pronouns, sounds
- [Harari on Omniglot](https://omniglot.com/writing/harari.htm): letter tables, sample text
- [Harari thesis, Addis Ababa University](https://etd.aau.edu.et/bitstreams/c2270ed9-5468-45c2-bd8d-e4507b162c87/download): grammar, with example sentences
- [Harari grammar breakdown, Everything Harar](https://everythingharar.com/wp-content/uploads/2017/02/BreakdownHarariGrammerEH.pdf): community grammar notes; ask before reusing
- [Harar Jugol, UNESCO](https://whc.unesco.org/en/list/1189/) and its [nomination file](https://whc.unesco.org/document/151989): gates, houses, history
- [Shuwalid, UNESCO](https://ich.unesco.org/en/RL/shuwalid-festival-01845): the festival
- Wolf Leslau's published work on Harari: the main scholarly reference, under copyright
