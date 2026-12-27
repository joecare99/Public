# AhnWin52 Baseline and Traceability Matrix

**Inventory date:** 2026-12-25

**Scope:** Repository/source inspection, fresh Windows builds/tests, Linux
product and preview-suite builds/runs, application path audit and probes on
user-authorized dummy tenant copies. Subsequent read-only checks of a
user-supplied sample tenant are identified below.
“Verified” below describes the exact bounded evidence, not general feature
parity.

## Delphi relationship-chart models

The Delphi reference fan, ancestor and descendant calculation models and
their immediate source, layout, raster and formatting units have been copied
into 5.2. Focused FPCUnit adaptations of the Delphi fan geometry/person,
ancestor and descendant calculation tests ran five cases without
errors/failures or skips on Windows and WSL/Linux (FPC 3.2.2).

The options dialog, additional calculation/layout/drawing services and the
Delphi chart-text model have also been copied and adapted for Lazarus. Text
rows are held in a separate managed array instead of 32-bit pointer slots in
the legacy 408-byte raster. The ancestor and descendant mirror models now
store IDs, gender, religion and relationship text as managed strings instead
of short strings in raw byte buffers. Their session text arrays are managed
directly. The chart raster's IDs, gender, image paths and relationship flags
likewise use managed person records rather than byte-addressed short strings.
Focused tests cover long UTF-8 values, reuse, and drawing sessions in both
orientations. An isolated runner passed 17 tests on Windows and Linux/GTK2
(WSLg), including options, repeated bitmap drawing, chart text and mirrors.

The configured read-only snapshot now feeds the chart source adapters. The
main window exposes the ancestor and descendant charts in both horizontal
("Grafik horiz.") and vertical ("Grafik vert.") modes, plus the
"Fächerdiagramm", after a configured tenant is bound. The Lazarus chart form
calculates, lays out, draws and scrolls the four ancestor/descendant charts;
the fan chart uses the migrated fan model and an LCL/WinAPI-compatible
renderer with radial text and sector clipping, and hides the chart scrollbars.
Its options dialog limits the fan to the supported 1–8 generations. The
ancestor session reports whether any parents were found, so an isolated
proband does not open a blank ancestor chart. All these paths are read-only.

The Windows product project built and linked successfully. A fresh focused
fan-chart runner passed five tests (three model and two renderer tests) on
Windows and Linux/GTK2, with zero errors, failures or skips. Renderer tests
cover visible person text, omitted dates in the outer ring and the one-
generation proband case. No real configured tenant, reference-image
comparison, print/PDF output or DIB/JPG export was tested or implemented.
The Linux product build was blocked before compilation because the
`CmpSQLTable` Lazarus package is not registered or available in the WSL
environment; the focused Linux renderer build does not depend on that package.
Fixed legacy byte offsets and remaining byte-oriented text handling have not
been fully validated for UTF-8 or both platforms. The full Windows test
project remains blocked by the missing old `Unit13` import in
`tst_AHW52_GraphicFormTests`; the focused tests do not replace its form
coverage.

## Configured read-only pictures gallery

The main configured frame now follows the selected person and loads the
Delphi `a`–`y` image slots through an injected
`IAHW52PictureGalleryRepository`. The UI and ViewModel receive neither the
tenant path nor filesystem access. The current file adapter confines the
5.1a `Bilder` filename convention to tenant-relative handle operations; a
media-table implementation can replace it without changing the presentation
contract. Image swap/save remains disabled.

Windows and WSL/Linux product and test projects built. The focused pictures
suite passed 11 cases on each platform, with no errors/failures. Windows
skipped one Linux-only permission test; Linux had no skips and ran on the
existing WSLg display. Synthetic JPEGs verified slots 2 and 26, isolated
person selection, decode dimensions, malformed-image status, unchanged image
bytes and final-symlink refusal. No real tenant, real-world image, full suite
or visual comparison was used. Synthetic decoder probes elsewhere in
AW52-0040 show that truncated streams may still decode with different pixels;
the dimension and byte limits are not complete JPEG integrity validation.
Live tenant switching remains disabled.

## UTF-8 graphic text helpers

The graphic text helpers and their form adapters now accept application
strings instead of legacy ANSI bytes. Uppercasing and fixed label slices
operate on UTF-8 characters; ASCII label behavior is retained by focused
regression cases. Windows and Linux product and test builds passed, and the
17 graphic-form tests passed on each platform, including multibyte uppercase,
prefix, suffix and leading-dot cases. This does not establish UTF-8
correctness for the remaining graphic renderer or the entire application.

## UTF-8 place search

The legacy place-search dialog now performs non-exact case-insensitive
matching with UTF-8-aware uppercase conversion for the query and each field
value, and applies the original 31-character selection limit without
splitting multibyte sequences. Its synthetic datasets declare UTF-8,
matching the intended DataModule-to-UI contract. Windows and Linux
product/test builds passed, and all ten place-search selection tests passed,
including accented place/person names and a multibyte character at the legacy
width boundary. This verifies the matching code on UTF-8 input, not conversion
of legacy database storage encodings.

## DBParadox alpha read boundary

The DataModule integration tests now assert that alpha fields decoded from
the `intl`, `intl850` and `ANSIINTL` table sort orders are exposed with
`CP_UTF8` metadata as well as UTF-8 string values. The person-search snapshot
also checks the metadata on a decoded CP850 surname. This verifies the
connector-to-DataModule read contract for the tested encodings; it does not
cover non-ASCII writes.

## Search frame and UTF-8 snapshot search

The hidden related-selection tab now hosts the adapted Delphi `AHNSuche`
frame, local data source, title rules and injected action contract. The
existing right-click dialog is supplied by a host adapter rather than
accessed by the frame. The old tab-specific frame files were removed.
The host still does not bind the hidden frame's dataset or implement its
selection/cancel/filter actions.

The in-memory snapshot no longer converts search input to CP850 or rejects
valid UTF-8 outside that code page. Cyrillic and Japanese search and title
cases pass without imposing a storage encoding on the UI. Windows and Linux
product/test builds passed, along with three search-frame tests, five launch
tests and 66 selection tests including the M12 Golden case; each selection
suite had three unrelated fixture/locale skips. The full application's
UTF-8 boundary migration and write conversion are not established by these
tests.

The FOKO DBF report adapter now resides in the data layer and is called
through `TGenealogyDataModule.OpenFokoReportData`. It retains the existing
CP437/schema validation and returns read-only fields marked UTF-8. Five FOKO
data tests and 23 report-host tests passed on Windows and Linux; the latter
ignored two Windows and four Linux platform/display-specific cases. The Linux
run used an isolated link to the already installed SQLite runtime.

## FOKO create and edit dialogs

The create dialog is wired to read association names from `FKMG.DB`, but its
file-generation action remains disabled because the Delphi workflow clears
and rewrites FOKO data and no safe write/recovery contract has been proven.
The separate edit menu opens a first read-only grid slice based on the Delphi
`AHNFokoBearbeiten` form, using the existing schema-checked CP437 DBF reader.
Edit/save, deletion, sorting, text export and print/preview are not yet
implemented. The Windows product build passed and the focused editor tests ran
three cases with zero errors/failures. The authoritative full test-project
build still stops at the missing `Unit13` dependency in
`tst_AHW52_GraphicFormTests`; Linux editor tests and full-suite execution have
not been verified.

## Delphi Golden fixture through DBParadox

The Delphi Golden runner was rebuilt from source and run against its M12
fixture on an isolated copy with a short temporary path. Its 201 registered
tests and 10 import tests passed, including the byte-identical `.hej` export.
The original 163 fixture files, including its manifest, retained their
SHA-256 hashes.

The 5.2 selection suite now includes `DelphiGoldenFixtureBindsTextAndAddress`.
Set `AHN_GOLDEN_DIR` to the Delphi `Tests\Fixtures\M12` directory to run it;
without the variable it is explicitly ignored, and an invalid fixture fails.
The test checks the identity of both `.hej` files, copies the fixture, opens
the copy through the configured DataModule/DBParadox session, traverses the
people and checks the text and address views against their selected fields
and Delphi title rules. It checks that the original and copied files do not
change. Windows and Linux test builds and the 66-case selection suite passed
with the Golden case enabled; each suite had three unrelated optional or
platform-specific skips.

