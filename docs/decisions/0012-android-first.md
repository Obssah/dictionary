# 0012. Android first, iPhone later

**Status:** Accepted by the project owner. **Date:** 22 December 2026.

## Why we had to decide

An iPhone release needs a paid Apple account, and the first testers use Android. GitHub often has no Mac free, so the iPhone check held up every change.

## Decision

- Tests with people, and the first release, are on Android.
- The iPhone parts stay in the app. They passed on a simulator on 22 December 2026.
- The iPhone check runs only when somebody starts it: **Actions**, **Phones**, **Run workflow**.

## Other options

Remove the iPhone parts. That saves little, and they would have to be built again.

## What follows

- An iPhone problem may go unseen for a while. Run the check after larger changes, and before work on iPhone starts again.
- Then these remain: an Apple account, a look at the widget on a home screen, and the sound on an older iPhone.
