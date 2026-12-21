# 0001. Use Flutter

**Status:** Accepted, from the master plan. **Date:** 21 December 2026.

## Why we had to decide

The app must run on iPhone, Android and web, and show Ethiopic the same everywhere.

## Decision

Build with Flutter.

## Other options

React Native uses the phone's own text drawing, so Ethiopic may differ. Two native apps cost twice the work.

## What follows

One codebase and our own fonts. The web version loads more slowly, so the public web dictionary may need a lighter page later.
