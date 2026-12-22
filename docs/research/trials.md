# Technical trials

Results of the Phase 1 trials in the [roadmap](../08-roadmap.md#phase-1-in-order). Run on 21 December 2026 with Flutter 3.50.3 on a Linux computer. The code is in [trials/phase_1](../../trials/phase_1/README.md).

| Trial | Result | What it means |
|---|---|---|
| Three scripts drawn by Flutter | **Works** on a computer and in Chromium | Bundled fonts are the right choice. Still to do on real phones |
| Text at 200% | **Works.** Lines wrap, marks stay in place | Keep generous line heights |
| Amharic in Flutter's own texts | **Works** | Nothing to do |
| Afaan Oromo in Flutter's own texts | **Missing**, but we can add it | About 25 words for buttons, days and months; see below |
| Search, 5,000 entries | **Works.** Under 3 ms when there is a match | Meets the 100 ms target on a computer |
| Search with a spelling slip | **Works**, 26 to 41 ms on a computer | May pass 100 ms on a slow phone. Run it only after typing stops |
| Search on the web | **Works** with SQLite as WebAssembly | About the same speed as above |
| Size of the web version | About 4 MB compressed for the first visit | Too heavy for a quick look-up on slow data. The public web dictionary needs a lighter page |
| Review with FSRS | **Works.** Days between reviews when each answer is Good: 0, 4, 14, 45, 135, 372 | Limit the longest gap to 180 days in Level 1 |
| Packages together | **Install together:** drift, sqlite3, fsrs, go_router, flutter_riverpod, just_audio, record | Only sqlite3 and fsrs were really used. Not tried: rive, supabase_flutter, home_widget, flutter_tts |
| Opus sound on iPhone | **Works** on a simulator of the iPhone 17 (22 December 2026) | Still to hear on an older iPhone. AAC is the fallback |
| Sound, microphone, reminders, widget, icons on Android 14 | **Work** on an emulator (22 December 2026) | Still to try on a real phone |
| Microphone, reminders, icons on iPhone | **Work** on the same simulator. The icon was checked by eye, because iOS waits for a tap on OK | Still to try on a real iPhone |
| Widget on iPhone | **Built into the app.** Nobody has seen it on a home screen yet | Look at it on an iPhone. It needs the owner's Apple account |
| 5,000 words in the real app | **Works** on a computer (22 December 2026): opens in 0.16 s, answers in 9 ms, finds a slip in 11 ms | A cheap phone is perhaps ten times slower, and would still meet the target |
| Low-cost Android phone | **Not tested.** Needs the phone. A small emulator with Android 7 and 1 GB of memory stands in for it on GitHub: the app opens in 2 to 4 seconds and uses 52 MB | Check scripts, search speed and start-up time |

## Afaan Oromo

Flutter has texts for its own parts, such as "OK" in a date picker, in Amharic but not in Afaan Oromo. Without help, the app shows an error in Afaan Oromo.

The trial adds the language with three small classes in [oromo.dart](../../trials/phase_1/lib/oromo.dart). Anything not translated falls back to English. A native reader must write the final words, including the names of days and months.

## Flutter has changed

In this version of Flutter, the Material and Cupertino parts are separate packages, `material_ui` and `cupertino_ui`. The old imports still work but are marked as deprecated. **Start the app with the new packages.** Most guides on the web still show the old way.

## Search rules that were tried

- Capital letters, dots, long marks and apostrophes are ignored.
- Ethiopic letters that often share a sound count as the same. This follows common use of the script. **Harari reviewers must confirm it.**
- One missing, extra, wrong or swapped letter is forgiven, for words of three letters or more.
