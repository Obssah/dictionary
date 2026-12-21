# Brand and design system

Colours, type and components. Values live in [design/tokens.json](../design/tokens.json); this page explains them. Part of the [master plan](00-master-plan.md).

## The idea: the painted city

Harar's alleys are flat blocks of strong colour that meet at clean edges. The app does the same. One solid wall of colour tells you where you are, on clean white, with dark text. No gradients and no shadows.

Three shapes repeat:

- **The gate**: the app mark.
- **The niche**: an arch that holds a sound, a letter or a person.
- **The weave**: progress, as stitches in a bar or a coiled basket.

These are our drawings, not copies of real patterns. Harari advisers must check the gate, the basket and the house before release.

## Name

Still open. "Harari Dictionary" is the working title. These notes are to help the owner decide; the Harari meanings must be confirmed by a native speaker.

| Name | For | Against |
|---|---|---|
| Gey Sinan | Reported as the language's own name | Hard to search for if you do not know it |
| Sinan | Short, easy to say | Also a common personal name |
| Five Gates | Clear in English, fits the journey | Says nothing about language |
| Jugol | The walled city itself | A place name; may need permission |
| Bari | Short, reported as "gate" | Also an Italian city |

**Recommendation:** test "Gey Sinan" with the subtitle "Learn Harari". Check app stores and trademarks first.

## Colour

| Area | Light wall | Dark wall | Text on it, light / dark |
|---|---|---|---|
| Learn | `#00776B` teal | `#5CCFC1` | White / near black |
| Dictionary | `#B3206A` magenta | `#F48ABB` | White / near black |
| Practice | `#F5B21A` saffron | `#F7C14B` | Near black / near black |
| Culture | `#BF431D` clay | `#F5906E` | White / near black |
| Me | `#3F4DA8` blue | `#A3AEF5` | White / near black |

Each area has four values: `wall`, `on` (text on the wall), `tint` (soft background) and `ink` (coloured text and icons on white).

**Contrast is measured, not guessed.** All 92 pairs in both themes meet WCAG AA. See the [contrast table](../design/contrast.md).

Rules:

- One wall colour per screen.
- Saffron never carries white text.
- Green and red are only for answers, and always come with an icon and words.

## Type

| Script | Font | Line height |
|---|---|---|
| Latin | Onest, then Noto Sans for rare letters | 1.5 |
| Ethiopic | Noto Sans Ethiopic | 1.65 |
| Arabic | Noto Naskh Arabic | 1.8 |

| Style | Size / line | Use |
|---|---|---|
| Headword | 56 / 84 | The word on its entry and review card |
| Display | 30 / 38 | Main heading |
| Title | 22 / 30 | Screen and question titles |
| Heading | 18 / 26 | Sections and buttons |
| Body | 16 / 24 | Reading |
| Small | 14 / 20 | Supporting text |
| Caption | 12 / 16 | Tabs and tags |

All text grows with the phone's text size setting, up to 200%.

## Space, shape and size

- Spacing: 4, 8, 12, 16, 24, 32, 48.
- Corners: 6 small, 12 normal, 20 for sheets, full arch for niches.
- Touch targets: at least 44px. Main buttons are 52px high.
- Icons: [Lucide](https://lucide.dev), 24px, 2px line.

## Components

![Component library, light theme](assets/components-light.png)

![Component library, dark theme](assets/components-dark.png)

Open [components.html](../design/screens/components.html) to see them live.

| Component | States |
|---|---|
| Button | Primary, secondary, text, not available |
| Chip, tile | Normal, selected, used |
| Answer option | Normal, selected, correct, not correct |
| Search field | Empty, typing, clear |
| Audio control | Play, slow, voice choice. Playing: icon moves and the label says "Stop" |
| Entry header | Headword, reading, optional Arabic, audio |
| Weave bar, basket | 0 to 100% |
| Journey node | Done, now, locked |
| Feedback sheet | Right, not yet |
| Tab bar | Five tabs; the current one has a colour bar, bold text and colour |

## Motion and touch

| Motion | Time | Use |
|---|---|---|
| Quick | 120 ms | Press, select |
| Move | 240 ms | Sheets, screens |
| Weave | 600 ms | New stitches after a lesson |

If the phone asks for reduced motion, changes are instant. A light tap marks a correct answer, a double tap marks "not yet". Both can be turned off.

## Mascot

A hyena mascot is **not** in the design. The plan says to test the idea with the community first.
