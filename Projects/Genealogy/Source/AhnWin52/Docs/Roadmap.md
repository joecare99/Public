# AhnWin52 Roadmap

The roadmap is a dependency-ordered proposal, not a release commitment. A
feature advances only when its acceptance criteria and safety gates are met.
See [Backlog](Backlog.md) for stable IDs and [Tickets](Tickets/README.md) for
workable slices.

## Epics

| Epic | Outcome | Included features |
|---|---|---|
| [E01](Backlog.md#e01--baseline-evidence-and-delivery-foundation) | Evidence-based, repeatable delivery | F01.01–F01.03 |
| [E02](Backlog.md#e02--tenant-lifecycle-and-isolated-data-access) | Safe tenant selection and provider boundary | F02.01–F02.03 |
| [E03](Backlog.md#e03--core-genealogy-workflows) | Search, navigation and gated editing | F03.01–F03.03 |
| [E04](Backlog.md#e04--paradox-integrity-backup-and-recovery) | Verified Paradox behavior and recoverable data operations | F04.01–F04.03 |
| [E05](Backlog.md#e05--gedcom-interoperability) | GEDCOM 5.5.1 interoperability | F05.01–F05.03 |
| [E06](Backlog.md#e06--product-readiness-and-release) | Usable, supportable Windows/Linux delivery | F06.01–F06.02 |

## Incremental delivery

### Increment 0 — Establish trustworthy work

Deliver the evidence map, current Windows baseline, Linux feasibility/build
investigation, reproducible test guidance and repository-local ticket protocol.
Inventory reference workflows and the Paradox driver before proposing any
provider or behavior as verified.

### Increment 1 — Safe tenant browsing

Make the application usable from a read-only install directory. Add explicit
open/switch tenant lifecycle and isolation; reuse the read-only preview's
supported person/family search as the first functional slice. Test arbitrary
working directories, Unicode/spaced paths, permission failures and switching.
Keep existing `--read-only` behavior compatible unless a tested migration is
approved.

### Increment 2 — Prove storage and recovery

Establish the Paradox driver's read/write, index, memo, locking, encoding,
transaction and platform contracts using synthetic disposable fixtures.
Design and verify complete backups and recoverable restore into an existing
tenant with explicit warning, confirmation and pre-restore safety backup.
Unsupported table families or uncertain recovery remain hard blockers.

### Increment 3 — Controlled writes and GEDCOM

Only after the applicable provider and recovery gates pass, enable bounded
person/relationship edits and GEDCOM 5.5.1 import. Import can target a new
tenant or merge into the active tenant only after preview, explicit
confirmation, defined conflict/ID rules and rollback behavior. GEDCOM export
may proceed earlier if it is demonstrably read-only and tested against its
mapping contract.

### Increment 4 — Broader feature coverage and release

Prioritize remaining Delphi-reference workflows using evidence and user value.
Validate packaging, startup, paths, permissions and representative workflows
on both Windows and Linux. GEDCOM 7 is a separate assessment; no compatibility
claim is made before a dedicated implementation and conformance tests.

## Critical gates

- Building/streaming forms is not functional parity.
- A read-only adapter or synthetic unit test does not prove SQLDB/Paradox
  writes or recovery.
- Relationship changes that require reciprocal records must survive injected
  partial failures and reopen checks before activation.
- Backup must cover and verify the complete tenant file family, not only
  `AWD.DB`; restore must preserve/recover the old tenant if replacement fails.
- Do not enable edit or merge commands if the required provider guarantees are
  absent. Fail closed and report the blocker.
- Record environment, versions, fixture provenance, commands, results and
  skips. Historic results are context, not a current green run.
