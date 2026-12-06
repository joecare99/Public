# AhnWin52 Backlog

This is the index of epics, features and implementable tickets. Each ticket
contains scope, prerequisites, task breakdown, acceptance criteria and
handoff fields. Ticket state and dependencies are maintained in the ticket
files; update this index when state changes.

**Priority:** P0 foundation/safety, P1 first usable product and recovery,
P2 core writes/interoperability, P3 expansion.

## E01 — Baseline, evidence and delivery foundation

### F01.01 — Inventory and traceability
Map product entry points, Delphi/IDR evidence, current reconstruction backlog,
Paradox driver, GEDCOM code and tests. Mark each claim verified, partial,
blocked or unknown.

- [AW52-0002 — Baseline and traceability inventory](Tickets/AW52-0002.md)
- Evidence: [baseline and traceability matrix](Evidence-Matrix.md).

### F01.02 — Reproducible quality gates
Establish fresh Windows baseline and determine Linux build/test prerequisites;
keep synthetic, provider integration, reference-comparison and UI tests
distinct.

- [AW52-0003 — Reproducible Windows/Linux gates](Tickets/AW52-0003.md)
  - Current state: Windows gates and Linux product compilation pass; Linux
    preview tests pass with two fixture skips. The full Linux test build now
    resolves HtmlViewer but is blocked by Windows-specific PDF code; source
    collation still needs synthetic fixtures. See the
    [evidence matrix](Evidence-Matrix.md).

### F01.03 — Portability and paths
Trace OS-specific APIs and path/write assumptions; define and test runtime
path ownership with a read-only installation.

- [AW52-0004 — Portability and writable path audit](Tickets/AW52-0004.md)

## E02 — Tenant lifecycle and isolated data access

### F02.01 — Open and switch tenant
Provide explicit tenant selection, safe switching and visible tenant identity.

- [AW52-0005 — Open and switch tenant](Tickets/AW52-0005.md)

### F02.02 — Storage boundary
Separate tenant session and provider behavior enough for verified workflows;
use the designated Paradox SQL driver and defer alternate-provider claims.

- [AW52-0006 — Tenant storage boundary](Tickets/AW52-0006.md)

### F02.03 — Read-only and writable modes
Browse readable tenants without installation writes; expose only capabilities
the selected provider and permissions actually support.

- [AW52-0007 — Read-only capability and write gating](Tickets/AW52-0007.md)

## E03 — Core genealogy workflows

### F03.01 — Search and family navigation
Provide supported person search, details and related-person navigation with
legacy data constraints visible.

- [AW52-0008 — Person search and family navigation](Tickets/AW52-0008.md)

### F03.02 — Editing and relationships
Implement bounded CRUD only after provider/recovery gates and explicit
relationship semantics pass.

- [AW52-0009 — Gated person and relationship editing](Tickets/AW52-0009.md)

### F03.03 — Additional reference features
Convert verified Delphi workflows into prioritized feature tickets; do not
equate a compiled form with delivered behavior.

- [AW52-0016 — Usability, diagnostics and feature mapping](Tickets/AW52-0016.md)

## E04 — Paradox integrity, backup and recovery

### F04.01 — Provider conformance
Test the complete required Paradox data contract, first reads then bounded
writes on disposable fixtures.

- [AW52-0010 — Paradox provider conformance gates](Tickets/AW52-0010.md)

### F04.02 — Backup
Define and implement consistent, complete, verifiable backups outside the
read-only installation tree.

- [AW52-0011 — Tenant backup and verification](Tickets/AW52-0011.md)

### F04.03 — Restore
Restore into an existing tenant after warning, confirmation and a verified
pre-restore backup, with interruption recovery.

- [AW52-0012 — Recoverable restore into existing tenant](Tickets/AW52-0012.md)

## E05 — GEDCOM interoperability

### F05.01 — GEDCOM 5.5.1 export
Specify field mapping and export to an explicit destination without changing
tenant data.

- [AW52-0013 — GEDCOM 5.5.1 export](Tickets/AW52-0013.md)

### F05.02 — GEDCOM 5.5.1 import
Validate and preview, then create a new tenant or merge only with explicit
confirmation and full write/recovery gates.

- [AW52-0014 — GEDCOM import and merge](Tickets/AW52-0014.md)

### F05.03 — GEDCOM 7
Assess later; no compatibility promise in the first delivery.

- [AW52-0015 — GEDCOM 7 feasibility assessment](Tickets/AW52-0015.md)

## E06 — Product readiness and release

### F06.01 — Usability and diagnostics
Ensure clear tenant status, permission errors, provider capability and
non-sensitive diagnostics.

- Included in [AW52-0016](Tickets/AW52-0016.md).

### F06.02 — Release validation
Validate reproducible builds, read-only install and representative supported
journeys on both operating systems.

- [AW52-0017 — Windows/Linux release validation](Tickets/AW52-0017.md)

## Dependency summary

`AW52-0001` (this planning foundation) precedes all implementation tickets.
`0002` informs `0003`–`0010` and `0016`. `0004` is required before tenant
selection and release claims. `0005`/`0006`/`0007` underpin `0008`. `0010`
gates production writes, relationship editing and restore publication.
`0011` precedes `0012`; `0012` and `0010` gate `0009` and `0014`.
`0013` depends on a stable read contract/mapping, but export may proceed
independently of write readiness. `0017` depends on each workflow claimed in a
release being complete on both platforms. See ticket dependency fields for
the explicit graph.
