# AhnWin52 Target Architecture

**Status:** Proposed target, grounded in current source inspection. This is not
a claim that the target architecture is already implemented.

## Current implementation boundary

- The product project is `..\..\..\FPC\AHNWIN52.lpi` and its program entry is
  `..\..\..\FPC\AHNWIN52.lpr`. The older `Source\AhnWin52\AHNWIN51.lpi` is not
  the documented product entry point.
- An argument-free launch with `AHNWIN52_DATA_DIRECTORY` unset or blank opens
  the read-only preview without a tenant. The user selects one under
  **Datei > Mandant öffnen/wechseln**; search is disabled until it opens.
  Tenant candidates and the supported read-only AWD/MRG/sour2 data are now
  prepared through `TGenealogyTenantSession` and `TGenealogyDataModule` before
  the preview snapshot is published. This is a bounded integration in the
  separate read-only host, not yet the lifecycle for the configured legacy
  application. Its **Auswahl**
  tab contains the search and tenant indicator and selects the person for the
  other tabs; it is not itself a preview. Separate read-only tabs show the
  available person, partnership and sibling snapshot. Other tabs clearly
  report that they are unavailable. The preview does not enable the legacy
  main form or editing; see [AW52-0032](Tickets/AW52-0032.md).
- The reference data sources, frame event risks and remaining tab-specific
  read gaps are summarized in [Frame-Data-Map](Frame-Data-Map.md).
- A nonblank `AHNWIN52_DATA_DIRECTORY` still selects the legacy data
  module/forms. If its directory or required tables fail initial validation
  on an argument-free launch, a warning is followed by the empty preview.
  Configured startup preflights required AWD and MRG opens before binding the
  selection query; this is not a cross-table snapshot or safe active switch.
  A later coordinated view-binding failure is reported and exits without
  entering the event loop. Other startup errors are not covered by the
  directory-validation fallback. The variable is a directory, not a password;
  its value is read as UTF-8.
  `--read-only [directory]` continues to force the separate preview.
- Configured startup prepares an `IConfiguredTenantSession` and the main
  form binds its seven read-only views and visible tenant identity through
  that boundary. The session borrows the application-owned module and checks
  its selection, read-only connection and transaction; the indicator also
  reacts to selection activation and dataset replacement. Destruction of the
  tracked selection source or module now routes through the coordinated view
  unbind, clears the identity and disables chart actions. Switch and creation
  entries remain disabled. If the selection closes or is rebound to another
  dataset, its source-state notification hides the page control and a
  coalesced UI callback detaches the seven read-only views after dataset
  notification dispatch; restoring the exact validated selection rebinds them
  before the page is shown again. The main-form action adapter is revoked on
  invalidation and revalidates the source, session identity and directory on
  each access; `DataModule2` is cleared on invalidation and restored only for
  that exact validated selection. DataModule destruction clears the matching
  global before teardown.
  After the first successful configured bind, the main form rejects a
  different module even if teardown cleared its tracked module pointer.
  Global legacy adapters and direct form bindings remain, so this is
  not full MVVM, module ownership by the interface, or a safe main-form
  tenant switch; see
  [AW52-0040](Tickets/AW52-0040.md).
- `..\Services\ReadOnlyPersonSearch.pas` implements the in-memory
  search/family lookup and maps SQLDB datasets supplied by the DataModule into
  the preview snapshot. The older direct-reader helpers now live solely in
  `..\..\AhnWin52Tests\ReadOnlyPersonSearchLegacyReader.pas`, where their
  existing compatibility tests still use them. Snapshot searches operate on
  UTF-8 rather than rejecting characters outside CP850; source-resolution and
  collation restrictions remain.
- `..\AhnWin52\DataModules\GenealogyDataModule.pas` owns a tenant-scoped
  native DBParadox connection and transaction and binds its SQL datasets
  read-only. `TGenealogyTenantSession` prepares a candidate DataModule with
  required AWD and optional MRG/sour2 SQLDB queries before activation; failed
  preparation leaves the active session in place. Activation also rechecks
  that the candidate connection remains read-only and its person and optional
  queries are active, read-only, and bound to that same connection and
  transaction before releasing the old module. Synthetic Windows/Linux
  selection-host tests cover this path, including a CP850 non-ASCII field.
  Its `IReadOnlyPersonSnapshot` deep-copies nested partnership arrays both
  when created and when returning a person, so callers cannot mutate the
  retained in-memory snapshot through shared dynamic arrays. Its overview,
  given-name, family and indexed-lookup result arrays are also caller-owned;
  regression tests mutate returned arrays and verify later queries remain
  unchanged. This does not prove complete protected-tenant reads,
  cross-provider behavior, safe writes or complete file-family persistence.