This verifies the read-only UI binding to this fixture, not an independent
field-by-field BDE comparison, editable behavior, or a 5.2 `.hej` round trip.
The `.hej` identity check does not authenticate all table contents; supply
the known M12 fixture rather than another dataset with the same `.hej` files.

## Delphi text and address frame migration

The configured address tab uses an adapted Delphi `AHNAdresse` frame,
`AHNAdresseVM` and `IAdresseAktionen`. Its input controls have Delphi
names and local read-only data bindings; the title uses UTF-8-aware
uppercase. The data-module validation and read-only callback suppression
remain in place. Windows and Linux product/test builds passed; the
address-frame suite ran five cases, the text-frame suite five and the
selection suite 65, with zero failures/errors on each platform and three
selection fixture/locale skips per platform. Editing, custom VCL text-hint
controls and complete address workflow parity remain open.

The configured text tab uses the adapted Delphi `AHNText` frame,
`AHNTextVM`, `ITextAktionen` and `AHNVirtuelleFelder`. It shows the
visible-comment projection and original title priority while keeping the
existing validated, read-only module binding and suppressing save callbacks.
No memo writes are enabled. Windows and Linux product/test builds passed;
the ported Delphi model suite ran 11 cases, the text-frame suite five and
the selection suite 65, with zero failures/errors on each platform. The
selection suite ignored two optional BDE fixtures and one platform/locale
case per platform. Synthetic sidecar fixtures were checked for non-mutation.
This is one migrated frame, not completion of the Delphi migration or a
proof of arbitrary protected memo fidelity.

## Direct-reader cleanup and Delphi reuse

