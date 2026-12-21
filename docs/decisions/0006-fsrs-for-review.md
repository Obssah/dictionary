# 0006. Use FSRS for review

**Status:** Accepted, from the master plan. **Date:** 21 December 2026.

## Why we had to decide

Words must come back just before they are forgotten, without a server.

## Decision

Use the open FSRS algorithm on the phone.

## Other options

SM-2 is simpler, but less exact. A simple box system is easiest, but wastes reviews.

## What follows

We store every answer, so the schedule can be recalculated. The Dart package is small enough to copy if it is no longer maintained.