- FPCUnit sources live in `..\..\AhnWin52Tests`; current product validation and
  cross-platform availability must be established by the baseline ticket.
- The user confirms the DBParadox checkout is
  `C:\Projekte\Delphi\Components\Source\DBParadox`. Product and test projects
  use the registered Lazarus package; reproducible clean-machine registration
  and redistribution terms remain open. The user prohibits any pxlib
  dependency; the former `TParadox` datasets and package search paths were
  removed from the product.
  The package manifest is `C:\Projekte\Delphi\Components\FPC\DBParadox.lpk`;
  the separate `Public_Genealogy\Components` tree is not the provider source
  for AhnWin52 and is not included in the genealogy-only sparse checkout.
- GEDCOM parser/model code and separate tests exist under
  `..\gedcom-import`, `..\Test_Gen` and `..\..\FPC\fpcTestGedComFile.lpi`, but
  they are not included in the main `AHNWIN52.lpi` unit/path list. Their
  existence and 5.5.1 header support do not establish product integration or
  conformance.

## Cleanup and Delphi reuse boundary

The configured name-day menu now uses a shared LCL preview over the existing
`IReportPageSource` contract, with separately injected PDF and printer
services. The name-day page source is the first caller; other Delphi reports
have not yet been migrated. Both current output paths rasterize pages at
96 DPI; the PDF is not searchable and real printer behavior has not been
verified. This is an incremental preview foundation, not complete Unit16
parity.

The current product still needs its DataModule-backed DBParadox access,
session/snapshot services and read-only views. The legacy main-form and
secondary-form bindings also remain needed until their consumers are migrated;
the separate preview is the only implemented interactive read-only tenant
switch. Do not delete these transition paths or untracked Delphi resources
merely because their names look old.

The Delphi source tree is the preferred basis for replacing the legacy
Lazarus forms, frames, models and services. Port each with its behavioral
tests, adapting VCL/BDE dependencies to LCL and the existing tenant
interfaces. Preserve the data module and tenant management.

Concrete status and remaining reference candidates:

- `Views\AHNText.pas`, `ViewModels\AHNTextVM.pas` and
  `Models\AHNVirtuelleFelder.pas` now have FPC counterparts. The configured
  text tab uses Delphi's title priority and separates leading virtual
  GEDCOM lines from visible comment text. The text frame retains a temporary
  validated data-module binding; the memo remains read-only. Delphi's
  virtual-field editing routines are tested but are not connected to writes.
- `Views\AHNAdresse.pas` and `ViewModels\AHNAdresseVM.pas` now have FPC
  counterparts. The configured address tab uses its Delphi title rule with
  UTF-8 uppercasing. The frame retains a temporary validated data-module
  binding and suppresses editing and address callbacks in read-only mode.
- `Views\AHNSuche.pas` and `ViewModels\AHNSucheVM.pas` now have FPC
  counterparts with local data binding, title rules and an injected search
  action contract. The legacy hidden tab still has no dataset or selection
  actions; its existing right-click dialog is reached through an injected
  host adapter. It is not yet a complete Delphi search workflow.
- `ViewModels\AHNDatumsAnzeigeVM.pas` delegates dates and age calculations
  through callbacks. The current FPC age/date models have focused tests but
  are not connected to a corresponding date view model. Adapt the contract
  to injected interfaces and verify locale, partial dates and delegate
  lifetime rather than introducing global form access.
- `ViewModels\AHNEheVM.pas` and `AHNGeschwisterVM.pas` contain existing row
  and navigation-presentation rules and use `AHNEheSignale` /
  `AHNGeschwisterSignale`. Compare their tests and input semantics with the
  current read-only relationship grids before migrating them; direct
  dataset access, subscriber ownership and teardown still need design.
- `ViewModels\AHNAuswahlVM.pas` describes Delphi's inline numeric/name search
  dispatch; the current FPC selection has its own search behavior. It is a
  behavioral reference, not a drop-in replacement for the existing flow.

