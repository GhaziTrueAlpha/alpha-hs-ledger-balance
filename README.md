# Double-Entry Ledger Auditor

> Plain-text ledger journals drift out of balance and hide cross-currency posting mismatches until month-end close. This Haskell CLI parses journal files, validates every transaction, and prints a trial balance with per-commodity totals and nonzero imbalance diagnostics.

**Stack:** Haskell

**Status:** v0.10.0 development checkpoint (2021-05-23)

## Recent checkpoints
- v0.5.0 (2021-02-14): Validate transaction balance, leg count, and zero postings
- v0.6.0 (2021-02-23): clarify Compute account trial balances and aligned text report implementation notes in DEVLOG
- v0.7.0 (2021-03-10): Compute account trial balances and aligned text report
- v0.8.0 (2021-03-13): expand Add CLI journal runner with diagnostics and exit codes implementation notes in DEVLOG
- v0.9.0 (2021-05-14): Add CLI journal runner with diagnostics and exit codes
- v0.10.0 (2021-05-23): document Emit escaped JSON balance reports from the CLI implementation notes in DEVLOG

## Next milestone
- v0.11.0: Emit escaped JSON balance reports from the CLI
