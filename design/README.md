# Design files

| File | What it is |
|---|---|
| [tokens.json](tokens.json) | The only place to change colours, type, spacing, radius and motion |
| [contrast.md](contrast.md) | Computed contrast for every text and background pair |
| [screens/index.html](screens/index.html) | Clickable prototype. Open it in a browser; no server is needed. Also [on the web](https://obssah.github.io/dictionary/), updated when `main` changes |
| [screens/components.html](screens/components.html) | Component library in both themes |
| [fonts/](fonts) | Fonts, with their open licences |
| [icons/](icons) | Licence for the Lucide icons used in the screens |

The saved pictures are in [docs/assets/screens](../docs/assets/screens).

## After a change

Rebuild the colours and the contrast table. This stops with an error if a pair misses WCAG AA:

```bash
node design/tools/build.mjs
```

Save every screen again and check it. This needs [Playwright](https://playwright.dev) installed:

```bash
node design/tools/capture.mjs
```

The check looks for overlapping text, text leaving its box, touch targets under 44px, covered buttons and broken links between screens. It then opens every screen on three phone sizes and checks that each button can be tapped. "Scrolls" is only a note: that screen is longer than the phone, as Settings is.

## Sample letters

Until reviewed Harari exists, the screens show the Ethiopic alphabet in order (ሀሁሂ, ለሉሊ) and say so. **Never replace it with Harari from the web or from an AI tool.**
