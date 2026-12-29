# AhnWin52 Roadmap

The roadmap is a dependency-ordered proposal, not a release commitment. A
feature advances only when its acceptance criteria and safety gates are met.
See [Backlog](Backlog.md) for stable IDs and [Tickets](Tickets/README.md) for
workable slices.

## First-release scope

The first final release targets as complete a 5.1a functional match as
possible, a closely matching interface, native file round trips, empty tenant
creation and tenant switching on Windows and Linux. It includes editing,
verified backup and recoverable restore, GEDCOM 5.5.1 export and import into a
new tenant or confirmed merge, and reference report workflows. Incomplete
milestones, including read-only browsing, are explicitly intermediate. The
scope does not waive provider, permission, recovery or per-operation gates;
missing required capabilities block final release.

## Storage capability baseline

The user sets the ordinary capabilities of BDE with the Paradox driver as the
initial functional reference, with modest additional capability where useful.
This is not a requirement to install BDE, run a BDE comparison, or reproduce
every BDE behavior. The user considers DBParadox potentially more capable;
that is not yet a verified comparison.

Use the capabilities DBParadox actually provides for each workflow and
document its limitations. A tenant-wide transaction, durable operation record,
automatic multi-table recovery, and power-loss guarantees are not universal
release prerequisites. The recent synthetic tenant-anchor/record experiments
are evidence, not a mandated product design. Preserve the explicitly requested
backup and restore workflow, confirmation and verified pre-restore backup;
test ordinary failures and report any possible partial state instead of
claiming unsupported automatic recovery. Unsupported index, field, write or
lifecycle behavior remains a blocker for the specific affected operation.
This decision does not itself enable writes or establish BDE parity.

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

Configured startup now has a session-backed identity and coordinated
read-only view binding, with switch and creation actions visibly disabled.
This is an intermediate boundary, not the full lifecycle: direct legacy
consumers still prevent safe main-window switching, while empty creation
still lacks the schema and interoperability evidence in AW52-0046.

For legacy read-only memo text, the user accepts CP850 as a transitional
compatibility policy because its character repertoire is closer to
Windows-1252 than CP437. Conversion stays at the provider/SQLDB boundary;
application text remains UTF-8. Existing alpha-field mappings remain separate.
CP850 cannot represent the euro sign and is not proven correct for every
legacy memo; the user accepts the associated compatibility risk.

### Increment 2 — Prove storage and recovery

Establish the Paradox driver's read/write, index, memo, locking, encoding,
transaction and platform contracts using synthetic disposable fixtures.
Design and verify complete backups and recoverable restore into an existing
tenant with explicit warning, confirmation and pre-restore safety backup.
Unsupported table families block only the operations that need them. Restore
must preserve a verified pre-restore backup and report failures; do not assume
or require automatic recovery from process termination or power loss.
Plan a later transition away from the legacy memo-codepage limitation toward
UTF-8-capable data storage. Its format, migration method, compatibility and
recovery guarantees remain decisions to be specified and verified; this
policy does not authorize rewriting existing tenant files.

### Increment 3 — Controlled writes and GEDCOM

Only after the applicable provider and recovery gates pass, enable bounded
person/relationship edits and GEDCOM 5.5.1 import. Import can target a new
tenant or merge into the active tenant only after preview, explicit
confirmation, defined conflict/ID rules and rollback behavior. GEDCOM export
may proceed earlier if it is demonstrably read-only and tested against its
mapping contract.

### Increment 4 — Broader feature coverage and release

Prioritize remaining Delphi-reference workflows using evidence and user value.
Port the QuickReport-free Delphi report workflows and use fpPDF for PDF output,
without introducing a LazReport or QuickReport product dependency. Preserve
and test preview, print, export and layout behavior when each workflow is
migrated; existing experimental code is not proof of a migrated report.
Validate packaging, startup, paths, permissions and representative workflows
on both Windows and Linux. GEDCOM 7 is a separate assessment; no compatibility
claim is made before a dedicated implementation and conformance tests.

## Blocker-resolution sequence

The ticket files remain the source of truth: AW52-0001 and AW52-0002 are in
Review and AW52-0003–0019 remain Blocked. The declared ticket dependencies
contain no cycle, but several parents combine independently executable
read-only investigations with broader write, PDF or release gates. Bounded
evidence slices AW52-0020–0023 have been added to the queue without changing
the parent tickets' statuses or acceptance criteria.

