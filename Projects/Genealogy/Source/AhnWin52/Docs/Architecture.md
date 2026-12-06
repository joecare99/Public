# AhnWin52 Target Architecture

**Status:** Proposed target, grounded in current source inspection. This is not
a claim that the target architecture is already implemented.

## Current implementation boundary

- The product project is `..\..\..\FPC\AHNWIN52.lpi` and its program entry is
  `..\..\..\FPC\AHNWIN52.lpr`. The older `Source\AhnWin52\AHNWIN51.lpi` is not
  the documented product entry point.
- `..\AhnWin52Application.pas` has separate normal startup and
  `--read-only <directory>` preview paths. Normal startup creates the legacy
  data module/forms; the preview reads legacy Paradox tables into memory and
  does not enable legacy editing forms.
- Normal startup currently resolves its data directory from
  `AHNWIN52_DATA_DIRECTORY` or falls back to the executable directory. The
  environment-variable override is not an interactive tenant selector and
  does not prove that every dataset uses the same provider/path configuration.
- `..\AhnWin52\Services\ReadOnlyPersonSearch.pas` implements preview data
  reading and family lookup. Its encoding/collation/source-resolution
  restrictions are intentional safety/compatibility boundaries; retain them
  unless separately evidenced and tested.
- `..\AhnWin52\DataModules\GenealogyDataModule.pas` exposes SQL datasets and
  interim Paradox table usage. Existing adapters and DFM bindings do not prove
  cross-provider behavior, safe write transactions or complete file-family
  persistence.
- FPCUnit sources live in `..\..\AhnWin52Tests`; current product validation and
  cross-platform availability must be established by the baseline ticket.
- The user confirms the DBParadox checkout is
  `C:\Projekte\Delphi\Components\Source\DBParadox`. The product LPI's relative
  DBParadox path resolves elsewhere and is absent, while this machine's fresh
  Windows build found the confirmed checkout through Lazarus registration.
  Make that dependency resolution explicit/reproducible; do not rely on an
  implicit machine-local registration for clean builds or redistribution.
- GEDCOM parser/model code and separate tests exist under
  `..\gedcom-import`, `..\Test_Gen` and `..\..\FPC\fpcTestGedComFile.lpi`, but
  they are not included in the main `AHNWIN52.lpi` unit/path list. Their
  existence and 5.5.1 header support do not establish product integration or
  conformance.

## Proposed runtime model

### Tenant session

The UI owns a tenant-session coordinator that opens one selected directory,
validates required files, constructs the selected storage adapter, and exposes
an active tenant identity. Switching is a controlled lifecycle:

1. Validate the candidate tenant without discarding the active one.
2. Resolve unsaved changes explicitly once write workflows exist.
3. Close and release old datasets, transactions, forms' data bindings,
   navigation history and tenant-scoped caches.
4. Initialize the candidate and publish its identity only after successful
   open. On failure, leave the prior tenant usable or close cleanly; never show
   one tenant's data under another tenant's identity.

Cancellation and a failed open do not count as a successful switch. Decide
startup/recent-tenant persistence separately; any preference belongs in a
per-user writable configuration directory, not beside the executable.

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
pretend that an incomplete or failed write succeeded. Required guarantees for
each write include atomicity or recoverable staging, conflict behavior,
indexes/memo sidecars, reopen correctness and errors/cancellation.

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

## Data safety

### Legacy Paradox

Treat the full table file family as a unit: `.DB`, primary and secondary
indexes, memo files and any required provider/lock files. An in-memory builder
or primary-index test is not a production writer. Keep writes gated while
secondary indexes, memo behavior, SQLDB DML, BDE reopen/lookup, crash-safe
publication and Linux remain unverified. Consult the latest
`..\..\..\DevOps\AhnWin-Next-Reconstruction-Slices.md` and linked evidence;
do not copy historic pass counts into new acceptance evidence.

### Backup and restore

Backup must be consistent against concurrent access and include the complete
tenant contents required for reopen. Record an integrity manifest and verify
the result. Restore replaces an existing tenant only after a prominent warning
and explicit confirmation; validate source, destination and contents first,
then create and verify a safety backup of the current tenant. Stage and verify
replacement and define rollback on interruption before implementation. If
provider or filesystem semantics cannot guarantee recovery, do not enable
restore.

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
