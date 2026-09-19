# Double-Entry Ledger Auditor

> Plain-text ledger journals drift out of balance and hide cross-currency posting mismatches until month-end close. This Haskell CLI parses journal files, validates every transaction, and prints a trial balance with per-commodity totals and nonzero imbalance diagnostics.

**Stack:** Haskell

**Status:** v0.18.0 development checkpoint (2026-09-19)

## Recent checkpoints
- v0.13.0 (2022-01-09): refine Add account-depth rollups and CLI depth option implementation notes in DEVLOG
- v0.14.0 (2023-05-05): Add account-depth rollups and CLI depth option
- v0.15.0 (2023-05-12): refine Wire strict CI mode so warnings fail validation implementation notes in DEVLOG
- v0.16.0 (2024-07-04): Wire strict CI mode so warnings fail validation
- v0.17.0 (2026-09-08): Add ledger self-test spec for parser, rollups, and JSON escaping
- v0.18.0 (2026-09-19): tighten Harden journal dates with leap-year and month-length checks implementation notes in DEVLOG

## Next milestone
- v0.19.0: Harden journal dates with leap-year and month-length checks
