# 0007. Give each area one wall colour

**Status:** Accepted; advisers still to review the shapes. **Date:** 21 December 2026.

## Why we had to decide

People should know where they are at a glance, and the app should feel like Harar without copying sacred or personal patterns.

## Decision

Five solid colours, one per tab. No gradients or shadows. All values come from `design/tokens.json`, and a script checks contrast.

## Other options

One brand colour everywhere is safer, but says less. Copying real basket patterns needs permission.

## What follows

A new tab needs a new colour. Colour is never the only sign.
