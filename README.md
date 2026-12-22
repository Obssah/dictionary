# Harari Dictionary (working title)

A mobile app that teaches the **Harari language**. It is a dictionary where every entry is a small lesson, with a gamified course built on top. People learn Harari through **English**, **Amharic** or **Afaan Oromo**.

The app is for the international community, Harari families in the diaspora, and people across Ethiopia. It will be free, with no ads.

![Five screens of the running app](docs/assets/app.png)

*The app is built. The Ethiopic text in it is the alphabet in order, used as a placeholder. It is not Harari.*

## Status

**The app works with placeholder letters. The real Harari comes in at the end, in one step.** That order is the owner's [decision](docs/decisions/0011-app-first-harari-last.md).

| Part | State |
|---|---|
| Product decisions and master plan | Done |
| Fact check on Harar and the Harari language | Done from search results; advisers must confirm the marked items |
| Design system and 41 app screens | Done; needs testing with people |
| Excel/CSV workbook for Harari words | Done; the Harari columns wait for native speakers |
| Detailed documents and decision records | Done |
| Technical trials | Done on a computer; real phones remain |
| Content tools: checks and signed packs | Done and tested |
| [App](app/README.md): lessons, dictionary, review, culture, progress, three languages | Built and tested on a computer; real phones remain |
| Bringing the real Harari into the app | Rehearsed from workbook to sound |
| Harari words, reviewers and voices | **Waiting for people** |
| Name, licence and home for the data | [Decided](docs/decisions/0009-provisional-answers.md); [harari-data](https://github.com/Obssah/harari-data) is ready, and [public for now](docs/decisions/0010-data-public-for-now.md) |

## Start here

1. [HANDOFF.md](HANDOFF.md): what is done, what is next, and what the owner must decide.
2. [docs/00-master-plan.md](docs/00-master-plan.md): the full blueprint.
3. [Workbook guide](content/templates/HOW-TO-FILL.md): how to add Harari words.
4. [Try the prototype](https://obssah.github.io/dictionary/) on a phone or computer. The [design files](design/README.md) are in this repository.

| Document | About |
|---|---|
| [Product vision](docs/01-product-vision.md) | Audiences, principles, measures |
| [Learning design](docs/02-learning-design.md) | Course, exercises, review |
| [Language and content](docs/03-language-and-content.md) | Scripts, spelling, review process |
| [UX and UI](docs/04-ux-ui.md) | Flows and every screen |
| [Design system](docs/05-brand-design-system.md) | Colours, type, components |
| [Architecture](docs/06-architecture.md) | Data, offline packs, testing |
| [Content pipeline](docs/07-content-pipeline.md) | From workbook to app, recording guide |
| [Roadmap](docs/08-roadmap.md) | Phases, people, risks, money |
| [Decisions](docs/decisions/README.md) | Why we chose what we chose |
| [Research findings](docs/research/findings.md) | Facts, sources and confidence |
| [Technical trials](docs/research/trials.md) | What works, what does not |

## One rule above all

**No AI-written or machine-translated Harari, anywhere.** Harari words, sentences and audio come only from native speakers and reviewers. If a Harari form is not reviewed, it is marked as unverified and does not reach learners.

## Licence

- **Code:** [MIT](LICENSE).
- **Documents, designs, templates and pictures:** [CC BY-SA 4.0](LICENSE-CONTENT.txt).
- **Fonts and icons:** their own open licences, next to the files.
- **Voices:** by agreement with each speaker. There are none in this repository.
