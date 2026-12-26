# AhnWin52 Backlog

This is the index of epics, features and implementable tickets. Each ticket
contains scope, prerequisites, task breakdown, acceptance criteria and
handoff fields. Ticket state and dependencies are maintained in the ticket
files; update this index when state changes.

**Priority:** P0 foundation/safety, P1 first usable product and recovery,
P2 core writes/interoperability, P3 expansion.

Current blockers and the proposed sequence for resolving them are in the
[roadmap](Roadmap.md#blocker-resolution-sequence). The first final release
targets the full 5.1a feature set and native round trips, including empty
tenant creation, editing, verified backup/restore, GEDCOM and reporting.
Incomplete builds are intermediate milestones; operation-specific safety
gates remain in force.

## E01 — Baseline, evidence and delivery foundation

### F01.01 — Inventory and traceability
Map product entry points, Delphi/IDR evidence, current reconstruction backlog,
Paradox driver, GEDCOM code and tests. Mark each claim verified, partial,
blocked or unknown.

- [AW52-0001 — Create DevOps plan and ticket foundation](Tickets/AW52-0001.md)
- [AW52-0002 — Baseline and traceability inventory](Tickets/AW52-0002.md)
- [AW52-0045 — Port Delphi behavioral tests to FPCUnit](Tickets/AW52-0045.md)
- Evidence: [baseline and traceability matrix](Evidence-Matrix.md).

### F01.02 — Reproducible quality gates
Establish fresh Windows baseline and determine Linux build/test prerequisites;
keep synthetic, provider integration, reference-comparison and UI tests
distinct.

- [AW52-0003 — Reproducible Windows/Linux gates](Tickets/AW52-0003.md)
  - Current state: latest fresh Windows full suite passed (876 tests/17
    ignored); the Linux full suite ran 882 (30 ignored) with one reproducible
    MainFormResize work-area failure on the current WSL display. The focused
    transferred weekday suite passes on both platforms. See the evidence matrix.
    Existing portable PDF paths are verified in AW52-0025, but do not
    establish report parity for the selected fpPDF target. Fixture-dependent
    provider behaviors and other release gates remain open. See the
    [evidence matrix](Evidence-Matrix.md).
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
- [AW52-0046 — Create a compatible empty tenant](Tickets/AW52-0046.md)
  - Blocked: the complete empty 5.1a schema and provider creation/index
    compatibility have not been established.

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
- [AW52-0044 — Provide DataModule-owned place suggestion snapshots](Tickets/AW52-0044.md)
  - Blocked: the target ownership and snapshot behavior are documented in
    [Architecture](Architecture.md#tenant-owned-background-work-and-place-suggestions).
    A UI-thread timer is the chosen scheduler; cursor ownership, bounded
    work and lifecycle handling remain to be implemented and tested. No tenant
    writes are in scope.


### F03.02 — Editing and relationships
Implement bounded CRUD only after provider/recovery gates and explicit
relationship semantics pass.

- [AW52-0009 — Gated person and relationship editing](Tickets/AW52-0009.md)

### F03.03 — Additional reference features
Convert verified Delphi workflows into prioritized feature tickets; do not
equate a compiled form with delivered behavior. Port the QuickReport-free
Delphi reporting design using fpPDF for PDF; LazReport is not a target
dependency. Migrate and verify each workflow before enabling it in the
product. Existing shims and experimental paths remain reference material.

- [AW52-0040 — Route tenant lifecycle and tab data through the data module](Tickets/AW52-0040.md)
  - P0, In Progress: the configured main window's Auswahl grid now displays
    available person fields from its own data module's read-only SQLDB query.
    IDNR and absent fields are hidden. The Details tab now follows the
    selection through a separate read-only view, distinguishing absent
    fields from empty values; other tabs are not covered by this binding.
    Exact positive person-number search now uses the same read-only query;
    misses and duplicate numbers retain the current person. Windows/Linux
    product and test builds and focused synthetic suites pass; a bounded
    Windows GUI smoke selected a second synthetic person via an Enter message.
    See the ticket for skips and limits. No configured switch or editing is
    enabled by this slice.
    The DPI/resize correction fixes the one-pixel startup font and improves
    the configured selection and details. The read-only selection grid now
    follows frame size while preserving selection. A bounded startup fit now
    uses a scrollable tab surface when native bounds exceed the work area,
    without shrinking its font; details and platform limits are in the ticket.
    GTK2 menu attachment is now deferred to prevent the observed Openbox
    resize-event storm; the existing fit is applied after menu realization.
    Surname and given-name prefixes now search the same read-only query;
    `Nächster` cycles through matches in query order. This does not claim
    Delphi index ordering. The Details tab now navigates to a uniquely
    resolved father or mother through the data module, retaining selection
    on missing, invalid or ambiguous references. Their names and numbers are
    now displayed using a separate read-only query without moving selection;
    it scans on the UI thread and is not a cross-query snapshot. The
    configured Geschwister tab lists uniquely identified shared-parent
    siblings and allows selection by double-click or Enter through the
    existing unique-number lookup. `Ehen u.a.` now shows a bounded read-only
    data-module partnership list; legacy input controls are hidden and
    disabled. Eligible partner rows now navigate through the same
    unique-number lookup by double-click or Enter. The Bearbeiten children
    grid now shows bounded, read-only parent-reference matches from the data
    module, with its old popup disabled; double-click and Enter navigate via
    the unique-number lookup. A separate read-only context shows the selected
    person's number and names. In configured read-only mode the other edit
    controls are now hidden and disabled, with the identified save, refresh,
    search-reset and tab callbacks guarded; context, children and legacy-mode
    behavior are retained. The Text tab now follows the data-module
    selection through a read-only `Kommentar` memo view; missing or
    unsupported data is identified, and the legacy save callback is
    suppressed. CP850 remains the accepted transitional memo policy, not
    proof of all real memo contents. Focused Windows/Linux builds and tests
    and private GTK2 96/144-DPI text screenshots are recorded in AW52-0040.
    The configured address host follows the same selection and shows
    supported address fields, including `Ort`, without legacy inputs.
    The configured Bilder tab now loads the selected person's legacy a-y
    JPEG slots through an injected, tenant-bound gallery repository; the
    View and ViewModel receive neither storage paths nor filesystem access.
    The file adapter uses anchored handles, per-image/aggregate byte limits
    and JPEG dimension bounds. The storage-neutral repository contract can
    also be implemented by a future media-table provider. Image swapping
    remains disabled. Synthetic tests characterize symlinks and other path
    cases, but do not prove a general tenant-lifecycle or hostile-JPEG
    guarantee; the JPEG decoder accepts some truncated streams. A test-only delayed-result
    observer shows source identity alone accepts stale A results after A-to-B
    and A-to-B-to-A; observed data-link generation rejects them except while
    `DisableControls` suppresses its notifications. Restoring a nil-bound
    source also defeats source identity alone. A synthetic callback during
    the actual number search also accepts the old result until the scan
    re-enables controls. A test-only pre-invalidation wrapper rejects it,
    but new requests during the scan still succeed unless a test-only gate
    blocks them. A nested invalid-number call opens the boolean test gate
    early; a test-only depth counter remains closed. A synthetic nested valid
    number search could make a unique number appear ambiguous; the shared
    per-module guard now rejects nested configured name and number searches.
    Direct cursor movement in a synthetic callback still yields a false
    ambiguity or miss. Next, characterize a separate test-only scan cursor;
    no image or tenant-switch gate is established.
    No gallery loading, image swapping or file writes are enabled.
    Step-siblings, history and all editing remain separate.
    The separate selection host now prepares/switches
    read-only tenants through a staged DataModule session and supplies its
    tab snapshot through SQLDB. AW52-0040 now records the configured app's
    legacy-module binding inventory and candidate-activation invariants;
    the ordinary main-form close sequence performs save/post/backup/config/
    shutdown work; other form close handlers can hide forms or alter
    process-global state. They cannot be reused for switching. A dedicated
    non-mutating full teardown/recreation is the recommended design, pending
    proof for all open/lazy forms, globals and callbacks. Protected-read/
    path/lifecycle gates remain in force, and no configured-UI switch or write
    path is enabled. The selection session now rejects reactivation of its
    own borrowed active module; the focused selection suite passes 36 tests
    with three ignored on each platform. Unit18's borrowed export dataset now
    fails explicitly if destroyed between operations; three focused tests
    pass on each platform. This does not replace export quiescence. Focused
    Unit21 tests now reject stale or absent grid bindings for reports and
    confirmed deletion. Unit21 now releases owned report snapshots, clears
    its own form global on destruction and rejects nested previews. A
    UI-thread-only gate suspends the report and delete handlers and refuses
    acquisition during confirmation, but does not cover the editable grid or
    other callbacks.
    A point-in-time grid observation now detects active editors, non-browse
    states, cached changes and an active grid without posting or cancelling.
    Twenty-three Unit21 cases (two platform-specific skips), five DBF and one
    deletion-service tests pass per platform.
    Synthetic tests show disabling clears the active control and does not
    stop an independently queued dataset callback; failure can leave partial
    UI state. A posted synthetic key reaches Windows `KeyDown` even while
    disabled; GTK2 receives the LCL message without invoking `KeyDown`.
    Disabling a focused grid invokes the injected exit callback on Windows
    but not GTK2 in these tests; a failing exit can leave a synthetic edit.
    A queued Windows Insert starts an in-memory insert even after disabling;
    native GTK XTest input navigates and inserts on an enabled grid. Pending
    editor text transfers to the field on Windows but stays in the GTK2
    editor when disabled, including after an injected failure. Grid freezing
    remains unproven. A GTK Xlib key verified pending and reinserted was
    delivered to a different control after focus changed; a test-only grid
    KeyDown gate did not stop that or a queued dataset callback. A proposed
    fail-closed contract remains unimplemented. The Unit21 input/owner
    inventory now distinguishes executing handlers from commented stubs and
    records unaccounted LCL/provider/third-party callbacks. Its report
    builder clears a destroyed borrowed dataset between operations; 19 report
    cases pass on Windows and Linux (two Windows-only skips on Linux). This
    does not protect active preparation or establish quiescence. Next,
    bounded additional form/consumer inventory identifies direct pointers,
    mixed bindings, global state and unknown callbacks. The interface adapter
    now rejects calls after sequential destruction of its borrowed module;
    19 focused frame/adapter tests pass per platform. Returned pointers and
    active calls are not protected. Unit20 now refuses activation against a
    missing, replaced or destroyed lookup source; synthetic tests cover
    refusal/restoration and both destruction orders. An incomplete initial
    binding requires dialog recreation, not assumed rollback. Unit20 now
    clears its own form global on destruction and rejects cross-instance
    cancel calls. A synthetic queued callback resolving the global at dispatch
    still reaches the new form. Synthetic removal tests show form-owned
    callbacks can be removed while independent and already running callbacks
    remain; no production queue-removal policy is enabled. Unit18's export
    factory now rejects changed or destroyed module/dataset objects after
    its save dialog, before writer creation; unchanged synthetic export
    remains functional. Actual synthetic data-module reinitialization
    demonstrates partial unbinding on injected close failure. The factory
    now also rejects inactive or changed SQL connection/transaction/table
    bindings before writer creation; live-object A→B→A remains undetected.
    The factory also rejects a still-changed exact `DatabaseName` on the same
    connection; synthetic SQLite and DBParadox A→B→A remains undetected.
    A synthetic SQLite replacement at the same path is also accepted and
    exported; cancellation leaves that replacement in place. The same holds
    for a standalone synthetic DBParadox table after disconnect/reopen;
    indexed and memo families are not covered. While a one-row synthetic
    DBParadox dataset stayed open, replacement succeeded on the tested
    Windows/Linux filesystems: the existing dataset/source saw the original
    row and a fresh dataset saw the replacement. A 12-row, three-block probe
    likewise observed the old rows in the existing dataset/source and new
    rows in a fresh dataset. A synthetic two-table probe then observed A's
    first table and B's replacement second table on the same connection and
    transaction. A test-only `AfterOpen` seam in the actual preview
    initialization likewise produced an A-person/B-marriage snapshot on
    Windows/Linux; an injected failure retained the old session. A held
    cooperative DBParadox writer lock arriving at that seam is rejected,
    closes the partial candidate and permits retry after release. A synthetic
    replacement performed under that lock and completed before the second
    open nevertheless produced an A-person/B-marriage snapshot on both
    platforms. A test-only lease over three pre-existing lock files excluded
    same-process writer-lock attempts through preview snapshot construction;
    missing or contended locks caused refusal and cleanup. This conditional
    experiment is not enabled in the product. On the tested Windows
    filesystem a held lock path could not be renamed, but on Linux tmpfs
    renaming it allowed a new exclusive lock while the old read lock remained
    held. After that test-only lock-path move, a synthetic table replacement
    under the new lock produced an A-person/B-marriage preview on Linux tmpfs;
    Windows refused the lock-path move. The user excludes deliberate
    alteration of held lock files from the required protection scope. A
    separate-process synthetic probe now confirms that an existing shared
    family lock excludes a cooperative writer until release on both
    platforms. A synthetic sequential two-family operation showed that a
    reader holding all family read locks can still observe the intermediate
    state if it starts between updates. A test-only shared/exclusive tenant
    anchor refused a reader between two synthetic family updates; after both
    updates the reader saw the completed state. Missing-anchor refusal, reader
    failure cleanup and old-session retention also passed on both platforms.
    This is synchronous and same-process, not a SQLDB writer or product
    implementation. A separate child process was also refused between both
    changes, read the completed state after release, and was excluded in the
    opposite writer-versus-reader direction on Windows/Linux. After a
    synthetic writer deliberately exited between family changes, the anchor
    became available and a fresh preview read a mixed state on both platforms.
    A test-only incomplete-operation marker then refused a cooperating reader
    until the synthetic files had been restored and checked. A test failure
    after moving the replacement aside retained the marker; a same-process
    retry restored and checked the fixture on Windows/Linux. A separate
    process recognized the synthetic partial layout and an extra-file variant,
    but test policy refused recovery for both without verified provenance.
    A separate test process validated a fixed synthetic record and restored
    its fixture; this is historical evidence, not a required product
    protocol. Following the user's BDE/Paradox baseline decision, further
    tenant-wide crash/retry experiments are deferred. Next, map the actual
    DBParadox write capabilities and remaining indexed/autoincrement gaps to
    a bounded user workflow and its ordinary failure behavior. No tenant-wide
    product lock, configured switch or write path is enabled by this decision.
    Close-coordinator tests pass on Windows (10) and Linux (11); they use
    recording actions and do not test configured-UI switching.
- [AW52-0039 — Guard direct preview reads against pending recovery](Tickets/AW52-0039.md)
  - P0, Review: a temporary mitigation for the direct preview path, not the
    target architecture. Cross-table consistency and transient lock races
    remain limitations.

- [AW52-0032 — Read-only tabs in the tenant preview](Tickets/AW52-0032.md)
  - Review: available person and family tabs reuse the read-only preview
    snapshot; search and tenant identity are confined to Auswahl.
    Unsupported areas and all writes remain unavailable.
- [AW52-0033 — Reuse the siblings frame in the read-only preview](Tickets/AW52-0033.md)
  - Review: reuse the frame for the existing bounded parent-link snapshot,
    without claiming Delphi step-sibling parity or enabling writes.
- [AW52-0034 — Safe read-only details frame](Tickets/AW52-0034.md) — P1, Blocked.
- [AW52-0035 — Safe read-only relationship frame](Tickets/AW52-0035.md) — P1, Blocked.
- [AW52-0036 — Read-only person text tab](Tickets/AW52-0036.md) — P2, Blocked.
- [AW52-0037 — Read-only address tab](Tickets/AW52-0037.md) — P2, Blocked.
- [AW52-0038 — Read-only image tab](Tickets/AW52-0038.md) — P2, Blocked.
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
  - Review: synthetic cross-platform SQLDB, eight-pair index, memo and bounded
    recovery cases pass. The actual AWD family is now blocked by unverified
    `intl850` index sorting; experimental `intl`, `ANSIINTL` and `DBWINUS0`
    comparators match bounded synthetic BDE matrices/vectors but are not used
    by the writer. `ascii` remains unresolved because BDE's CP1252 driver
    mapping conflicts with the confirmed CP437 LOC sentinel. One
    four-byte autoincrement primary key now has bounded synthetic DML coverage;
    multiple/non-primary autoincrement fields and multi-table transactions
    remain unsupported.
    Editing and recovery remain blocked.
- [AW52-0041 — Map the marriage-edit write capability](Tickets/AW52-0041.md)
  - Review: `WriteMarriagePair` now uses an independent explicit
    DataModule-owned transaction and query for DBParadox, preserving an open
    `Table5` cursor and its separate transaction in a synthetic commit test.
    Actual copied `Muster.MRG` metadata shows five `intl` secondary indexes;
    a separate disposable clone's write is refused at XG0 with
    `EDBParadoxUnsupportedSecondaryIndexFeature`. All 12 clone table/index
    hashes remained unchanged after rollback; the empty lock artifact was
    removed with the clone. The authorized copy still matches its 12-member
    manifest. Windows passes 14 adapter tests; Linux GTK2 projects build, but
    runtime is blocked by the unavailable display (the `nogui` runner fails
    setup and is not counted). Actual commit/reopen and post-DML rollback
    remain unverified. The configured connection remains read-only; no UI
    enables writes.
- [AW52-0042 — Define DataModule-owned global-list rename and merge](Tickets/AW52-0042.md)
  - Blocked: `IGenealogyDataModule` declares rename/merge operations for
    given names, surnames, places, sources and occupations. Empty inputs and
    merge-to-self are rejected; valid requests remain unavailable and cannot
    mutate data. The confirmed contract requires one unique source for either
    operation, a new target for rename, and one existing distinct target for
    merge. String keys are transitional; list-key semantics, affected fields,
    merge conflicts and provider consistency still need evidence. No UI calls
    these methods and no write gate is opened. A synthetic DataModule
    `LOC.db` query counts case-sensitive ASCII matches, but refuses non-ASCII
    parameters or rows. Three authorized copies describe `Ort_` as a
    case-insensitive `ascii` secondary index, so bytewise SQL equality is
    not sufficient evidence for legacy-key uniqueness. Valid place requests
    now report the unverified comparison explicitly and remain unavailable.
    The provider also refuses `ascii` secondary-index construction and
    repeated physical key fields. In 42 entries from three authorized copies
    the second component matches the table's primary bytes and the first is
    its ASCII-folded form; the synthetic `DBWINUS0` control folds both.
    The external family builder now conservatively refuses a case-insensitive
    type-8 index containing an alpha primary field; the lower-level builder
    remains independently callable without that guard. The direct-source
    provider suites passed 169 cases with five optional skips per platform.
    Index discovery has no primary-role input; synthetic repeated names and
    ambiguous schemas remain rejected. The external family validator now
    checks XG descriptor bounds before indexing. Provider suites passed 171
    cases with five optional skips per platform. An isolated test-only
    explicit-role prototype now checks specified ASCII byte sequences and
    refuses unsupported or conflicting inputs; its evidence flag is only an
    assertion. In three hash-verified copies, all 28 `sour2.XG0` entries
    uniquely match the table's `N` primary bytes; all 25 ASCII-eligible
    titles match after ASCII folding, while three non-ASCII cases are
    unassessed. In the same copies all 80 `MRG.XG0`/`XG3` entries
    uniquely match rows by primary bytes and their numeric components match
    the complete table fields on Windows/Linux. All 120 entries of mixed
    `MRG.XG1`/`XG2`/`XG4` likewise uniquely match rows and all 520
    non-primary components match their table bytes; all 400 Alpha comparisons
    are ASCII-eligible. Synthetic mixed numeric/Alpha/primary `DBWINUS0`
    XG/YG writer controls now cover both case modes and retain `intl` refusal;
    provider suites passed 173 cases with five optional skips per platform.
    All 15 single-block `MRG.XG`/`YG` pairs on those copies have a YG entry
    referring to the XG block whose first full key and entry count match;
    Windows/Linux probes agree. Multiple blocks/entries remain unsupported by
    that probe. New external `DBWINUS0` tests compare explicit mixed-key
    boundaries across three synthetic XG blocks and one three-entry YG
    block, and reject six damaged-tree variants in both case modes.
    The focused suite previously passed 23 tests on Windows/Linux. A
    subsequent synthetic mixed-key two-level YG tree checks every boundary
    across 114 XG blocks and rejects 14 malformed variants in both case
    modes; the focused suite passes 25 tests per platform. The actual
    family-stage builder now also produces three XG blocks and three YG
    entries for 200 mixed-key rows in both modes; explicit boundary checks
    and non-ASCII refusal pass. The complete staged four-member family now
    passes the actual validator; explicit table and primary-index checks
    and four separate corrupt-member refusals pass in both modes. Its
    focused publisher suite passed 27 tests with two optional skips per
    platform. Actual synthetic publication now succeeds after a corrupted
    stage is refused and the original family is verified unchanged. Injected
    exceptions after the first and last replacement restore the original
    family and allow a successful retry on both platforms. SQLDB rejects
    the trailing-space family as not losslessly rebuildable; a separate
    lossless synthetic family passes insert/update/delete, commit/reopen,
    rollback and explicit multiblock boundary checks. A second SQLDB family
    with repeated numeric prefixes checks every full XG key against explicit
    case-sensitive/insensitive Alpha, suffix and ID ordering, plus rollback.
    With explicit `ANSIINTL` table metadata, non-ASCII SQLDB update and
    insert parameters are refused before index folding in both modes;
    rollback preserves all four files after an ASCII control commit.
    With existing U+00E4 in a case-sensitive single-block index, an ASCII
    update commits for CP1252 but CP850 is refused as not losslessly
    rebuildable; file bytes and rollback are checked. A 200-row case-sensitive
    multiblock fixture reproduces these outcomes with explicit table and
    index checks. A separate fixture places the non-ASCII value outside the
    secondary key: CP1252 commits and CP850 refuses in both index modes.
    After a caught non-ASCII parameter refusal, an explicit commit publishes
    earlier staged ASCII work; rollback discards it. A CP850 refusal before
    staging permits a read and leaves the family unchanged on commit/rollback.
    A valid subsequent write succeeds in the same transaction, including to a
    separate supported family after CP850 pre-staging refusal. A subsequent
    attempt on the first family is rejected by the single-family guard;
    staged work remains readable; a further update to that family succeeds and
    explicit commit/rollback publishes/discards both updates. A delete after
    the refusal also succeeds; commit publishes it with the staged update,
    while rollback retains both prior values. An insert after the refusal
    generates an ID and follows the same commit/rollback boundary. A
    previously refused supported family is writable in a new transaction
    after either commit or rollback. A same-process held family lock refuses
    commit while preserving staged work for retry or rollback. A second
    connection's commit causes snapshot-conflict refusals until rollback;
    its committed data remains intact. A fresh transaction on that family
    reads the new value and can reapply the update with commit or rollback.
    A second commit between the first snapshot precheck and publisher lock
    is rejected by the locked expected-member check; retry conflicts until
    rollback, preserving the second commit. A competing staged commit while
    the first publisher holds the lock is refused, and after the first
    publication its retry conflicts until rollback. An injected failure before
    stage build releases the lock and retains both transactions; a second
    commit makes the first retry conflict, whereas a second rollback permits
    first retry. A handled failure after writing the first staged `.DB` also
    cleans the stage, releases the lock and preserves those retry boundaries.
    The same holds after all four members are written, before `EndBuild` and
    validation. After successful delegate validation, a handled test exception
    has the same cleanup and retry boundaries. A fault after the locked
    snapshot recheck also releases the lock and retains those boundaries.
    After journal preparation, a handled fault removes the synthetic journal
    and stage with the same retry boundaries. After the first live replacement,
    a handled fault compensates to the original bytes with the same retry
    boundaries. Next: characterize failure after the final live replacement.
    Real multiblock semantics, lookup and writing remain unproven; the
    prototype is not connected to publication.
- [AW52-0043 — Verify `intl` secondary-index write compatibility](Tickets/AW52-0043.md)
  - Blocked: actual MRG writes fail closed on `intl`. The record encoder uses
    CP1252 for alpha writes despite `intl` read decoding as CP437; the XG/YG
    builder and validator sort composite keys bytewise, and the experimental
    comparator is not integrated or validated for mixed-field MRG keys.
    Establish the field encoding and composite comparison contract before any
    writer integration; no application write gate is opened.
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
pre-restore backup; report failure and retain that backup. Automatic recovery
after process termination or power loss is not a baseline prerequisite.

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