Delphi VCL controls, BDE-backed data modules and Windows-specific hosts are
not drop-in Lazarus components. Reuse workflow rules and test cases behind
LCL views and DBParadox-backed interfaces; keep switching, creation and
writes behind their existing evidence gates.

## Proposed runtime model

### Text encoding

The application-facing text contract is UTF-8 across views, view models,
services and interfaces. The DataModule/provider boundary is responsible for
converting database text to and from the actual storage encoding, with
unrepresentable writes reported rather than silently corrupted. External OS
and document APIs may require their own boundary representations. Existing
legacy code and report paths have not all been migrated to this contract.
The FOKO DBF report snapshot is now created through the DataModule; its
data-layer adapter converts the supported CP437 fields and marks the returned
string fields UTF-8. The caller owns the read-only snapshot.

### Reporting

The user now specifies the QuickReport-free Delphi 5.1a reporting design as
the reference, with fpPDF for PDF output. Neither QuickReport nor LazReport
is a target product dependency. Existing Lazarus LazReport work is evidence
and transitional material, not the chosen target architecture. fpPDF is a
PDF backend, not a report engine or preview. Migrate each report workflow
with its preview, printing, export and layout behavior verified before
integration; do not remove a working path before its replacement is verified.

The longer-term direction is an output-neutral document model with separate
output drivers, introduced incrementally rather than as an immediate rewrite.
PDF output must eventually support internal links to positions within the
document, including forward references; this is needed for an OSB. Such links
are distinct from external URLs and PDF outline entries. The Delphi fpPDF
port currently exposes external URI links, not an internal-link API; the
requirement is not yet implemented or verified.

The authoritative `FPC\AHNWIN52.lpi` no longer includes the QuickReport
compatibility search path. Isolated full Windows and Linux builds succeeded
without compiling the QuickReport compatibility units or `QRPrgres`; this is
build evidence for the current product, not proof that all legacy report
workflows have been migrated.

### Tenant session

The intended application is one main window with coordinated tabs. **Auswahl**
is the first tab and selects the current person for the other tabs; search
and tenant identity are confined to that tab. The other tabs display and,
once their individual safety gates permit it, edit information for that same
person. A selected-person change must update those views consistently. The
current separate read-only host is an interim implementation, not the desired
product architecture or a definition of Auswahl as a preview.

The data module owns tenant opening, switching, the connection and transaction,
read-only capability, and the data supplied to every tab. The UI requests
these operations and presents the active identity;
it must not open Paradox tables independently. Data may be projected into
view models or snapshots, provided their source is the data module's access
boundary. [AW52-0040](Tickets/AW52-0040.md) tracks the missing integration.
The tenant is the single source of truth: views display tenant data or
derived projections, but must not be used as the data source for reports or
other internal processing. Views supply explicit user input, such as edits,
selections and report options. Derived data must follow the active tenant and
its changes rather than treating displayed values as authoritative. This is
a target rule, not a claim that legacy views already comply.
Switching is a controlled lifecycle:

1. Validate the candidate tenant without discarding the active one.
2. Resolve unsaved changes explicitly once write workflows exist.
3. The selection-host `TGenealogyTenantSession` prepares its candidate
   independently and validates the data required by that host before
   activation. This staged path does not yet replace `InitializeDataAccess`
   for the configured legacy application; that initializer still closes its
   existing connection before rebinding and is not by itself a safe
   late-failure switch.
4. After successful preparation, the selection host releases the old session
   and publishes its identity and snapshot together. Full legacy dataset,
   form-binding and cache rebinding remains outstanding. On failure, keep the
   prior tenant usable; never show one tenant's data under another tenant's
   identity.

Cancellation and a failed open do not count as a successful switch. Recent
tenant persistence remains a separate decision; any preference belongs in a
per-user writable configuration directory, not beside the executable.

### Tenant-owned background work and place suggestions

The DataModule/session boundary also owns the lifetime and tenant identity of
long-running data tasks. A view requests an immutable result snapshot; it
does not start its own tenant scan or retain a provider cursor. If a place
suggestion list is opened while its frequency calculation is still running,
the DataModule supplies a snapshot of the results available at that moment.
The calculation continues, and later results are used by a subsequent request
or refresh rather than changing the list while the user is choosing.

