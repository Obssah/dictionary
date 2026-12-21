# Language and content

Rules for scripts, spelling, tone and review. Part of the [master plan](00-master-plan.md).

> **No AI-written or machine-translated Harari, anywhere.** This includes examples in documents, tests and screens. Screens use alphabet letters in order and say so.

## Three scripts

| Script | Role | Rule |
|---|---|---|
| Ethiopic | Main script | Always stored. Shown first |
| Latin reading | Help for reading | Always stored. Fades as the learner improves |
| Arabic | Heritage | Optional. Shown only when a reviewer has added it |

All text is saved in Unicode NFC form. Fonts travel with the app, so letters look the same on every phone.

## Latin spelling key

A proposed key is in the workbook, on the sheet **Latin spelling**. It follows common use of the Ethiopic script and is **not** based on Harari data. Reviewers confirm or change each line before any words are collected.

What reviewers must decide:

1. Which letters stand for the same sound in Harari today.
2. How long vowels are written in Latin. Proposal: double the letter, `aa`, `uu`.
3. How long vowels are written in Ethiopic. Sources report a dot above the letter. Which Unicode mark should we type? See the [findings](research/findings.md#the-harari-language).
4. How doubled consonants are shown, in both scripts.
5. What to do when speakers differ. Proposal: one main form, and the others in `variants`.

The proposal uses letters most keyboards can type. Dots under letters, such as `ṭ`, are shown in the app, but search also accepts plain `t`.

## Grammar notes

A grammar note appears only when:

- a reviewer has filled in the examples on the **Grammar** sheet,
- the rule is explained in one or two plain sentences, and
- a second reviewer agrees.

Published descriptions disagree on basics such as pronouns and word order, so the app states no rule until then.

## Tone

| Label | Use |
|---|---|
| Neutral | Safe with anyone |
| Informal | Friends, children, close family |
| Respectful | Elders, guests, people you do not know |
| Religious | Said in a religious setting or with a religious meaning |

Every sentence also records who it is addressed to: a man, a woman, an elder, a child, a group or anyone. If only one form is known, the app says which one it is.

## Review

```mermaid
flowchart LR
  A[draft] -->|second native speaker checks| B[reviewed]
  B -->|language lead agrees| C[approved]
  C --> D[Shown to learners]
  B -->|problem found| A
  C -->|learner report is right| A
```

| Role | Who | Does |
|---|---|---|
| Contributor | Native speaker | Writes the Harari |
| Reviewer | A different native speaker | Checks spelling, meaning and tone |
| Language lead | Trusted by both | Settles differences, approves |
| Translation reader | Native reader of Amharic or Afaan Oromo | Checks the drafts |
| Culture adviser | Community elder or scholar | Approves notes, names and pictures |

Two different people must check each item. Only `approved` content is shown as verified. A beta build may show `reviewed` content with a "Not yet reviewed by a language lead" label.

**When speakers disagree,** keep both forms. Mark one as main and note where the other is used.

## Amharic and Afaan Oromo

The drafts in the workbook were written for this project and copy no dictionary. They may contain mistakes, so a native reader must approve them. Afaan Oromo uses the standard Latin spelling (Qubee).

## Writing culture notes

- One idea, at most 60 words.
- Name the source, or the adviser who said it.
- Use UNESCO figures for numbers.
- Do not call something "traditional" or "ancient" without a source.
- Sacred places and practices: ask first, and accept no as an answer.

## Licence and ownership

Not decided yet. Recommendation:

| Material | Suggested licence | Why |
|---|---|---|
| App code | MIT or Apache 2.0 | Easy to reuse and fund |
| Words, sentences, notes | CC BY-SA 4.0 | Free to use, must credit, stays open |
| Voice recordings | CC BY-NC-SA 4.0, or by agreement with each speaker | A voice is personal |
| Raw collected data | Private repository until approved | Contributors can still withdraw |

Speakers and contributors must agree to the licence **before** their work is imported. See decision [0005](decisions/0005-keep-harari-data-private.md).
