# Double-Entry Ledger Auditor

> Plain-text ledger journals drift out of balance and hide cross-currency posting mismatches until month-end close. This Haskell CLI parses journal files, validates every transaction, and prints a trial balance with per-commodity totals and nonzero imbalance diagnostics.

**Stack:** Haskell

**Status:** v0.22.0 development checkpoint (2026-11-09)

## Recent checkpoints
- v0.17.0 (2026-09-08): Add ledger self-test spec for parser, rollups, and JSON escaping
- v0.18.0 (2026-09-19): tighten Harden journal dates with leap-year and month-length checks implementation notes in DEVLOG
- v0.19.0 (2026-10-26): Harden journal dates with leap-year and month-length checks
- v0.20.0 (2026-10-29): prepare Bound decimal scales and reject malformed depth arguments implementation notes in DEVLOG
- v0.21.0 (2026-11-05): Bound decimal scales and reject malformed depth arguments
- v0.22.0 (2026-11-09): review Finalize mixed-commodity diagnostics and strict help contract implementation notes in DEVLOG

## Next milestone
- v1.0.0: Finalize mixed-commodity diagnostics and strict help contract
