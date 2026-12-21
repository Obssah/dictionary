# Master plan

The blueprint for a mobile app that teaches Harari. For current progress and the task list, see [HANDOFF.md](../HANDOFF.md). For sources, see [research/findings.md](research/findings.md).

## Contents

1. [Goal](#1-goal)
2. [Decisions](#2-decisions)
3. [Product](#3-product)
4. [Learning design](#4-learning-design)
5. [Language and content rules](#5-language-and-content-rules)
6. [UI/UX design](#6-uiux-design)
7. [Harari content workbook](#7-harari-content-workbook)
8. [Architecture](#8-architecture)
9. [Files to produce](#9-files-to-produce)
10. [Roadmap](#10-roadmap)
11. [Risks](#11-risks)
12. [Quality checks](#12-quality-checks)

## 1. Goal

Build a world-class, interactive dictionary that teaches people Harari: words, sentences, writing, grammar and the right tone. Learners use it through English, Amharic or Afaan Oromo.

**Who it is for**
- International learners and travellers
- Harari families in the diaspora, who often understand Harari but cannot read Ethiopic script
- Ethiopians who speak Amharic or Afaan Oromo
- Harari youth
- Teachers

**The gap.** One Harari app was found, a word translation tool. We found no structured course with lessons, exercises, review and native audio.

## 2. Decisions

| Topic | Decision | Why |
|---|---|---|
| Technology | Flutter | One codebase for iPhone, Android and web. It draws its own text, so Ethiopic looks the same on every phone |
| Money | Free, no ads, community-funded | Keeps the app open to everyone, including inside Ethiopia |
| Default language | English, with Amharic and Afaan Oromo | Serves the international and Ethiopian communities |
| Offline | Works fully offline | Data is costly or unreliable for many learners |
| Harari content | From native speakers only | Online sources are thin and disagree |
| Name | Open | Shortlist: Gey Sinan, Sinan, Five Gates, Jugol, Bari |

## 3. Product

**A learning dictionary.** Every entry is a mini-lesson, and every lesson feeds the dictionary. People can look a word up or follow the course, and both lead to one personal word list with smart review.

A course is defined as *target language + base language*. Version 1 offers Harari from English, Amharic and Afaan Oromo. The same engine can teach other languages later.

**Signature features**

1. **Living entries.** Large headword, native audio at normal and slow speed, a male and a female voice, letters you can tap to hear, meanings in three languages, examples, word forms and a culture note.
2. **Script coach.** Ethiopic with a Latin reading that fades as the learner improves. Arabic script is optional. Search accepts Latin typing, Ethiopic, English, Amharic or Afaan Oromo.
3. **Grammar lens.** Tap any word in a sentence to see its root, endings, person, gender and tense. Labels show tone: neutral, informal, respectful or religious.
4. **Jugol Journey.** The learning path is a walk through the historic gates into the walled city. Units are neighbourhoods and markets.
5. **Scenes.** Illustrated places in Harar, such as a house, a market and a coffee gathering, with objects that speak when tapped.
6. **Basket of words.** Review progress is shown as weaving a Harari basket. There are streaks and daily goals, but no "lives" that punish mistakes.
7. **Voices of Harar.** Learners record themselves and compare with a native speaker.
8. **Everyday reach.** Word of the day, share cards, a home-screen widget and a Telegram channel. Family circles come later.
9. **Offline packs.** Small downloads for low-data use.

## 4. Learning design

**Levels:** Script and Sounds → A1 → A2 → B1.

**Lessons** take 5 to 7 minutes and move from recognising, to recalling, to producing.

| Stage | Exercises |
|---|---|
| Recognise | Listen and pick, match pairs |
| Recall | Fill the gap, build the sentence, type what you hear |
| Produce | Trace the letter, speak and compare, dialogue role-play |

**Review** uses FSRS, an open spaced-repetition algorithm, running on the device.

## 5. Language and content rules

- **No AI-written or machine-translated Harari is ever shown to learners.** It comes only from the reviewed workbook.
- Amharic and Afaan Oromo may start as drafts from existing translations. A native reader must approve them.
- Every item has a status: `draft` → `reviewed` → `approved`. Only approved content is shown as verified.
- The content model carries three scripts: Ethiopic, Latin reading, and optional Arabic.
- Spelling rules are agreed with reviewers before words are collected.
- Every recording needs the speaker's written consent.

## 6. UI/UX design

### Design idea: the painted city

Harar's alleys are flat blocks of strong colour meeting at clean edges. That suits a solid-colour design with no gradients.

- Each area of the app gets its own wall colour, such as teal, magenta or saffron, on clean white with dark text.
- Basket-weave geometry carries progress and decoration.
- Gate arches and wall niches shape the containers.
- Surfaces are flat, using borders and tone in place of shadows.

A friendly hyena mascot is optional and must be tested with the community first.

### UX work

- Personas and journey maps for the international learner, the diaspora family, and the Amharic or Afaan Oromo speaker
- App map with five tabs: **Learn, Dictionary, Practice, Culture, Me**. Search is always one tap away
- User flows: first run, look up a word, take a lesson, review, save a word, go offline, change language
- Every screen described in all its states: empty, loading, error, offline, first time
- Rules for three scripts on one screen, longer text in other languages, and one-handed use
- Accessibility: WCAG AA contrast in both themes, screen-reader support, text scaling, reduced motion, and feedback that never relies on colour alone
- A guide for the app's wording, and a usability test script

### UI work

- Design system: colour tokens for light and dark, type scale for three scripts, spacing, radius, icons, patterns, motion and haptics
- Components: buttons, chips, search field, audio control, word tile, entry header, progress weave, journey node, exercise parts, feedback sheet, bottom sheets, navigation bar
- About 35 phone screens at 390×844, plus a clickable prototype of the main journeys

| Group | Screens |
|---|---|
| First run | Splash, welcome, base language, goal and reason, script comfort and daily goal |
| Learn | Home, Jugol Journey map, unit detail |
| Lesson | Listen and pick, match pairs, build the sentence, type what you hear, trace the letter, speak and compare, feedback sheet, lesson complete |
| Dictionary | Dictionary home, search results, word entry, sentence with grammar lens, conjugation table, alphabet chart, letter detail |
| Practice | Practice hub, review card, My Words basket |
| Culture | Culture hub, culture card, scene explorer |
| Me | Profile and progress, achievements, settings, offline downloads |
| System | Empty, offline and error states, share card, word-of-the-day widget, app icon options |
| Dark theme | Home, word entry, lesson, journey, review |

Any Harari shown in mockups is labelled as sample content until reviewed data replaces it.

## 7. Harari content workbook

An Excel file with matching UTF-8 CSV files. English, Amharic and Afaan Oromo are filled in as drafts, so it is clear which Harari items are needed. The columns to fill are coloured, and dropdowns prevent typing mistakes.

| Sheet | Already filled in | Harari to add |
|---|---|---|
| Words (about 300) | ID, unit, topic, English, part of speech, Amharic, Afaan Oromo | Ethiopic, Latin reading, Arabic (optional), gender, plural, verb root, tone, variants, notes, audio file |
| Sentences (about 100) | ID, unit, English, Amharic, Afaan Oromo, who is addressed | Harari, Latin reading, word-by-word meaning, literal meaning, tone, audio file |
| Verb forms (12 verbs) | Verb, tense, person | Each form |
| Grammar | Pronouns, possessives, demonstratives, question words, "to be", negation, numbers | Harari forms |
| Alphabet | Ethiopic letters | Used in Harari or not, sound, example word, audio file |
| Dialogues, culture notes, proverbs | Prompts and structure | Text and checking |
| Latin spelling key | Proposed spelling per sound | Confirm or correct |
| Read me and lists | Instructions, status labels, dropdown values | Nothing |

Fill in the Latin spelling key first, because every other sheet depends on it.

## 8. Architecture

```mermaid
flowchart LR
  A[Harari workbook] --> B[Validator]
  B --> C[Content pack: database and audio]
  C --> D[Download server]
  D --> E[App: content database]
  F[App: user database] --> G[Lessons, search, review]
  E --> G
  F -. optional, later .-> H[Account sync]
```

| Part | Choice |
|---|---|
| State and navigation | Riverpod, go_router |
| Local data | Drift on SQLite with full-text search |
| Content | Versioned offline packs, kept apart from user data |
| Audio and animation | just_audio, record, Rive |
| App languages | English, Amharic and Afaan Oromo, using Flutter's gen-l10n |
| Accounts | Guest mode by default. Optional sign-in and sync later, using Supabase |
| Testing | Unit and widget tests, plus image tests that catch Ethiopic display errors |
| Delivery | GitHub Actions for tests and store builds |
| Analytics | Minimal and privacy-first |

Versions checked so far are in [research/findings.md](research/findings.md#package-versions).

## 9. Files to produce

```
README.md                          overview and status
HANDOFF.md                         next tasks and open questions
docs/
  00-master-plan.md                this file
  01-product-vision.md             audiences, principles, competitors, success measures
  02-learning-design.md            curriculum, lesson structure, exercises, review, gamification
  03-language-and-content.md       scripts, Latin spelling key, grammar, tone, review process, licence
  04-ux-ui.md                      app map, flows, every screen with its states, accessibility, test script
  05-brand-design-system.md        name shortlist, colours with contrast table, type, icons, components, motion
  06-architecture.md               data model, offline packs, security, testing, delivery
  07-content-pipeline.md           workbook rules, validation, audio recording guide, pack build
  08-roadmap.md                    phases, roles, risks, funding, launch
  research/findings.md             facts, sources, confidence
  research/trials.md               results of the technical trials
  decisions/                       short decision records
  assets/screens/                  every screen as an image
design/
  tokens.json                      colour, type, spacing and radius tokens
  contrast.md                      computed contrast of every pair
  screens/                         clickable prototype and component library
  tools/                           build and check scripts
  fonts/, icons/                   bundled files and their licences
content/templates/
  harari-content-template.xlsx     the workbook
  csv/                             the same sheets as CSV
  HOW-TO-FILL.md                   guide to each column
  tools/                           builds the template, checks workbooks and recordings, builds packs
trials/phase_1/                    technical trials, not the app
```

## 10. Roadmap

| Phase | Result |
|---|---|
| 0. Blueprint | Plan, design, workbook and documents in this repository. No app code |
| 1. Foundations | Final name and brand, user testing of the prototype, first batch of Harari content, technical trials |
| 2. First version | Dictionary, Script course, Level 1, offline packs and review, then a closed beta |
| 3. Public launch | App Store and Google Play |
| 4. Growth | Sync, family circles, widgets, Level 2, public web dictionary |
| 5. Depth | Stories, teacher tools, community speech data |

## 11. Risks

| Risk | Response |
|---|---|
| Harari content arrives slowly | Build the workbook early, collect in small batches by unit, launch with Level 1 only |
| Spelling differs between speakers | Agree the spelling key first and record variants instead of deleting them |
| Culture shown wrongly | Harari advisers approve names, stories and pictures before release |
| Content copied from this public repository | Choose the licence and the home for the data before the first import |
| Funding runs short | Keep running costs low: offline first, few servers |

## 12. Quality checks

- **Workbook:** all sheets present, headers match the guide, IDs unique, dropdowns work, no blank draft cells, Ethiopic survives saving and reopening.
- **Documents:** every link and image works, and diagrams show on GitHub.
- **Screens:** each one is looked at in light and dark, with no clipped or overlapping text, and touch targets of at least 44px.
- **Tokens:** the repository, design files and screens use the same values, and text contrast meets WCAG AA.
- **Harari:** nothing is shown as verified without a named reviewer.
