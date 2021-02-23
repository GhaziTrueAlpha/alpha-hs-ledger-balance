# Double-Entry Ledger Auditor

> Plain-text ledger journals drift out of balance and hide cross-currency posting mismatches until month-end close. This Haskell CLI parses journal files, validates every transaction, and prints a trial balance with per-commodity totals and nonzero imbalance diagnostics.

**Stack:** Haskell

**Status:** v0.6.0 development checkpoint (2021-02-23)

## Recent checkpoints
- v0.1.0 (2019-12-27): Add double-entry ledger amount model and decimal codec
- v0.2.0 (2020-01-03): capture Parse dated journal headers, postings, and comment lines implementation notes in DEVLOG
- v0.3.0 (2020-09-12): Parse dated journal headers, postings, and comment lines
- v0.4.0 (2020-09-22): outline Validate transaction balance, leg count, and zero postings implementation notes in DEVLOG
- v0.5.0 (2021-02-14): Validate transaction balance, leg count, and zero postings
- v0.6.0 (2021-02-23): clarify Compute account trial balances and aligned text report implementation notes in DEVLOG

## Next milestone
- v0.7.0: Compute account trial balances and aligned text report
