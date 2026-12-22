# 0011. Build the app first, add the Harari last

**Status:** Accepted by the project owner. **Date:** 22 December 2026. Changes the order in the [roadmap](../08-roadmap.md).

## Why we had to decide

The plan put Unit 1 in Harari before any app code. The owner prefers to finish everything else first, and bring in Harari speakers at the end.

## Decision

- The app is built now, with stand-in letters wherever Harari will go.
- Stand-ins are letters of one alphabet row in order (ሀሁሂ), never words. Every screen that shows them says "Sample letters, not Harari".
- The real Harari arrives in one step: a filled workbook becomes a signed pack, and the pack replaces the sample.
- A store build refuses to start with the sample pack.

## Other options

Unit 1 first, as planned. It shows problems with spelling and grammar earlier.

## What follows

- [0004](0004-native-speakers-only.md) does not change: nobody writes Harari except native speakers.
- Some work can only be finished with real Harari: spelling rules in search, word order exercises, text lengths, recordings, and verb patterns. Expect corrections to the app after the import.
- Testing with people can start earlier, because it needs no Harari.