The three legacy direct-reader implementations were moved unchanged from
the product service into `AhnWin52Tests\ReadOnlyPersonSearchLegacyReader.pas`;
all their located consumers are test cases. The DataModule-backed product
snapshot path is unchanged. Windows and Linux product/test projects built,
and the focused selection/reader suite ran 65 cases on each with zero errors,
zero failures and three ignored (two optional BDE fixtures and the
platform/locale-specific case). Linux used private authenticated Xvfb.
This does not prove complete tenant compatibility or make the legacy main
window safe to switch. Concrete candidates and dependencies for reusing
Delphi view models and behavioral tests are listed in
[Architecture](Architecture.md#cleanup-and-delphi-reuse-boundary).

## Configured session identity and creation gate

The configured composition root now prepares a borrowed session reference
and the main form binds its seven existing read-only views, identifies the
tenant and rejects replacement while already bound. A synthetic Unicode-path
test covers candidate rejection, disabled switch/create items, query
close/reopen, rejection when the query is writable, clearing the identity
when tenant A's source is redirected to tenant B's dataset, application
ownership and source teardown. Restoring A restores its label. The
DataModule now verifies the exact read-only query, connection and transaction
bindings; the UI data link reevaluates identity on dataset changes. The
preview's creation item is also disabled before and after opening. Both
product builds passed. The focused suites ran 65 tests on Windows and Linux,
each with zero errors/failures and three ignored. Resize, close and
selection-frame suites ran 11/10/3 cases on Windows and 12/11/3 on Linux with
no failures; one Linux close case was ignored in the root-mapped test
namespace. Linux used private authenticated Xvfb. These checks do not prove
full legacy rebinding, safe concurrent operations, native dialogs, full-suite
behavior or creation. AW52-0046 records workflow-specific reference evidence
and the remaining schema, provider, publication and 5.1a interoperability
gates.

The versioned M12 5.1a test fixture's manifest records a populated snapshot
of 162 files / 683,259 bytes from an `AHNENWIN_Test2` test copy. A
filename/size-only check confirmed the count and byte total without reading
genealogy records. It contains additional `ahntab.DB` and `chnt.DB` files
beyond the 26 static DFM table names, demonstrating that the DFM inventory
does not describe the complete populated file set. This is evidence about
that fixture only; it is not an empty-tenant schema or a list of mandatory
creation outputs.
The filename comparison found all 26 static DFM `TableName` families in
the fixture's 28 `.DB`/`.DBF` files, plus `ahntab` and `chnt`; runtime-created
and optional families remain outside this bounded comparison.

## Read-only tenant session boundary

The separate preview now receives an `IReadOnlyTenantSession` from the
application composition root. The DataModule-backed implementation prepares
the candidate and search snapshot before activation; the form retains the
snapshot provider while accessing its borrowed person-search object. A fake
session test covers failed candidate retention, refusing replacement of an
active session, and resetting the session. The existing synthetic preview
switch tests remain in the focused suite. Windows and Linux product builds
succeeded, and the focused suite ran 55 tests on each platform with zero
errors, zero failures and three ignored. A simulated synchronous reentrant
callback during preview opening also verifies that nested opens, reset via
`SetPeople`, and replacing the session are rejected, and that retry works
after a failed open. This UI-thread guard does not establish safety for
arbitrary callbacks, threading or configured main-form switching. Empty-tenant
creation is also not implemented; see AW52-0005, AW52-0006 and AW52-0046.
The preview can now explicitly close an active tenant: successful close
resets the session and visible state, while a synthetic reset failure retains
the current selection and identity. A close-and-reopen fixture case verifies
subsequent activation. The focused preview suite ran 58 tests on both
Windows and Linux, with zero errors/failures and three ignored on each. Linux used an authenticated
private Xvfb and private `/tmp` in a user/mount namespace. This is not a
full application test-suite run.
The preview menu now reports open/close errors explicitly; a test override
captures messages for missing and invalid candidates and an injected reset
failure while checking cancellation and subsequent successful operations.
The direct APIs continue to propagate errors. Both focused suites ran 58
tests with zero errors/failures and three ignored, and both product builds
passed. The actual modal error dialog was not automated.

## Configured startup candidate

The configured startup now creates its read-only person selection as part of
candidate preparation, before assigning `DataModule2` or creating the main
form. A synthetic test holds an existing readable module while an invalid
person-schema candidate is rejected and freed, checks table bytes, then
prepares a valid second candidate. The focused selection suite ran 56 tests
on both platforms with no errors or failures and three ignored. The separate
data-access suite ran 26 tests on Windows and 28 on Linux with no errors or
failures; both product projects built. This does not test the native startup
dialog, validate every MRG field, or implement an active main-form switch.

## Main-form read-only view unbinding

The configured form now has one operation to unbind its selection, details,
children, text, address, siblings and partnerships read-only views. A
synthetic lifecycle case binds these views to tenant A, unbinds them, frees A
and rebinds to B; B's selection and number search remain usable, and fixture
bytes and inventories are unchanged. The startup binding-error path uses the
same operation. The Windows focused suite passed 58 tests; the lifecycle test
and four related selection/navigation tests passed directly on Linux, and
product builds succeeded on both. This does not unbind raw legacy controls,
replace global interfaces, quiesce all callbacks, or enable switching the
configured main form.

The startup now calls a coordinated form binding operation rather than
binding its seven views inline. Synthetic selection-open and partial-binding
failures leave the tested read-only views unbound, and retry succeeds; the
original exception propagates in the injected case. The focused suite ran
58 tests on both platforms with zero errors/failures and three ignored, and
both product builds passed.
Cleanup failures, native warning-dialog behavior and restoration of a
previously active main-form tenant were not tested.

## Configured tenant invalidation and legacy-global guards

The configured main form now revokes its action adapter when the selection
source is invalid and checks the active source, session identity, directory
and `DataModule2` identity whenever a guarded main-form action runs; binding
is rejected if a different module occupies that legacy global. The
`DataModule2` pointer is cleared when the configured selection becomes
invalid, restored only for the exact validated selection, and cleared during
destruction of its owning DataModule. A Unit18 export factory captured before
query close/replacement rejects source creation after invalidation.

The focused Windows suite ran 66 tests with zero errors/failures and four
ignored; the Windows product project built. The full test project still stops
at the missing `Unit13` dependency in `tst_AHW52_GraphicFormTests`; Linux was
not run for this slice. A rapid invalid-to-valid query transition before the
queued refresh is also covered: the page stays hidden until the adapter and
views are rebound. The regression fails against the prior implementation and
passes with the guard. This does not quiesce exports that already acquired a
source or other consumers retaining raw dataset references. Main-form tenant
switch and creation remain disabled.

## Fresh cross-platform baseline and Delphi test transfer, 2026-12-25

- Lazarus 4.8 / FPC 3.2.2: isolated `-B` builds of the authoritative product
  and test projects succeeded with `--no-write-project`, separate unit
  directories and session-local executables. Following the date-validation,
  number-formatting, age-text and Roman-number ports, the Windows full FPCUnit
  run passed 895 tests with no errors or failures and 17 ignored cases, including
  unavailable optional Paradox fixtures. The Linux GTK2 test build also
  succeeded with a copied Lazarus profile, private package registrations and
  isolated outputs.
- `Delphi_Ahnenwin\Tests\TestWochentag.pas` was compared with
  `AhnWin52Tests\tst_AHW52_DateWeekdayAbbreviationTests.pas`. The existing
  FPCUnit suite already checked all seven weekday labels and an invalid day.
  The empty and invalid-month cases and the 1999/2000/2001 and leap-day
  examples were transferred to that suite. The two Delphi date-view-model
  and age-delegation cases are not covered by this transfer.
- The focused weekday suite passed all five cases on both Windows and Linux,
  without skips. The lone Linux full-suite failure reproduces in the isolated
  `TTestAHW52MainFormResize` suite:
  `TestSmallWorkAreaKeepsContentAndFont` (the full run reports
  `The native window fits the work area vertically`; the isolated 12-case run
  reports `The window is inside the work area`). The run used the current WSL
  display, not the private Xvfb setup required by the Linux test guidance;
  this failure is not attributed to the weekday change. No 5.1a tenant round
  trip or write was tested.
- `Delphi_Ahnenwin\Tests\TestDatum.pas` was compared assertion-by-assertion
  with `AhnWin52Tests\tst_AHW52_GenealogyDateValidationTests.pas`. All nine
  cases pass on Windows and Linux; the focused suites report 9 run, 0 errors
  and 0 failures. The new pure model preserves the trimmed-empty check, raw
  dotted input and original invalid-date message. It is not yet connected to
  the main form/ViewModel, whose legacy `datcheck` remains commented
  reconstruction.
- `Delphi_Ahnenwin\Tests\TestZahl25.pas` was compared assertion-by-assertion
  with `AhnWin52Tests\tst_AHW52_GenealogyNumberFormattingTests.pas`. All five
  cases pass on Windows and Linux. The new pure model preserves the 25-
  character right-aligned formatting under the configured decimal separator;
  UI/product integration remains open.
- The `AltersText` cases `TestAltersTextCa` and `TestAltersTextGenau` from
  `Delphi_Ahnenwin\Tests\TestHelpers.pas` were ported to
  `tst_AHW52_GenealogyAgeTextTests.pas`. Those and a baptism-date fallback
  case pass on Windows and Linux. The age-text model remains unconnected to
  the display ViewModel and product UI.
- The `TestHelpers` six-character number cases map to the existing
  `Unit3SixCharacterInteger` and `Unit3SixCharacterSpaceInteger` suites.
  Added the exact Delphi expectations for `42` and `-12`; their focused
  suites pass 4 and 3 tests respectively on Windows and Linux.
- `TestHelpers.TestRoemischeZahl` was ported to
  `tst_AHW52_GenealogyRomanNumberTests.pas`; both focused tests pass on
  Windows and Linux. The port preserves the historical `49 -> IL` output and
  leaves the previous result untouched for values outside 0..60. Windows
  full FPCUnit now passes 895 tests; Linux runs 901 cases with no errors, one
  unrelated work-area failure and 30 ignored. The helper is not yet wired
  into an FPC product workflow.

## Current scope-change validation

- The user designated legacy `par.cfg` read-only, assigned password handling
  to DBParadox, and excluded BDE comparison as a project gate.
- An unconfigured argument-free launch now opens the separate read-only
  preview. If initial configured-directory/table validation fails, it shows a
  warning and then the empty preview. Product GUI smoke tests on Windows and
  Linux exercised native tenant selection and search with a synthetic
  Unicode-path fixture; Linux used an isolated Xvfb display.
- A user-supplied sample exposed a Paradox autoincrement `sour2.N` field
  rejected by the preview's integer-only schema check. The preview now accepts
  both four-byte variants and still rejects unsupported types and widths.
  Focused suites passed 20 tests / 2 ignored on Windows and Linux; read-only
  probes loaded the sample on both, and the Windows product opened its preview.
  The three accessed table hashes and directory entries remained unchanged.
  Source-data and collation correctness were not established by this check.
- The close action writes its caption to per-user `par2.cfg` and no longer
  deletes unowned CWD files. An isolated close/configuration suite passed
  eight tests on Windows and nine on Linux, including a preserved synthetic
  `par.cfg`, a failing destination and unowned files on confirmed/cancelled
  close. The preservation test failed against isolated legacy cleanup. The
  additional Linux case confirms the caption writer targets a separate
  writable directory while the current working directory is non-writable.
  Separate probes verified Windows user AppData resolution and Linux writing
  under an isolated `XDG_CONFIG_HOME`.
- The application-added encrypted-table rejection was removed and a synthetic
  encrypted data-module read test added. Against a later unmodified snapshot
  of the independently changing provider, the data-module suite passed 6
  Windows and 7 Linux tests, product compiles passed on both platforms, and
  the full Windows FPCUnit suite passed 723 tests with 13 ignored. All 20
  provider source files in that snapshot matched the live component by
  SHA-256 after testing. An intermediate revision had compiler and text-read
  failures; no diagnostic workarounds were used in the final runs.
- Other paths and full UI lifecycle behavior remain unverified; these changes
  do not establish complete read-only-install or arbitrary-CWD support.
- The read-only selection host now opens and switches candidate tenants via
  `TGenealogyTenantSession` in the DataModule. Required AWD and available
  MRG/sour2 data are opened through read-only SQLDB queries and mapped to the
  existing tab snapshot before activation; a failed preparation preserves the
  prior tenant and selection. Windows selection tests passed 35 cases with
  0 errors/failures and 3 ignored; the DataModule initialization suite passed
  13 cases; the Linux DataModule initialization suite passed 15 cases.
  Linux GTK2 selection tests passed 35 cases with 0 errors/failures and
  3 ignored. The synthetic mapping includes a CP850 non-ASCII person name.
  Windows and Linux product and test projects rebuilt against these sources.
  At that stage, the configured legacy application's DataModule lifecycle and
  form bindings, direct-reader-helper removal, independent protected-row
  oracles and full tenant/path lifecycle remained outstanding; a bounded
  configured-startup smoke is recorded below. This does not change write,
  import or recovery gates.
- A fresh full FPCUnit run after the AW52-0040 selection tests passed on
  Windows (767 tests, 0 errors/failures, 14 ignored) and Linux GTK2 (772 tests,
  0 errors/failures, 26 ignored). Both authoritative product and test projects
  rebuilt from the current source. These refreshed quality results do not
  resolve fixture-dependent provider reads or interactive lifecycle gates.
- A configured Windows legacy-UI smoke then ran against fresh session-local
  copies of `Test`, `Muster` and `Test2`, with tenant, CWD, APPDATA,
  LOCALAPPDATA and temporary paths isolated. The main window was visible and
  closed gracefully for all three. Current-source read probes opened full
  AWD/MRG/LOC/sour2 datasets: Test and Test2 had 8/6/11/11 rows; Muster had
  38/28/20/6. All three inventories and hashes were unchanged, and the
  original baselines still match their manifest. This is startup/read evidence,
  not protected-value, tenant-switch or write acceptance; see AW52-0040.

## Product and test entry points

| Area | Finding | Status and evidence |
|---|---|---|
| Product project | The product project is `..\..\..\FPC\AHNWIN52.lpi`, entry `..\..\..\FPC\AHNWIN52.lpr`; `Source\AhnWin52\AHNWIN51.lpi` is not the documented product project. The Lazarus project lists five packages (DBParadox, Printer4Lazarus, CmpSQLTable, LCL, FCL) and eight project units. | **Latest Windows and Linux product builds passed** after the main form adopted a bound `IGenealogyDataModule`; Linux used an isolated `-FU` directory. |
| Current test project | `..\..\..\FPC\AhnWin52Tests.lpi`, runner `..\AhnWin52Tests\AhnWin52Tests.lpr`. The runner registers product FPCUnit suites including read-only search, DBParadox connection/SQL parser/write-buffer contracts and a GEDCOM-dialog cancellation suite. | Historical full-suite results remain: Windows 928 tests and Linux GTK2 934 tests, with their documented optional skips. The prior 89 frame/configured-session tests remain bounded historical evidence. The Unit28 focused runner passed 23 tests; the derived-list form runner passed 6; the FOKO creation form/data runner passed 4, all with 0 errors/failures. The old Unit34/36-40 global-form tests are no longer active; their global-index/counter behavior is not claimed as migrated. The authoritative test project still cannot resolve the old `Unit20` required by `tst_AHW52_FokoDialogCancelTests`: the new FOKO form is not a drop-in replacement for those legacy tests. No current full-suite pass is claimed. |
| Build environment | Lazarus 4.8 and FPC 3.2.2 for x86_64 are installed on Windows and in WSL Ubuntu 26.04. The Linux GTK2 product build exited 0 after package links for DBParadox and CmpSQLTable were registered. The supplied HtmlViewer/FrameViewer09 checkout provides the required `HtmlView` unit. | The authoritative product and test projects rebuilt on Windows and Linux after the DBParadox alpha-write changes, configured-session constructor cleanup, shared identity/capability contract and configured-session teardown fix; Linux used isolated product units and authenticated Xvfb in private namespaces for FPCUnit. Portable, variable-based build commands and package prerequisites are recorded in `Testing.md`. No Git root, remote or CI workflow was present in the inspected `Source` workspace, so no runner is proposed. The former five Linux PDF-export skips are now exercised by the portable fpPDF routes. A local `de_DE.UTF-8` locale was generated without system installation; language-aware source-title collation remains untested because its fixture was absent. |
| Reporting boundary | The user now specifies the QuickReport-free Delphi reporting implementation as reference and fpPDF for PDF output; LazReport is not a target dependency. The authoritative `FPC\AHNWIN52.lpi` has no QuickReport package and no longer adds the legacy QuickReport shim search path. | Historical builds excluded QuickReport shims; experimental LazReport paths still exist. Neither report migration nor removal of all LazReport dependencies is established. |
| DBParadox component suite | The user-confirmed component has its own `Tests\DBParadoxTests.lpr`, covering connection, DML, family publication/locks/snapshots, readers, indexes, encoders, comparator registration, staged tables and SQL parsing. Unit outputs were isolated in the session workspace; the executable used the ignored target bin directory so fixture discovery could reach the checked-out conformance vectors. | **Latest Windows and Linux x86_64 runs:** 180 tests, 0 errors, 0 failures and 5 optional-fixture skips on each. Focused encoder (14 tests) and connection (38 tests, 3 optional-fixture skips) suites pass on both. The new comparator registry is not connected to index operations and provides no legacy comparators. Synthetic coverage does not prove production-write conformance; see [AW52-0029](Tickets/AW52-0029.md). |

## Current application workflows

| Workflow | Current implementation and evidence | Status / gap |
|---|---|---|
| Normal startup / legacy UI | A nonblank `AHNWIN52_DATA_DIRECTORY` selects the data module and legacy main form; an argument-free launch with no configured directory opens the empty preview. If initial configured-directory/table validation fails, a warning precedes that preview. `InitializeDataAccess` owns a native read-only connection/transaction and binds its datasets. | **Bounded Windows startup smoke passed** on isolated copies of Test, Muster and Test2: the configured main window was visible and closed gracefully; hashes and inventories remained unchanged. Full UI tenant switching, protected-field correctness and a complete session boundary remain open. |
| Read-only person/family browsing | The default unconfigured launch and `--read-only [directory]` run a separate preview from `AhnWin52\Services\ReadOnlyPersonSearch.pas` and its form. `TGenealogyTenantSession` opens supported `AWD.DB` and available `MRG.DB`/`sour2.DB` through the DataModule's read-only SQLDB queries; a mapper builds the in-memory tab snapshot. Tests cover name/number search, miss/reset, encoding, person/parent details, relationships, family links and navigation. The source documents CP850/locale/collation/source-resolution constraints and avoids legacy editing cursors. Old direct-reader helpers are confined to tests. | **Verified bounded DataModule-backed preview; not the normal application.** It supports selecting a tenant from a File menu. The older `--read-only <directory>` invocation remains supported. Preserve documented unsupported/ambiguous-data errors. |
| Tenant open/switch and isolation | The read-only preview asks the DataModule session to prepare a candidate and its required data before replacing the current tenant session and snapshot. On a load failure, the prior tenant label/data remain; a successful switch clears search, selection, details and navigation. The active directory is visible. | **Partial, read-only preview only.** Synthetic fixture-backed A→B→A form tests cover filtered search, related-person history, cancellation, late candidate failure and unchanged tenant inventories/bytes; the new DataModule-backed selection path passed 35 Windows and Linux tests with 3 ignored each. The picker outcome was simulated; earlier native picker smokes opened a first synthetic tenant. No recent paths are persisted. Broader permissions and legacy UI integration remain open. See [AW52-0021](Tickets/AW52-0021.md) and [AW52-0040](Tickets/AW52-0040.md). |
| Person and relationship editing | The product data module's SQL datasets and native connection remain read-only. The provider now recognizes the eight-pair family shape, but a fresh Test-copy snapshot is rejected on unsupported `intl850` index sorting; see [AW52-0029](Tickets/AW52-0029.md). | **Gated.** No tenant commit/reopen/restore round-trip succeeded. Do not enable editing until index semantics and transactional, sidecar and reopen guarantees are verified. |
| Backup / restore | The Delphi reference test matrix includes legacy backup scenarios, but this inventory did not establish a Lazarus tenant backup/recovery workflow. | **Unknown / not evidenced in current product.** Require full file-family consistency, integrity verification and recoverable restore into an existing tenant before enabling. |
| GEDCOM import/export | `Source\gedcom-import` contains a reusable-looking legacy object/parser/helper layer. `TGedComFile` has `LoadFromStream`/`WriteToStream`; `TGedComHelper.CreateNewHeader` sets `GEDC.VERS` to `5.5.1`. Separate tests exist in `Source\Test_Gen` and `FPC\fpcTestGedComFile.lpi`. The main `FPC\AHNWIN52.lpi` does not list the GEDCOM units/path; its FPCUnit runner tests a GEDCOM dialog cancellation flow, not parser conformance or tenant import/export. `AhnWin52\Unit26.pas` is a Windows-dependent reconstructed chooser, not proof of a connected portable workflow. | **Partial legacy assets; product integration and 5.5.1 conformance unknown.** Audit test fixtures and dependency portability before reuse; header version alone does not establish standards conformance. |
| Additional reference functionality | `Delphi_Ahnenwin\docs\Unit-Zuordnung.md` maps 40 reference forms; `CrossReference.md` is an IDR method index. The test matrix explicitly separates builds/resource streaming from functional comparisons. | **Reference map available; coverage incomplete.** Prioritize workflows against observed/tested evidence rather than claiming blanket parity. |

## Runtime path and writable-location audit

The scoped [AW52-0022](Tickets/AW52-0022.md) preview smoke confirmed real
installation write denial on Windows NTFS and Linux `tmpfs`, with unchanged
installation and tenant inventories/hashes. Linux completed empty startup,
native picker, synthetic search and close in one process with an isolated XDG
home. Windows completed empty startup and an explicit-tenant search in separate
processes; a genuinely isolated Windows profile is still needed for the native
picker. These results do not prove the legacy main UI's full lifecycle.

| Category | Observed behavior | Status / gap |
|---|---|---|
| Preview tenant files | `OpenTenantDirectory` normalizes the selected directory with `ExpandFileName`; the DataModule resolves required `AWD.DB` and optional `MRG.DB`/`sour2.DB` under that directory and opens SQLDB datasets through a read-only DBParadox connection. No preview write path or process-CWD mutation was found. A relative directory argument is interpreted against the launch CWD once, then stored as an absolute directory. Direct-reader helpers are confined to the test project. | **Bounded read-only behavior verified by source and preview tests.** Product startup from an unrelated CWD and non-mutating synthetic preview reads passed on both platforms; complete read-only-install and permission behavior remain unverified. |
| Legacy startup/data | `AHNWIN52_DATA_DIRECTORY` selects the legacy data-module path; without it an argument-free launch opens the preview. The data module resolves static `.DB` names within the configured directory and supplies one native read-only connection and transaction to its datasets. | **Bounded integration verified.** A Linux UID-1000 test reads an unprotected synthetic table from a mode-`0555` tenant directory with mode-`0444` tables, confirms writes are denied, and verifies no sidecars or table changes. Dynamic names, unsupported formats, Windows permission behavior and complete UI switching remain open. |
| Library configuration | The user prohibits pxlib. The product and tracked metadata probe no longer import FPC `TParadox` or configure that library. | **No product dependency.** DBParadox package registration and its own redistribution terms remain open. |
| Preferences and installation | The user designated legacy `par.cfg` read-only. `TMainFormCloseActions.WriteCaptionConfiguration` now writes the existing 51-byte caption format as `par2.cfg` in the per-user `GetAppConfigDir(False)` directory. No FPC reader or migration was found. `FokoAbbreviationsForm` reads `foko.abk` beside the executable; the Delphi path inventory identifies it as a static read-only installation resource. | **Bounded close/configuration tests passed on Windows and Linux.** A Linux test proves the caption writer uses a separate writable destination while CWD is non-writable. Full-application and Windows read-only-install behavior remain unverified. |
| Current working directory and cleanup | The close sequence no longer deletes `_q*.*`, `vorfa.txt` or `kn.txt` from the process CWD; files are intentionally retained. The unused hidden file-list controls with `C:\lazarus` directories were removed. No `SetCurrentDir` use was found in the application-owned Pascal sources searched. | **Bounded preservation and frame-streaming tests passed on Windows and Linux.** Output ownership, safe cleanup and broader arbitrary-CWD runtime behavior remain unresolved. |
| Logs/cache/temp | Apart from caption configuration, no application-owned cache/temp or active log-path setup was found in the traced product code. Vendored libraries contain generic path/log helpers, but their use by this product was not established. | **Unknown / not configured.** Do not infer third-party capability is wired into the application. |
| Backup/export | Legacy backup-related handlers are represented by reverse-engineered assembly comments in `FileRecordBackup.inc`/`datsich`, not a verified executable file-copy workflow. Unit18 stages output in an exclusively created sibling and publishes after a successful close; replacement changes file identity and does not preserve destination permissions/ACL. Unix output uses mode 0600 subject to umask; Windows inherits directory security. Cleanup is best effort. Unit16 still writes its selected destination directly. No complete tenant backup destination was established. | **Bounded Unit18 recovery tested on Windows and Linux.** Filesystem-specific rename/crash behavior, Unit16 recovery, broader permission and arbitrary-CWD behavior remain unverified. Backup/restore remains unverified. |

## Paradox driver and dependency findings

- [AW52-0029](Tickets/AW52-0029.md) characterizes current synthetic
  SQLDB commit/reopen with secondary indexes, memo/blob writes, lock handling
  and publication fault/recovery cases on Windows and Linux. One write
  transaction is restricted to one table; autoincrement writes are rejected.
  A current snapshot probe against a disposable Test copy recognizes the
  eight-pair family but rejects unsupported `intl850` sorting before mutation.
  Real-tenant fidelity, multi-table recovery and power-loss
  guarantees remain unverified, so production writes remain disabled.
- [AW52-0028](Tickets/AW52-0028.md) adds bounded read-only alpha decoding for
  exact `intl` (CP437), `intl850` (CP850), `ANSIINTL` (CP1252) and, from
  AW52-0030 evidence, `ascii` (CP437) metadata in the identified DBParadox
  component. The historical AW52-0028 component run passed 151 tests with 5
  ignored on Windows and Linux; current handoff evidence is in AW52-0029.
  Unknown/mis-cased metadata and non-ASCII field
  comparisons remain unsupported. Synthetic persistent-field checks pass
  through the actual data module; the bounded LOC sentinel and full-table read
  also pass on both platforms. Other protected row-value correctness and
  production-write safety are not established.
- The latest [AW52-0020](Tickets/AW52-0020.md) probes used the current live
  DBParadox component and actual read-only data module on Windows and Linux
  GTK2 against disposable copies of three approved dummy tenants. All 120
  copied `AWD`, `MRG`, `LOC` and `sour2` family files retained their hashes
  and inventories after testing. Full `AWD` (`intl850`), `MRG` (`intl`) and
  `sour2` (`ANSIINTL`) datasets open on both platforms. AW52-0030 now maps
  `LOC=ascii` to CP437 based on an independent U+00A2 sentinel stored as
  `$9B` despite header word 850; full 22-row SQLDB reads and the data-module
  regression pass on Windows and Linux. An original-program restore and
  export subsequently provided a limited oracle: selected printable-ASCII
  text and parent numbers matched 38 restored persons, 29 marriages and four
  sources on both platforms, including seven nonempty source memo values.
  Twenty-three non-ASCII/control text values were skipped; complete protected
  field, memo/sidecar and broader locking evidence remain open. Field-level
  follow-up found two differing Muster marriage rows, each differing only in
  `Htag`, `Hjahr` and `Hort`, plus one export marriage absent from Muster.
  Four source titles/selected fields match; the Muster copy and input backup
  each have two different additional titles, while the original restore/export
  retains only the four shared titles. Across the input backup and original
  export, 37/38 person lines, all 29 marriage lines, the adoption line, 20/22
  location lines and 4/6 source lines are byte-identical. The remaining
  person-line difference is at raw field offset 31 (possibly `Kommentar`,
  mapping unverified); the two location differences are not safely pairable.
  Inventories and hashes remained unchanged. The preview has no LOC
  dependency, and writable gates remain closed. Details and limits are in
  AW52-0020 and AW52-0030.
- A later expanded original-export comparison of the restored copy on Windows
  and Linux checked 1,852 `AWD`, 571 `MRG`, 2 adoption, 212 `LOC` and 40
  source fields with zero differences, including ten nonempty ASCII person
  comments. There were 61 skipped field comparisons and four non-ASCII
  location keys could not be matched. The comparison uses the reconstructed
  export format and is not complete validation of encoding, unexported
  fields, memo sidecars, AhnWin52 import/export or write/recovery behavior.
- A follow-up tried three `.hej` decoding candidates on both platforms.
  Assuming CP1252 for this export, all 22 location keys and every compared
  field except 27 person comments matched. For all 37 nonempty comments,
  the SQLDB blob bytes decoded as CP437 or CP850 agree with that reference;
  decoding as CP1252 agrees for only ten, as does `AsUnicodeString`.
  This historical bounded finding is not proof of a universal encoding;
  see AW52-0020 for reproducer, hashes and limitations.
- The user initially selected CP437 as the working assumption for legacy
  table memos. A later supplied dummy-tenant sample has a keyed person
  comment whose backup contains `¢` and raw memo contains `$BD`; both
  platforms decode it as CP850, not CP437. The data module now selects CP850
  for read-only memo text only; the provider default remains CP1252. Memo
  comparison/ordering with non-default codepages fail closed. Existing
  per-metadata alpha mappings, binary blobs and writable behavior are
  unchanged. The earlier comment sample did not distinguish CP437 from CP850,
  and neither proves universal per-table memo semantics. The latest fixture
  also contains a matched source memo with `$A2` sentinels in both `Publ` and
  `Bem`, decoded as `¢` under CP1252. CP850 yields those two source-field
  differences, while CP1252 instead yields 28 person-comment differences.
  The user accepts CP850 uniformly as a transitional memo-read choice because
  its repertoire more closely overlaps Windows-1252, and accepts this risk.
  CP850 lacks the euro sign. Application text remains UTF-8; a later
  UTF-8-capable storage transition is not designed. Write/recovery gates
  remain closed; see AW52-0020.
- [AW52-0030](Tickets/AW52-0030.md) investigates LOC's `ascii` sort-order
  string alongside a separate header code-page word of 850. The user's
  distinguishing U+00A2 sentinel matched CP437 byte `$9B` in the fresh LOC
  copy; `$BD` and `$A2` were absent. The read-only provider now selects CP437
  for exact `ascii` metadata and verifies the header-850 fixture on both
  platforms. Non-ASCII sorting/comparison remain unsupported; no preview LOC
  dependency or write path was added. The ticket is in Review.
- Additional isolated runs of ten existing DBParadox component tests passed
  on Windows and Linux with no skips, covering selected read-only
  lock/journal, write rejection and synthetic memo cases. An actual
  data-module SQLDB projection independently matched synthetic ASCII
  `vo.r.1900` components on both platforms without changing the two fixture
  files. These selected cases do not prove protected memo/sidecar reads,
  compatibility for other protected tables or full recovery; non-ASCII
  ordering and comparison remain unsupported.
- The data module declares `Table20` as `FOKO.DBF`, used by the FOKO report
  workflow, whereas the identified DBParadox source explicitly restricts
  table extensions to `.DB`. This is a source-level format mismatch, not a
  tested real-file result; [AW52-0026](Tickets/AW52-0026.md) tracks a
  separate read-only DBF boundary.
- A focused FPC 3.2.2 FCL-DB `TDbf` probe opened an independently specified
  two-row CP437 DBF as read-only on Windows and Linux, but `AsWideString`
  failed the expected accented name on both. Source inspection confirms
  `ftString` bytes are copied directly; the `CodePage=437` property does not
  decode those values. `TDbf` therefore requires an explicit conversion
  boundary; using it without CP437 decoding is not accepted.
- Read-only `TDbf` also opened a copied reference `FOKO.DBF` and its flagged
  `FOKO.MDX` on both platforms without changing either file. This fixture has
  14 fields but zero rows, so it supplies no production text oracle. Missing,
  malformed and inaccessible-file probes produced explicit failures. The
  FOKO report now uses a separate `TDbf`-to-`TBufDataset` snapshot, validates
  the CP437 language ID and 14 character fields, and converts CP437 values
  with the existing `CP437ToUTF8` helper. Only Unit21's report-preview getter
  uses it; the editable grid remains bound to its original dataset.
- A focused five-test FPCUnit suite passed on Windows and Linux. It verifies
  CP437 names/places, textual dates, schema/code-page rejection, read-only
  behavior, unchanged synthetic DBF bytes and no created sidecars. It does
  not establish real-row text compatibility because the reference DBF is
  empty. The adapter also opened that reference DBF as an empty read-only
  `Table20` snapshot on Windows and Linux; the existing DBF and MDX SHA-256
  hashes remained unchanged. The authoritative Windows product and test
  projects built, and the test project compiled the new adapter and Unit21
  integration from source. The obsolete
  `Source\AhnWin52\AHNWIN51.lpi` selected a stale DBParadox unit during an
  earlier build attempt and is not the authoritative target; see
  [AW52-0026](Tickets/AW52-0026.md).
- Product and test LPIs declare the registered `DBParadox` package; the
  previously incorrect relative source path was removed. The user confirmed
  the checkout is `C:\Projekte\Delphi\Components\Source\DBParadox`. Clean
  environments still need reproducible package registration and licensing.
- The resolved source includes `DBParadoxConnection`, SQLDB DML execution and
  family journal/lock/snapshot/publisher and primary/secondary-family modules.
  `DBParadoxFamilyLock` has Windows and Unix code branches. These facts show
  implementation assets exist in that external checkout; they do **not** prove
  the Lazarus application uses all those paths, Linux builds, package
  redistribution rights or production-safe behavior.
- The previously run component suite verifies bounded synthetic SQLDB reads and
  transaction-scoped DML plus staged file-family publication. Publisher tests
  exercise injected failures, compensation, journals, repeated recovery and
  process termination at publication boundaries; primary and secondary
  family adapters are validated with synthetic templates. This extends older
  builder-only notes, which predate the inspected current checkout.
- A bounded alpha-write path is now covered with synthetic disposable tables:
  the SQLDB test writes U+00FC through an `intl850` field, checks byte `$81`
  in the table and reads the Unicode value back. Encoder tests also cover
  CP437, CP850 and CP1252 and reject an unrepresentable character instead of
  silently replacing it. The encoder and connection suites passed 14 and 38
  tests on Windows and Linux; the connection suite has three optional-fixture
  skips. After updating the bounded family/index cases for the expanded
  encoding boundary, the full 180-test component suite passed on Windows and
  Linux with zero errors, zero failures and five optional-fixture skips. The
  product data module remains read-only; this provider test does not enable
  application writes or establish tenant-level interoperability.
- The previously tested driver rejected writes spanning multiple tables in
  one SQLDB transaction, commit/rollback-retaining, and memo/blob operations.
  The current independently changing component needs fresh verification.
- `GenealogyDataModule.pas` now uses `TSQLTable` for `Table17`/`Table18` and
  supplies its SQLDB datasets with one tenant-scoped native connection and
  transaction. `TSQLTable.TableName` generates SQL rather than resolving a
  physical path; the connection roots table access in the selected directory.
  The connection and datasets are read-only. Do not claim that provider DML
  or family publication powers application writes.
- The inspected DBParadox source directory did not expose a package manifest or
  license/readme file at its top level. **License and dependency
  redistribution terms remain unknown** and need confirmation from the owner
  or authoritative project metadata.
- `DevOps\AhnWin-Next-Reconstruction-Slices.md` records earlier limitations
  for Paradox writing/integration. The current external checkout now has
  synthetic SQLDB DML/family publication and recovery implementation/tests;
  reconcile the older record with this source. Complete app workflows and reference
  interoperability remain open, so this is not evidence to enable production
  writes.

### Earlier dummy-tenant provider probes

These observations precede the new connection-level read-only mode.

- The user confirmed the `AHNENWIN Test`, `AHNENWIN_Muster` and
  `AHNENWIN_Test2` directories under `C:\ProgramData` contain backed-up dummy
  data. Two were copied into the session workspace: 28 table families and
  156 files per copy, verified against the originals with SHA-256. No
  password or record values were collected.
- A temporary harness manually assigned a `TDBParadoxConnection` and
  `TSQLTransaction` to three of the actual data module's `TSQLTable` components
  with `ReadOnly=True`. On Windows and WSL/Linux (GTK2, copies on the Windows
  filesystem), `Table37` read the unprotected `ndh.db`: one and two rows
  respectively in the two different tenants. Protected `AWD.DB` failed with
  `EDBParadoxFileReadError`; `FOKO.DBF` failed as an unsupported extension.
  This is a harness result, not integrated application wiring.
- In each copy, 23 of 27 `.DB` tables had nonzero encryption markers as
  interpreted by the reader. Direct SELECTs on protected `AWD.DB`, `MRG.DB`,
  `LOC.db` and `NUMRES.DB` were rejected. Unprotected `occ.db`, `lfbh.db`
  and `ahntab.DB` failed on unsupported Paradox autoincrement type 22.
- The SELECT probes created eight zero-byte `.dbparadox.lock` files per copy,
  including for rejected protected tables. All 156 copied family files still
  matched their originals. Source inspection shows that SELECT also invokes
  `RecoverWhileLocked`; no pending journal was present in these probes, so
  recovery mutation was not observed.
- A separate Linux probe used a fresh family copy in a mode-`0555` temporary
  directory as UID 1000. Reading the unprotected table failed with
  `EDBParadoxFamilyLockError`/permission denied; no family file changed and
  no lock file was created. Therefore `TSQLTable.ReadOnly` does not provide
  the required non-mutating or non-writable-tenant behavior.
- The user's password is not needed in chat or automated tests. These earlier
  probes did not implement credential setup or protected-table support; see
  the later evidence below and [AW52-0019](Tickets/AW52-0019.md).
- The existing masked legacy password dialog now clears its edit control on
  confirmation, cancellation/hide and failed session calls. Ten synthetic
  FPCUnit cases passed on Windows and Linux GTK2, including modal OK and
  Cancel. This dialog is not wired to the provider, its earlier session
  operations are not rolled back on cancel, and clearing a control does not
  guarantee all managed-string or OS memory copies are erased.

### Integrated native read-only evidence

- The user explicitly prohibits pxlib. The normal data module, its graphics
  test double, project search paths and tracked metadata probe no longer
  depend on FPC's `TParadox`/pxlib. Windows and Linux product binaries
  contained no `pxlib` strings in the checked builds.
- Explicit `AHNWIN52 --set-passwd` setup stores a confirmed masked password in
  the current user's Windows Credential Manager under the supplied backup
  tool's target, with the same UTF-16LE blob. On Linux it uses Secret Service
  with schema `org.ahnwin52.Credentials` and a `target` attribute. Both
  reject a password argument and have no plaintext-file fallback. Linux
  requires an encrypted persistent keyring; backend configuration cannot be
  independently verified by the application. Consumption of this stored
  credential by DBParadox is not established and password handling belongs
  to the component. The backup cipher is attributed to GPL-2.0 pxlib. The
  user approved source reuse without a pxlib runtime dependency; the
  component contains a Pascal cipher, but provenance and licensing are not
  established. An earlier reader used the file's encryption value without
  validating a password.
- Windows tests used a separate random Credential Manager target and verified
  the native blob format, round trip and deletion. Linux tests used a private,
  encrypted temporary keyring, verified retrieval through an independent Secret
  Service client and after daemon restart, checked that the keyring file did
  not contain the synthetic value as plaintext, and checked explicit failure
  when the service was absent. The actual user credential was never accessed.
- `TDBParadoxConnection.ReadOnlyAccess` rejects DML and mode changes while
  connected. It takes a shared read-only lock if a family sidecar already
  exists, creates no sidecar, does not recover journals, rejects pending
  journals and coordinated writers, and checks for a lock appearing during
  a read when none existed. External non-DBParadox writers do not honor this
  protocol and must be stopped; their concurrent activity cannot be detected
  or made safe by this mode.
- A session-local runner initialized the actual data module and read `ndh.db`
  from two sets of three verified dummy-table copies on Windows and Linux.
  The sets returned two and one rows respectively; protected `AWD.DB` and
  DBF were rejected explicitly. No row contents were recorded. SHA-256
  checks and inventories confirmed that the copied files and checked
  original files were unchanged.
- On the Linux permission-enforcing temporary filesystem as UID 1000, the
  integrated module also read the copied unprotected table in a mode-`0555`
  directory with mode-`0444` files. Its three file hashes and inventory
  remained unchanged. This does not establish safety with non-cooperating
  external writers or complete tenant-level snapshot consistency.
- The earlier data-module integration suite passed 6 tests on Windows and 7 on Linux,
  including tenant isolation, the then-present encrypted-table rejection,
  Unicode/spaced paths, a persistent autoincrement field, an unrelated working
  directory and Linux ambiguous case rejection. Projected autoincrement fields
  in copies of `occ.db`, `lfbh.db` and `ahntab.DB` were also read on both
  platforms; all six copies and originals retained their hashes and no
  sidecars appeared. Autoincrement table writes remain gated. The legacy
  graphic-form suite passed 17 tests on Windows. Comprehensive protected
  reads, DBF, memo and complete encoding coverage remain open.

## Delphi/IDR reference traceability

| Reference evidence | What it establishes | What it does not establish |
|---|---|---|
| User-provided `D:\copy\Pictures\Screenshots\AhnenWin51_main_org.PNG` screenshot | Visual reference for the original AhnenWin 5.1 main window: German menu/tab layout, person fields and family grids. | A screenshot is appearance evidence only; it does not establish behavior, data correctness, tenant lifecycle or pixel-perfect requirements. Keep it as a visual comparator for future main-window work. |
| `Delphi_Ahnenwin\docs\Referenz-Testmatrix.md` | A1/A2 document fresh Delphi build and DUnit/Golden test status at the stated run; other rows distinguish manual scenarios, open comparisons and write cases. M3/M4 are explicitly not executed as write scenarios in the inspected sections. | It is not a Lazarus test result, does not certify tenant isolation or Linux, and does not authorize production probes. |
| `Delphi_Ahnenwin\docs\CrossReference.md` | Address-based IDR method reconstruction map; evidence of reconstructed methods in that Delphi project. | Method bodies reconstructed from listings are not themselves a tested workflow or a Lazarus implementation. |
| `Delphi_Ahnenwin\docs\Unit-Zuordnung.md` | Roles and lifecycle for reference forms; identifies Unit3 as GEDCOM import/export and Unit1 as main person/family UI; records uncertain report roles. | Not a feature-by-feature Lazarus coverage map. |
| `Projects_AhnenWin\AHNWIN51.dpr` | Secondary IDR startup sequence and creation ordering. | Decompiled control flow is not independent confirmation of user-visible expected behavior. |

## Test evidence and limitations

- The latest full-suite run before the tenant-session contract changes
  passed on Windows (**928 tests, 0 errors, 0 failures, 1 ignored**) and Linux
  GTK2 (**934 tests, 0 errors, 0 failures, 4 ignored**). After the cleanup and
  contract integration, both product and test projects rebuilt and the full
  `TTestAHW52ReadOnlyPersonSearch` suite passed 66 tests on both platforms, with
  0 errors/failures and 4 fixture/locale skips each.
  The ignored cases are the optional synthetic Paradox fixture and, on Linux,
  three private test-only Secret Service/D-Bus cases. Linux used the isolated
  Lazarus profile, a session-local SQLite runtime alias, an isolated mount
  namespace and authenticated Xvfb; the system installation was not changed.
  The former five Linux PDF-export skips were resolved by AW52-0025.
- Latest isolated direct FPC product builds passed on Windows and Linux
  against the same unmodified provider snapshot, with 37 warnings and 13 notes
  on each. They do not compile the separate FOKO workflow; its focused runner
  does. All 20 snapshot files still matched the live provider after the builds.
  An earlier Windows FPCUnit   project passed **714 tests, 0 errors,
  0 failures, 13 ignored**. No Lazarus package rebuild is implied for the
  direct builds. The snapshot's
  `DBParadoxConnection.pas` SHA-256 is
  `111E164498626C69CA3DE706CADCA30F0CB253CDAD287BA40EE3669379185A8E`;
  the SHA-256 of the session's sorted 20-file source manifest is
  `82DF96702587C3CED4B70EB5A0472E1CE1D829C42509F18DCE5BF063BE916203`.
- The latest isolated data-module suite passed 6 Windows and 8 Linux tests,
  including a synthetic encrypted read with unchanged table bytes and no
  lock sidecar. Eight focused close/configuration tests passed on Windows
  and nine on Linux, including a non-writable working-directory case. These are bounded results, not full-tenant or UI validation.
- After removing the unused developer-path file browsers from the edit frame,
  the focused frame suite passed 16 tests on each platform and the full
  Windows suite passed 714 tests, 0 errors, 0 failures and 13 ignored before
  the later Unit18 export fix. The
  Linux test runner used a session-local SQLite runtime link. On WSL, package links
  for CmpSQLTable and DBParadox were registered in an isolated Lazarus profile;
  a fresh Linux GTK2 product build passed using a temporary project copy with
  an isolated unit-output directory. The regular shared output contains a
  stale duplicate `DBParadoxFileReader.ppu` (source unavailable there and RTL
  checksum mismatch); it was not modified. The latest full Linux FPCUnit
  project had passed with 748 tests and 25 ignored at that point. Portable
  PDF output is covered by AW52-0025; its raster/searchability and font
  limitations are documented in that ticket.
- Unit18 save-dialog, export and save-button suites passed 25 Windows tests,
  including simulated iteration/write and publication failures, successful
  replacement and direct-writer byte compatibility in a spaced Unicode
  directory. An isolated Linux workflow probe also passed iteration/write and
  publication failures, abandoned staging, replacement, byte and mode checks;
  it did not compile the Windows-only form. Network filesystem semantics and
  power-loss durability were not tested.
- Earlier Windows product build after the portability edits: **exit 0**,
  x86_64-win64, Lazarus 4.8 / FPC 3.2.2; 19 warnings, 724 hints, 18 notes.
- Earlier Windows product and test builds exited 0. The full FPCUnit run
  reported **711 tests, 0 errors, 0 failures, 13 ignored**. The ignored
  cases do not verify fixture-backed provider behavior or BDE compatibility.
- Earlier WSL Linux GTK2 product build: **exit 0**, Lazarus 4.8 / FPC 3.2.2,
  109,922 lines compiled; 4 warnings, 241 hints, 1 note.
- Earlier Linux builds initially failed at Windows-specific PDF units. The
  portable PDF blocker is now resolved in
  [AW52-0025](Tickets/AW52-0025.md): `FpPdfReportWriter` bridges arbitrary
  canvas pages through raster images, and Unit15 uses LazReport's native
  fpPDF filter. The Unit15 page-header/detail-band boundary was corrected and
  synthetic row content now appears in prepared output. Windows focused
  writer/Unit15/FOKO suites passed 6/27/17 tests with no Windows ignores; Linux
  passed the same counts with one Unit15 and two Unit23 Windows-only form
  ignores. A new synthetic regression verifies that distinct prepared FOKO
  pages render differently. The full suites at that verification point passed
  748 Windows tests
  (13 ignored) and 748 Linux tests (25 ignored), with no errors or failures and
  no remaining PDF-export skips. Independent `pypdf` inspection verified all
  five metadata fields, generic/FOKO page geometry and nonblank embedded
  images. Multi-page Unit15 output contains the initial two rows and all 98
  distinct appended identifiers (`P003`–`P100`) across two pages; FOKO's two
  page images match their corresponding rendered pages and are distinct.
  The generic output remains raster-only and its
  font appearance depends on LCL rendering; at that time Unit15's EMF canvas
  route was unsupported on Unix. AW52-0031 subsequently replaced this route
  on both platforms with the shared prepared-view renderer and verified
  synthetic canvas content and clipping; the product does not yet integrate
  either report builder. The unused legacy GDI writer is not verified on Linux.
- An earlier session-local runner containing only the existing
  `TTestAHW52ReadOnlyPersonSearch` suite built and ran under WSL GTK2/X11
  with a locally generated `de_DE.UTF-8` locale: **16 tests, 0 errors,
  0 failures, 2 ignored**. The ignored tests require synthetic BDE fixtures;
  they cover actual Paradox file reads and source collation. The other tests
  include form-level invalid-switch retention but do not prove interactive
  application startup, successful tenant switching or permission handling.
- The focused `TTestAHW52ReadOnlyPersonSearch` suite now has **25 tests,
  0 errors, 0 failures, 2 ignored** on both platforms. It covers initial
  selection, cancellation and search using a synthetic spaced/Unicode path,
  a failed switch retaining the current result, valid and invalid source key
  schemas, given-name-only search and filtered result navigation, navigation
  across a bounded neighboring-person overview, and alphanumeric legacy date
  components. A Windows product GUI smoke verified the given-name search with
  synthetic data. The optional source-collation and external-fixture reads
  remain unverified.
- Product GUI smoke tests used an unrelated CWD and synthetic tenant files.
  Windows and Linux GTK2 verified native picker cancellation, selecting and
  searching a tenant in a spaced Unicode path, an empty window, explicit
  preview arguments, configured validation-error recovery and graceful close.
  Linux used an isolated Xvfb display. Neither platform changed the synthetic
  table or made sidecars.
- WSL's globally installed locales remain `C`, `C.utf8` and `POSIX`; the
  temporary locale was generated from installed locale source with
  `localedef --no-archive` and used via `LOCPATH`, without system changes.
- The earlier baseline runs used synthetic fixtures and verified copies of
  user-authorized dummy tables. The later user-supplied sample-tenant check
  above was read-only and did not log records.
- The DBParadox component suite used synthetic temporary fixtures and an
  explicitly configured conformance vector. Five BDE-dependent cases were
  ignored on each platform.
- The full Linux test suite is verified as a build/run, but Linux PDF
  rendering, source-title collation with fixtures, dependency redistribution,
  normal-application tenant switch,
  complete Paradox provider conformance and application-level
  backup/restore/import/export remain unverified.

## Relationship frame MVVM slice

The configured `Ehen u.a.` frame receives an injected
`IAHW52RelationshipsViewModel`. The legacy controls are visible, and a
row click selects a relationship by `MRG.Numr` without changing the person.
The read cursor is closed on refresh and reopened for available rows. An
editable detail buffer saves existing relationships through the data module
and a separate transaction, updating or creating the reciprocal MRG row.
The primary connection remains read-only and read-only files remain viewable.

An isolated Windows runner built from the test-project configuration passed
the selection suite (77 cases, four ignored: three absent optional fixtures
and a Unix-only case), 17 marriage-adapter cases, five ViewModel cases, two
frame cases and eleven resize cases. Synthetic fixtures cover selected-field
edits, reciprocal saves, stale and ambiguous records, write failures and
read-only files; source registration, index comparison, memo preservation and
partial-commit reporting; and a SQLite trigger tests second-update rollback.
The source registry and relationship are separate transactions. These results
do not prove visual parity, Linux behavior or 5.1a interoperability.
See [AW52-0035](Tickets/AW52-0035.md).

## Next evidence gates

1. Make the confirmed DBParadox checkout at
   `C:\Projekte\Delphi\Components\Source\DBParadox` reproducible from the
   project or an explicitly documented dependency checkout; identify version
   and license.
2. Extend the bounded native data-module wiring to protected tables, required
   field types and an explicit normal-UI tenant lifecycle without pxlib.
3. Verify required reader, deleted-row and publisher/recovery behavior using
   synthetic or user-authorized disposable fixtures; never use production
   files. BDE comparison is not required.
4. The bounded CP437/CP850/CP1252 alpha DML path now has synthetic encode,
   write-byte and read-back coverage. Continue through complete family
   publication and demonstrate application-level commit/reopen and 5.1a
   interoperability before enabling product writes.
5. Portable generic-canvas and actual-report PDF paths are complete in
   AW52-0025, with metadata, custom sizes, publication failures and Linux
   export coverage validated. Run source-title cases with approved synthetic
   fixtures and a language-aware UTF-8 locale. Separately exercise interactive
   GUI runtime on a supported desktop session.
6. Extend the read-only preview lifecycle into the normal application after
   protected data is supported. Exercise GUI switching, cancellation, inaccessible paths,
   Unicode/spaced paths and repeated switches on each supported OS.
7. Map exact Delphi workflows to current Lazarus units and tests, including
   backup/restore and GEDCOM 5.5.1.
8. Keep new writes/restore/import blocked until end-to-end provider transaction
   and recovery behavior is verified.