Use a timer on the UI thread to advance work cooperatively in bounded chunks,
not a worker thread. Return to the message loop between chunks and do not call
ProcessMessages inside them. A row/time budget limits each chunk but cannot
preempt a slow individual provider call; responsiveness must be measured.
The user expects work using the person-selection cursor to pause while the
first (Auswahl) tab needs it and resume or restart when it is available.
Other cursor users, dataset events, cursor state and shutdown still require
coordination; a timer alone does not make them safe.

Every result is scoped to the tenant session that requested it. On a tenant
change or session shutdown, stop or invalidate outstanding work before
releasing its data context; late results from an old tenant must be discarded.
The DataModule publishes snapshots with enough session/revision identity to
reject stale results. Background progress alone does not change an open
suggestion list; user typing may request a new filtered snapshot. Clear the
suggestions on exit without modifying the entered or stored value.

Creating a tenant is a separate future DataModule operation, not a side effect
of opening one. It must create and validate a staged tenant before activation,
and remains subject to the write, backup and recovery gates. Neither this
capability nor asynchronous place suggestions is implemented by this
architecture note.

### Provider boundary

Introduce only the narrow repository/session contracts required by verified
workflows. Tenant context must be explicit at the boundary. Keep Paradox
file-naming, field/index behavior, encoding, cursor state and transaction
semantics within its adapter. UI, navigation and future alternate adapters
must not assume implementation-specific SQL or record ordering.

The target Paradox implementation is the user's SQL driver. Confirm the
component's location/version, Lazarus and FPC compatibility, Linux support,
license/redistribution terms, and actual read/write capabilities before
choosing project wiring. A boundary is preparation for a possible future SQL
backend, not proof of portability or a migration requirement.

Provider capability must be explicit. A read-only mode must never silently
pretend that an incomplete or failed write succeeded. Specify the actual
transaction boundary, conflict behavior, required indexes/memo sidecars,
reopen correctness, and errors/cancellation for each write. Do not assume
or universally require multi-table atomicity or crash-safe staging.

### Protected-tenant credentials

`AHNWIN52 --set-passwd` opens a masked local dialog with confirmation and
explicitly persists the password for the current OS user; the flag accepts
no password argument. On Windows it uses the same Generic Credential target,
`AhnWin52Backup/ParadoxDatabasePassword`, and UTF-16LE blob as the supplied
backup tool. On Linux it uses Secret Service with schema
`org.ahnwin52.Credentials` and the target as the `target` attribute. Linux
requires an available, unlocked, **encrypted persistent** keyring; the
application cannot verify how a Secret Service backend is configured and
never falls back to a plaintext file. The OS store can be accessed by other
programs running as the same user; it is not protection against malware
already acting as that user.

The setup clears its controls and mutable buffers on completion or error,
but managed-string, widget and OS memory copies cannot be guaranteed erased.
The unused legacy password literal was removed from the active main-form
source; historical and backup copies were not scrubbed.
The credential-store API can read the stored value, but its consumption by
DBParadox has not been established. The user assigned password handling to
DBParadox, so AhnWin52 must not impose a separate authentication gate. The
user-supplied backup tool's cipher is derived from GPL-2.0 pxlib. The
component contains a Pascal cipher, but its provenance and distribution
licensing are not established. Legacy Paradox table protection is not a
modern confidentiality or access-control boundary.

The existing legacy dialog is not wired to DBParadox and does not roll back
earlier Add/Remove operations on cancel. The application-added rejection of
encrypted tables has been removed; a synthetic encrypted read through the
data module passed on both platforms. This does not establish correctness for
all protected tenant tables or password authentication. The provider's explicit
`ReadOnlyAccess` mode reads supported tables without creating sidecars or
performing recovery, and rejects a pending journal or a coordinated writer.
Non-DBParadox writers do not participate in this locking
protocol and must be stopped before reading; their concurrency cannot be
detected or guaranteed safe. AW52-0019 remains blocked on verified reads.

### Filesystem ownership and permissions

- **Installation tree:** read-only at runtime. No tenant data, preferences,
  logs, temporary files, backups or generated reports may be written beside
  the executable as an implicit fallback.
- **Tenant tree:** selected data source. It may be readable but not writable;
  inspect capabilities, expose read-only mode and disable writes when needed.
  Do not assume a read-only directory is invalid for browsing.
- **User configuration/cache:** OS-appropriate per-user writable locations;
  exact directories and persistence/privacy policy need an implementation
  decision and tests.
- **Exports/backups:** explicit user-selected destinations; verify writable
  destination, avoid accidental overwrite, and disclose sensitive data.
