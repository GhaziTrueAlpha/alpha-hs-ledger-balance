# Double-Entry Ledger Auditor

> Plain-text ledger journals drift out of balance and hide cross-currency posting mismatches until month-end close. This Haskell CLI parses journal files, validates every transaction, and prints a trial balance with per-commodity totals and nonzero imbalance diagnostics.

**Stack:** Haskell

**Status:** v0.15.0 development checkpoint (2023-05-12)

## Recent checkpoints
- v0.10.0 (2021-05-23): document Emit escaped JSON balance reports from the CLI implementation notes in DEVLOG
- v0.11.0 (2021-12-19): Emit escaped JSON balance reports from the CLI
- v0.12.0 (2021-12-25): review Add account-depth rollups and CLI depth option implementation notes in DEVLOG
- v0.13.0 (2022-01-09): refine Add account-depth rollups and CLI depth option implementation notes in DEVLOG
- v0.14.0 (2023-05-05): Add account-depth rollups and CLI depth option
- v0.15.0 (2023-05-12): refine Wire strict CI mode so warnings fail validation implementation notes in DEVLOG

## Next milestone
- v0.16.0: Wire strict CI mode so warnings fail validation