1. **Review and make bounded work claimable.** Complete the independent review
   of AW52-0001/0002. AW52-0020–0023 separate protected reads, two-tenant
   preview switching, installation permissions and portable PDF feasibility.
   Each uses already available baseline evidence and can proceed without
   assuming its parent ticket is accepted. A completed slice does not by
   itself close a broader parent ticket or relax its safety gates.
2. **Prove required tenant reads** (AW52-0018/0019). Use an identified,
   unmodified DBParadox snapshot and synthetic fixtures or verified disposable
   copies of the authorized dummy tenants. Verify required fields and record
   values against independent known expectations for the tables needed by
   browsing, including protected tables, encoding and legacy dates; do not
   log record values. Where no independent expectation exists, record the
   limitation rather than claiming correctness. Check table-family hashes,
   inventories, lock/journal failure behavior and non-writable access on
   Windows and Linux. Stop non-DBParadox writers during reads because they do
   not participate in its locking protocol. Classify unsupported memo and DBF
   use by workflow. Give reproducible provider failures to the DBParadox owner;
   credential handling stays in DBParadox and no application password gate is
   added. Neither BDE comparison nor a pxlib dependency is required.
3. **Prove paths and permissions** (AW52-0004). Complete the path ownership
   map and run startup, tenant selection and close from disposable,
   write-denied installations on both platforms, with a separate user profile
   and arbitrary working directory. Exercise denied tenant access and
   readable/non-writable tenants; verify no installation or tenant mutation.
   Keep legacy `par.cfg` read-only and app-owned settings separate.
4. **Complete read-only tenant lifecycle** (AW52-0005/0006/0007/0008).
   First test synthetic A-to-B-to-A switches in the preview, cancellation
   and failed candidates, including search, related-person history and
   tenant identity. Then integrate the lifecycle with the normal UI using the
   verified read contract, release old resources and invalidate tenant-scoped
   state. On both platforms verify no cross-tenant data, clear unsupported or
   permission errors, and disabled writes. Read-only milestones should not
   require unrelated write or PDF completion, but parent tickets remain
   blocked until their recorded dependencies are accepted or formally revised.
5. **Replace the Windows-only PDF path** (AW52-0003), independently of
   tenant-read investigations. The portable generic canvas bridge and native
   Unit15 LazReport route are complete in
   [AW52-0025](Tickets/AW52-0025.md); focused exports and the full FPCUnit
   suites passed on Windows and Linux, and synthetic PDFs were independently
   inspected for metadata, geometry, content and image ink. AW52-0031
   subsequently verified synthetic prepared-page canvas rendering for
   Unit15 and FOKO on both platforms using the shared LazReport renderer.
   The generic PDF bridge rasterizes at 96 DPI, so its text is not searchable
   and its fonts depend on LCL rendering; Unit15's native PDF export preserves
   vector text. Neither report builder is integrated into the authoritative
   product yet; preview and printing remain unverified. The legacy GDI writer
   is not validated on Linux. FOKO DBF source compatibility remains a separate
   [AW52-0026](Tickets/AW52-0026.md) slice.
6. **Prove writes, backup and recovery** (AW52-0010/0011/0012). Refresh the
   provider capability matrix on disposable full file families, including
   indexes, memos, locking, commit/reopen and injected failures. Inventory
   backup contents and establish a consistent snapshot; implement and verify
   backup before recoverable restore with explicit confirmation and a
   verified pre-restore backup. Editing and relationship writes (AW52-0009)
   stay disabled until their required provider capabilities and applicable
   backup/restore workflow are established.
7. **Deliver interoperability and releases by scope.** GEDCOM 5.5.1 export
   (AW52-0013) can advance with a verified read contract and mapping without
   waiting for write readiness. Import/merge (AW52-0014) still needs defined
   conflict rules and proven write, backup and restore gates. Validate only
   the workflows actually included in a release (AW52-0017); confirm
   DBParadox provenance and redistribution terms before distribution.

## Critical gates

- Building/streaming forms is not functional parity.
- A read-only adapter or synthetic unit test does not prove SQLDB/Paradox
  writes or recovery.
- Relationship changes need defined behavior for provider errors and reopen
  checks; do not assume or require a multi-table transaction. Never report a
  partial operation as successful.
- Backup must cover and verify the complete tenant file family, not only
  `AWD.DB`; retain the verified pre-restore backup and report failed or partial
  replacement. Do not promise automatic recovery after a crash.
- Do not enable edit or merge commands if the required provider guarantees are
  absent. Fail closed and report the blocker.
- Record environment, versions, fixture provenance, commands, results and
  skips. Historic results are context, not a current green run.