- **Temporary/staged restore data:** use a writable location on a suitable
  filesystem and clean up safely; never report success if publication was
  partial.

Resolve relative paths against the explicit tenant root rather than process
current directory. Test spaces, Unicode, long paths where supported, missing
files and access-denied errors on both target platforms.

### Current path audit findings

The proposed ownership rules above are not yet enforced in the legacy
application:

- The legacy FPC data-module path requires `AHNWIN52_DATA_DIRECTORY`; an
  unconfigured argument-free launch instead opens the separate preview.
  Static table names are resolved under the configured directory, with
  ambiguous case-insensitive matches rejected; the data module assigns a
  native connection/transaction and read-only flag to the datasets.
  Dynamically assigned names, unsupported formats and a complete interactive
  tenant lifecycle still need evidence.
- The user designated legacy `par.cfg` read-only. The caption close action
  now writes its existing 51-byte record to `par2.cfg` under the per-user
  `GetAppConfigDir(False)` directory, not beside the executable. No FPC
  reader or automatic migration was found. `FokoAbbreviationsForm` reads
  `foko.abk` beside the executable as a static, read-only installation
  resource, consistent with the Delphi path inventory. The unused hidden
  file-list controls that streamed `C:\lazarus` were removed. Other path
  behaviors still prevent a full read-only-install claim.
- The close sequence no longer deletes `_q*.*`, `vorfa.txt` or `kn.txt` from
  the process working directory. Such files are retained until their ownership
  and safe cleanup are defined.
- The separate read-only preview is narrower: it resolves the selected
  directory to an absolute path, asks its DataModule session to read the
  supported tables, and the searched preview code does not write or change
  process CWD. Its startup smoke tests used an unrelated working directory
  and a synthetic tenant; broader installation and permission cases remain
  unverified.
- `Unit16` and `Unit18` text-export handlers use selected save-dialog paths.
  Unit18 writes an exclusively created sibling staging file and publishes it
  only after the export closes successfully. Replacement does not preserve
  prior destination permissions or ACL; Unix staging uses mode 0600 and
  Windows staging inherits directory security. Cleanup is best effort and
  crash durability and network-filesystem rename behavior are not established.
  Unit16 recovery and broader permission and arbitrary-CWD behavior still
  need end-to-end validation.
  Apart from caption configuration, no active application-owned per-user
  cache/log/temp root or complete backup destination was established. Do not
  treat generic vendored-library helpers or reverse-engineered backup comments
  as implemented backup behavior.

## Data safety

### Legacy Paradox

Treat the full table file family as a unit: `.DB`, primary and secondary
indexes, memo files and any required provider/lock files. An in-memory builder
or primary-index test is not a production writer. Keep each write gated
until its required indexes, memo behavior, SQLDB DML and platform behavior
are established; crash-safe publication is not a universal prerequisite.
Consult the latest
`..\..\..\DevOps\AhnWin-Next-Reconstruction-Slices.md` as historical
reconstruction evidence; the current AhnWin52 tickets supersede its BDE
requirements. Do not copy historic pass counts into new acceptance evidence.

### Backup and restore

Backup must be consistent against concurrent access and include the complete
tenant contents required for reopen. Record an integrity manifest and verify
the result. Restore replaces an existing tenant only after a prominent warning
and explicit confirmation; validate source, destination and contents first,
then create and verify a safety backup of the current tenant. Stage and verify
replacement, define handled-error reporting and retain the safety backup.
Verify that the backup can restore the prior tenant on disposable fixtures.
Do not claim automatic recovery from process termination or power loss.

### GEDCOM

Begin with a separately tested GEDCOM 5.5.1 mapping specification. Export must
not mutate tenant files. Import validates and previews before writes and
supports a new tenant or confirmed active-tenant merge. Decide duplicate
matching, identity/ID remapping, unsupported records and field conflict
policies before merge code. Both modes require complete provider and recovery
gates. GEDCOM 7 is deferred assessment only.

## Evidence and references

The behavioral source of truth is the Delphi reconstruction and its
`Referenz-Testmatrix.md`; IDR output in `Projects_AhnenWin` is supporting
evidence. The baseline and bounded fresh Windows build/test result are recorded
in [Evidence-Matrix](Evidence-Matrix.md). Consult current tests and
reconstruction notes through the links in `README.md`. Distinguish observed,
inferred, proposed and unverified claims in tickets.
