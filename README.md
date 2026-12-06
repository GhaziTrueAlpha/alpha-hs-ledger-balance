# Double-Entry Ledger Auditor

Plain-text ledger journals drift out of balance and hide cross-currency posting mismatches until month-end close. This Haskell CLI parses journal files, validates every transaction, and prints a trial balance with per-commodity totals and nonzero imbalance diagnostics.

**Stack:** Haskell  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Parses dated transactions with payee, account postings, commodities, decimal amounts, and inline comments
- Flags unbalanced transactions, malformed dates, missing legs, zero postings, and mixed-commodity transactions
- Prints an aligned trial balance with optional account-depth rollups for condensed reports
- Supports strict CI mode, JSON reports, and real leap-year calendar validation

## Quick start
```bash
runghc src/Main.hs examples/sample.ledger ; runghc src/Main.hs --strict --depth 2 examples/bad.ledger ; runghc src/Main.hs --json examples/sample.ledger
```

## Project layout
- `CHANGELOG.md`
- `LICENSE`
- `README.md`
- `VERSION`
- `docs/DEVLOG.md`
- `examples/bad.ledger`
- `examples/sample.ledger`
- `src/Ledger.hs`
- `src/Main.hs`
- `tests/Spec.hs`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders
