# AhnWin52 Backlog

This is the index of epics, features and implementable tickets. Each ticket
contains scope, prerequisites, task breakdown, acceptance criteria and
handoff fields. Ticket state and dependencies are maintained in the ticket
files; update this index when state changes.

**Priority:** P0 foundation/safety, P1 first usable product and recovery,
P2 core writes/interoperability, P3 expansion.

Current blockers and the proposed sequence for resolving them are in the
[roadmap](Roadmap.md#blocker-resolution-sequence).
The user's first-release scope includes editing, verified backup/restore and
GEDCOM 5.5.1 import/export as well as read-only navigation; a read-only build
alone is an intermediate milestone. Reports are included incrementally only
when individually verified. All operation-specific safety gates remain in
force.

## E01 — Baseline, evidence and delivery foundation

### F01.01 — Inventory and traceability
Map product entry points, Delphi/IDR evidence, current reconstruction backlog,
Paradox driver, GEDCOM code and tests. Mark each claim verified, partial,
blocked or unknown.

- [AW52-0001 — Create DevOps plan and ticket foundation](Tickets/AW52-0001.md)
- [AW52-0002 — Baseline and traceability inventory](Tickets/AW52-0002.md)
- Evidence: [baseline and traceability matrix](Evidence-Matrix.md).

### F01.02 — Reproducible quality gates
Establish fresh Windows baseline and determine Linux build/test prerequisites;
keep synthetic, provider integration, reference-comparison and UI tests
distinct.

- [AW52-0003 — Reproducible Windows/Linux gates](Tickets/AW52-0003.md)
  - Current state: latest full suites passed (748/13 Windows; 748/25 Linux).
    Portable PDF output is verified in AW52-0025; fixture-dependent provider
    behaviors and other release gates remain open. See the [evidence matrix](Evidence-Matrix.md).
- [AW52-0027 — Characterize source-title matching](Tickets/AW52-0027.md)
  - In review: synthetic exact-title and duplicate tests pass on Windows and
    Linux; the Linux C-locale guard checks the active locale. Legacy
    collation equivalence and Unix non-ASCII ordering remain unverified.
- [AW52-0023 — Evaluate portable fpPDF report export](Tickets/AW52-0023.md)
  - In review: prototypes exposed FOKO content, generic-canvas and metadata
    gaps; they do not close AW52-0003.
- [AW52-0025 — Implement portable PDF export without losing contracts](Tickets/AW52-0025.md)
  - Done: generic canvas and native Unit15 export paths preserve their
    contracts; Unit15 detail rows are present in prepared output. Raster
    searchability/font and legacy-GDI limitations are recorded in the ticket.

### F01.03 — Portability and paths
Trace OS-specific APIs and path/write assumptions; define and test runtime
path ownership with a read-only installation.

- [AW52-0004 — Portability and writable path audit](Tickets/AW52-0004.md)
  - Current state: blocked on remaining path and permission evidence. Legacy
    `par.cfg` is left untouched; the caption now uses
    per-user `par2.cfg`, close no longer deletes unowned CWD files, and
    unused hidden file browsers no longer carry a developer-specific
    directory. Windows/Linux arbitrary-CWD and spaced/Unicode paths are
    covered; Linux tests prove a non-writable tenant can be read without
    sidecars or table changes and caption configuration is written outside a
    non-writable working directory. Full-application installation-write and
    permission evidence still block acceptance. See the [evidence
    matrix](Evidence-Matrix.md).
- [AW52-0022 — Verify preview startup from a read-only installation](Tickets/AW52-0022.md)
  - Blocked on a genuinely isolated Windows profile for the native picker.
    Linux completed the preview journey under denied install writes; Windows
    verified denied writes, empty startup and a separate explicit-tenant run.

## E02 — Tenant lifecycle and isolated data access

### F02.01 — Open and switch tenant
Provide explicit tenant selection, safe switching and visible tenant identity.

- [AW52-0005 — Open and switch tenant](Tickets/AW52-0005.md)
  - Current state: an unconfigured launch opens the separate read-only
    preview and its candidate-first tenant chooser. Normal-app integration
    and required permission and tenant-root evidence remain blocked by
    AW52-0003/0004/0006.
- [AW52-0021 — Verify isolated preview tenant switches](Tickets/AW52-0021.md)
  - In review: Windows/Linux synthetic A→B→A, cancellation, late failure,
    search/history isolation and unchanged tenant files are covered.

### F02.02 — Storage boundary
Separate tenant session and provider behavior enough for verified workflows;
use the designated Paradox SQL driver and defer alternate-provider claims.

- [AW52-0006 — Tenant storage boundary](Tickets/AW52-0006.md)
  - The data module now binds its SQLDB datasets to a tenant-scoped,
    read-only native connection. A complete storage boundary, protected
    reads and write conformance remain blocked by AW52-0010 and AW52-0018.
- [AW52-0018 — Connect GenealogyDataModule to DBParadox](Tickets/AW52-0018.md)
  - Partial native, non-mutating reads are integrated. DBParadox owns
    encryption and credential handling; a synthetic encrypted read passes
    on both platforms, but required dummy-table reads and fields still need
    verification. No pxlib dependency is permitted.

### F02.03 — Read-only and writable modes
Browse readable tenants without installation writes; expose only capabilities
the selected provider and permissions actually support.

- [AW52-0007 — Read-only capability and write gating](Tickets/AW52-0007.md)
  - Current state: blocked on AW52-0004, AW52-0006 and AW52-0010. The current
    data module and DBParadox connection fail closed for writes, but this does
    not provide permission-aware per-operation UI capability reporting.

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
equate a compiled form with delivered behavior. Reporting must use LazReport
and/or fpReport, not QuickReport; migrate and verify each workflow before
enabling it in the product. Legacy shims remain reference/test material.

- [AW52-0032 — Read-only tabs in the tenant preview](Tickets/AW52-0032.md)
  - Review: available person and family tabs reuse the read-only preview
    snapshot; search and tenant identity are confined to Auswahl.
    Unsupported areas and all writes remain unavailable.
- [AW52-0024 — Correct FOKO report content and layout](Tickets/AW52-0024.md)
  - Done: synthetic portrait content, pagination, clipping and LazReport
    state preservation pass on Windows and Linux; real DBF and portable PDF
    remain separate gates.
- [AW52-0026 — Establish read-only FOKO DBF access](Tickets/AW52-0026.md)
  - Review: CP437-safe read-only snapshot feeds only Unit21's report path;
    focused Windows/Linux tests and the authoritative Windows project builds
    pass. The reference DBF has no rows, so live-row compatibility is unknown.
- [AW52-0031 — Render prepared Unit15 pages on Linux](Tickets/AW52-0031.md)
  - Review: synthetic canvas rendering works on Windows and Linux; product
    integration, preview and printer behavior remain separate gates.
- [AW52-0016 — Usability, diagnostics and feature mapping](Tickets/AW52-0016.md)
  - Blocked: AW52-0002 is in review and AW52-0003 remains blocked.

## E04 — Paradox integrity, backup and recovery

### F04.01 — Provider conformance
Test the complete required Paradox data contract, first reads then bounded
writes on disposable fixtures.

- [AW52-0010 — Paradox provider conformance gates](Tickets/AW52-0010.md)
- [AW52-0019 — Safe protected-tenant reads](Tickets/AW52-0019.md)
  - Read-only lock/recovery behavior is implemented with documented
    concurrency limits. Credential handling belongs to DBParadox, not a
    separate AhnWin52 authentication gate. Stored-credential consumption
    has not been established.
- [AW52-0020 — Verify protected tenant reads](Tickets/AW52-0020.md)
  - Blocked: current-provider dummy-copy probes open full `AWD` (`intl850`),
    `MRG` (`intl`) and `sour2` (`ANSIINTL`) datasets on both platforms.
    AW52-0030 now verifies the full LOC read path against a distinguishing
    CP437 sentinel. Read-only `sour2` memo sidecar access completed on
    disposable copies without mutation, but expected memo contents/fidelity,
    independent values for other protected tables and broader locking
    evidence remain necessary. Synthetic persistent-field tests cover
    CP437/CP850/CP1252
    Unicode and UTF-8 conversion through the actual data module.
    A keyed person-memo `¢` sentinel in the supplied test tenant matches CP850
    (`$BD`) on Windows/Linux; a source-row `¢` in both `Publ` and `Bem` uses
    `$A2`/CP1252. The user accepts uniform CP850 for memo reads as a
    transitional risk decision. This does not establish a universal legacy
    encoding; broader row-value and locking evidence remain open.
- [AW52-0028 — Verify DBParadox alpha-text decoding](Tickets/AW52-0028.md)
  - Review: bounded read-only decoding for `intl`, `intl850` and `ANSIINTL`
    passes synthetic tests; the 151-test component suite passes on Windows
    and Linux. Unknown metadata and non-ASCII comparison remain unsupported;
    protected row-value evidence remains under AW52-0020.
- [AW52-0029 — Characterize disposable DBParadox writes](Tickets/AW52-0029.md)
  - Review: synthetic cross-platform SQLDB, index, memo and recovery cases
    pass; multi-table transactions and autoincrement writes are unsupported.
    Production writes remain blocked.
- [AW52-0030 — Resolve LOC character encoding](Tickets/AW52-0030.md)
  - Review: the independent U+00A2 sentinel is stored as CP437 byte `$9B`
    despite header word 850. The read-only provider maps exact `ascii`
    metadata to CP437; full LOC SQL reads and the data-module regression pass
    on Windows and Linux. Legacy non-ASCII sorting/comparison remain
    unsupported and the change does not unlock writes.

### F04.02 — Backup
Define and implement consistent, complete, verifiable backups outside the
read-only installation tree.

- [AW52-0011 — Tenant backup and verification](Tickets/AW52-0011.md)
  - Blocked by AW52-0004 and AW52-0010.

### F04.03 — Restore
Restore into an existing tenant after warning, confirmation and a verified
pre-restore backup, with interruption recovery.

- [AW52-0012 — Recoverable restore into existing tenant](Tickets/AW52-0012.md)

## E05 — GEDCOM interoperability

### F05.01 — GEDCOM 5.5.1 export
Specify field mapping and export to an explicit destination without changing
tenant data.

- [AW52-0013 — GEDCOM 5.5.1 export](Tickets/AW52-0013.md)
  - Blocked: AW52-0002 is in review; AW52-0006 and AW52-0008 are blocked.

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

`AW52-0001` and `0002` provide the planning and baseline evidence for the
parent tickets and remain in Review. The explicitly scoped, non-mutating
evidence slices `0020`–`0023` may proceed using the available baseline evidence
without treating those parent reviews as accepted. They do not enable product
writes or close the broader tickets. `0024` and `0026` are independently
bounded synthetic/report and DBF investigations. `0024` and `0025` are Done; `0026` separately gates any claim
that a real FOKO DBF can be read.
`0002` informs `0003`–`0010` and `0016`. `0004` is required before tenant
selection and release claims. `0005`/`0006`/`0007` underpin `0008`. `0019`
tracks provider-owned protected-read behavior; `0018` supplies data-module
integration evidence for `0006` and `0010` without depending on completing
`0010`. `0010` gates production writes, relationship editing and restore
publication.
`0011` precedes `0012`; `0012` and `0010` gate `0009` and `0014`.
`0013` depends on a stable read contract/mapping, but export may proceed
independently of write readiness. `0017` depends on each workflow claimed in a
release being complete on both platforms. See ticket dependency fields for
the explicit graph.
