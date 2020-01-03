# Double-Entry Ledger Auditor

> Plain-text ledger journals drift out of balance and hide cross-currency posting mismatches until month-end close. This Haskell CLI parses journal files, validates every transaction, and prints a trial balance with per-commodity totals and nonzero imbalance diagnostics.

**Stack:** Haskell

**Status:** v0.2.0 development checkpoint (2020-01-03)

## Recent checkpoints
- v0.1.0 (2019-12-27): Add double-entry ledger amount model and decimal codec
- v0.2.0 (2020-01-03): capture Parse dated journal headers, postings, and comment lines implementation notes in DEVLOG

## Next milestone
- v0.3.0: Parse dated journal headers, postings, and comment lines
