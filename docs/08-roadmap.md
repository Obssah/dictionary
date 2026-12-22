# Roadmap

Phases, people, risks, money and launch. Part of the [master plan](00-master-plan.md).

**The order has changed.** The app of Phase 2 is built first, with stand-in letters, and Harari comes in at the end. See [0011](decisions/0011-app-first-harari-last.md). The tasks in their new order are in the [handoff](../HANDOFF.md#next-tasks-in-order).

Phases end when their results are true, not on a date. Content speed decides the pace, so agree dates after Unit 1 is complete.

## Phases

```mermaid
flowchart LR
  P0[0 Blueprint] --> P1[1 Foundations] --> P2[2 First version] --> P3[3 Public launch] --> P4[4 Growth] --> P5[5 Depth]
```

| Phase | Work | Finished when |
|---|---|---|
| 0. Blueprint | Plan, design, workbook, documents | Everything is merged and the owner has answered the open questions |
| 1. Foundations | Name, spelling key, Unit 1 with audio, prototype tests, technical trials | Unit 1 is approved and recorded; five people per audience have tried the prototype; three scripts look right on real phones |
| 2. First version | Dictionary, Script course, Level 1, packs, review, closed beta | 50 beta users for four weeks, no lost progress, all shown Harari approved |
| 3. Public launch | Store releases, help page, support address | Live in both stores |
| 4. Growth | Sync, family circles, widgets, Level 2, web dictionary | Decided from what learners ask for |
| 5. Depth | Stories, teacher tools, community speech data | Decided with the community |

### Phase 1 in order

1. ~~Answer the open questions.~~ Done, see decision [0009](decisions/0009-provisional-answers.md). [Three remain](../HANDOFF.md#open-questions-for-the-project-owner).
2. Find the language lead, one reviewer and two voices.
3. Agree the Latin spelling key.
4. Complete Unit 1.
5. Test the prototype with the [script](04-ux-ui.md#usability-test-script).
6. Technical trials. Search, web, scripts and Afaan Oromo are [done on a computer](research/trials.md). Real phones and iPhone sound remain.
7. ~~Start the app.~~ [Built](../app/README.md) with stand-in letters.

## People

| Role | Needed from | Part or full time |
|---|---|---|
| Project owner | Now | Part |
| Language lead, Harari | Phase 1 | Part, paid |
| Reviewer, Harari | Phase 1 | Part, paid |
| Voices, one woman and one man | Phase 1 | A few days per unit, paid |
| Readers for Amharic and Afaan Oromo | Phase 1 | A few days, paid |
| Culture advisers | Phase 1 | Occasional |
| Flutter developer | Phase 1 | Full |
| Designer | Phase 1 and 2 | Part |
| Community contact | Phase 2 | Part |

## Risks

| Risk | Sign | Response |
|---|---|---|
| Harari arrives slowly | Unit 1 is not complete two months after the key is agreed | Pay for time, record sessions and write them up, launch with fewer units |
| Speakers disagree | The same row changes twice | Keep both forms; the language lead picks the main one |
| Culture shown wrongly | An adviser objects | Remove first, discuss after |
| One person holds everything | A single reviewer | Train a second before Unit 3 |
| Data is copied before a licence exists | Filled workbook in a public place | Private storage from the first day |
| Money runs out | Less than three months left | No servers to pay for; the app keeps working |
| Ethiopic looks wrong on some phones | Picture tests or beta reports | Bundled fonts, tests on real phones |

## Money

Free, with no ads. Costs are mostly people, then store fees and file hosting.

| Source | Good for |
|---|---|
| Heritage and language grants | Recording, reviewers |
| Diaspora associations | Launch, testers, donations |
| Sponsors | Named support on one page, never inside lessons |
| Donations | Running costs |

Publish a short yearly report of what came in and what it paid for.

## Launch

1. **Closed beta:** 50 people across the audiences, invited by advisers.
2. **Open beta:** anyone, with a clear "beta" label.
3. **Launch:** choose the date with the community. Shuwalid is a natural moment, if advisers agree.

Before launch:

| Needed | State |
|---|---|
| Store texts, pictures and instructions | [Ready](../store/README.md), except pictures with real Harari. Amharic and Afaan Oromo need a native reader |
| Privacy policy | [Ready](privacy.md), and in the app |
| Content credits | A page in the app, waiting for the names |
| Help page | In the app. Amharic and Afaan Oromo need a native reader |
| Accessibility check | Done by tests. Someone who uses a screen reader should still try it |
| Recovery test for a bad pack | Done |
| Support address | The owner chooses it |
| 12 testers for 14 days | Google asks this of [new personal accounts](../store/README.md#start-early-12-testers-for-14-days-) |
