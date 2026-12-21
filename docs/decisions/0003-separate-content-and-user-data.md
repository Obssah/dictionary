# 0003. Keep content and user data apart

**Status:** Accepted, from the master plan. **Date:** 21 December 2026.

## Why we had to decide

Content is replaced often. Progress must never be lost.

## Decision

Two databases: content is read only and swapped whole; user data stays. They meet only through item IDs.

## Other options

One database makes queries simpler, but each update would risk progress.

## What follows

Safe updates and easy roll-back. IDs can never be reused.
