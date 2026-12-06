# AhnWin52 Baseline and Traceability Matrix

**Inventory date:** 2026-12-06; Linux test update: 2026-12-07  
**Scope:** Repository/source inspection, fresh Windows builds/tests and a
Linux product build. No live genealogy tenant was opened or modified.
“Verified” below describes the exact bounded evidence, not general feature
parity.

## Product and test entry points

| Area | Finding | Status and evidence |
|---|---|---|
| Product project | The product project is `..\..\..\FPC\AHNWIN52.lpi`, entry `..\..\..\FPC\AHNWIN52.lpr`; `Source\AhnWin52\AHNWIN51.lpi` is not the documented product project. The Lazarus project lists five packages (DBParadox, Printer4Lazarus, CmpSQLTable, LCL, FCL) and eight project units. | **Verified by inspection.** Current Windows x86_64 product build passed with Lazarus 4.8 / FPC 3.2.2; 19 compiler warnings, 724 hints, 18 notes. Linux GTK2 product compilation also passed. This proves buildability only in the two configured environments. |
| Current test project | `..\..\..\FPC\AhnWin52Tests.lpi`, runner `..\AhnWin52Tests\AhnWin52Tests.lpr`. The runner registers product FPCUnit suites including read-only search, DBParadox connection/SQL parser/write-buffer contracts and a GEDCOM-dialog cancellation suite. | **Verified by inspection and fresh Windows run.** Current test project build passed (483 warnings, 1,715 hints, 120 notes); runner reported 697 tests, 0 errors, 0 failures, 13 ignored. Fixture environment variables were explicitly empty, so optional Paradox integration cases were not pointed at any external data. |
| Build environment | Lazarus 4.8 and FPC 3.2.2 for x86_64 are installed on Windows and in WSL Ubuntu 26.04. The Linux GTK2 product build exited 0 after package links for DBParadox and CmpSQLTable were registered. The user supplied `C:\Projekte\Lazarus\Package-Repo\packages\HtmlViewer\package\FrameViewer09.lpk`, containing the required `HtmlView` unit. | **Windows product/test and Linux product compile verified.** An isolated Linux Lazarus profile and copy of HtmlViewer resolved and compiled the package; the full test build then failed in Windows-only PDF code. An isolated runner of the existing read-only preview suite passed on Linux: 16 tests, 0 errors, 0 failures, 2 fixture-dependent tests ignored. A local `de_DE.UTF-8` locale was generated without system installation; language-aware source-title collation remains untested because its fixture was absent. |
| DBParadox component suite | The user-confirmed component has its own `Tests\DBParadoxTests.lpi`/`.lpr`, covering its connection, DML, family publication/locks/snapshots, readers, primary/secondary indexes, encoders, staged tables and SQL parser. Built and ran a disposable copy so the pre-existing external test executable was not overwritten. | **Fresh Windows x86_64 component run passed:** FPC 3.2.2; build exited 0 (27 warnings, 88 hints); 119 tests, 0 errors, 0 failures, 5 ignored. All `DBPARADOX_*` environment variables were removed; fixtures were generated under the isolated temp copy. The five skips require BDE fixture/template directories. This is component-level synthetic evidence, not proof of AhnWin52 integration or Linux conformance. |

## Current application workflows

| Workflow | Current implementation and evidence | Status / gap |
|---|---|---|
| Normal startup / legacy UI | `AhnWin52\AhnWin52Application.pas` creates `TGenealogyDataModule` and legacy main form. `GenealogyDataModule.InitializeDataAccess` uses `AHNWIN52_DATA_DIRECTORY`, falling back to the executable directory; it checks required interim Paradox `Table17`/`Table18` files and optionally uses `AHNWIN52_PXLIBRARY`. | **Partial.** The legacy main form still has no tenant-selection menu or general tenant-session boundary. Do not assume all tables follow the same path/provider setup. |
| Read-only person/family browsing | `--read-only [directory]` runs a separate preview from `AhnWin52\Services\ReadOnlyPersonSearch.pas` and its form. It reads supported `AWD.DB`, optional `MRG.DB` and `sour2.DB` into an in-memory snapshot; tests cover name/number search, miss/reset, encoding, person/parent details, relationships, family links and navigation. The source documents CP850/locale/collation/source-resolution constraints and avoids legacy editing cursors. | **Verified bounded preview; not the normal application.** It now supports opening/switching directories from a File menu and may start without an active tenant. The older `--read-only <directory>` invocation remains supported. Preserve documented unsupported/ambiguous-data errors. |
| Tenant open/switch and isolation | The read-only preview loads and validates the candidate directory (including optional relationship/source data) before replacing the current in-memory search state. On a load failure, the prior tenant label/data remain; a successful switch clears search, selection, details and navigation. The active directory is visible. | **Partial, read-only preview only.** No recent paths are persisted and the legacy normal startup/data module has not been moved to this lifecycle. The Linux form-level test for failed switch retention passed; fixture-backed successful switching, interactive GUI workflows and broader read-only permission cases remain unverified. |
| Person and relationship editing | Normal app starts legacy data-bound UI; `GenealogyDataModule` exposes a mixture of `TSQLTable` and interim `TParadox` tables. Existing provider abstractions and write-buffer contract tests do not establish end-to-end UI write safety. | **Partial / gated.** Current wiring, transactional guarantees, sidecars and reopen correctness must be traced and verified before enabling new writes. |
| Backup / restore | The Delphi reference test matrix includes legacy backup scenarios, but this inventory did not establish a Lazarus tenant backup/recovery workflow. | **Unknown / not evidenced in current product.** Require full file-family consistency, integrity verification and recoverable restore into an existing tenant before enabling. |
| GEDCOM import/export | `Source\gedcom-import` contains a reusable-looking legacy object/parser/helper layer. `TGedComFile` has `LoadFromStream`/`WriteToStream`; `TGedComHelper.CreateNewHeader` sets `GEDC.VERS` to `5.5.1`. Separate tests exist in `Source\Test_Gen` and `FPC\fpcTestGedComFile.lpi`. The main `FPC\AHNWIN52.lpi` does not list the GEDCOM units/path; its FPCUnit runner tests a GEDCOM dialog cancellation flow, not parser conformance or tenant import/export. `AhnWin52\Unit26.pas` is a Windows-dependent reconstructed chooser, not proof of a connected portable workflow. | **Partial legacy assets; product integration and 5.5.1 conformance unknown.** Audit test fixtures and dependency portability before reuse; header version alone does not establish standards conformance. |
| Additional reference functionality | `Delphi_Ahnenwin\docs\Unit-Zuordnung.md` maps 40 reference forms; `CrossReference.md` is an IDR method index. The test matrix explicitly separates builds/resource streaming from functional comparisons. | **Reference map available; coverage incomplete.** Prioritize workflows against observed/tested evidence rather than claiming blanket parity. |

## Paradox driver and dependency findings

- The product LPI declares package `DBParadox` and a relative source search path
  `..\..\..\Components\Source\DBParadox`. From the project file's location this
  resolves to
  `C:\Projekte\Lazarus\Public_Genealogy\Components\Source\DBParadox`, which is
  absent. The user confirmed the intended component checkout is
  `C:\Projekte\Delphi\Components\Source\DBParadox`.
- The fresh local Lazarus build resolved DBParadox source from that confirmed
  location through this machine's Lazarus configuration/package registration.
  The tests project's source paths contain the same project-relative path
  mismatch. The dependency is present on the user's machine, but a clean
  checkout/build environment still needs an explicit, reproducible way to
  resolve the intended path rather than relying on an implicit registration.
- The resolved source includes `DBParadoxConnection`, SQLDB DML execution and
  family journal/lock/snapshot/publisher and primary/secondary-family modules.
  `DBParadoxFamilyLock` has Windows and Unix code branches. These facts show
  implementation assets exist in that external checkout; they do **not** prove
  the Lazarus application uses all those paths, Linux builds, package
  redistribution rights or production-safe behavior.
- The current component suite verifies bounded synthetic SQLDB reads and
  transaction-scoped DML plus staged file-family publication. Publisher tests
  exercise injected failures, compensation, journals, repeated recovery and
  process termination at publication boundaries; primary and secondary
  family adapters are validated with synthetic templates. This extends older
  builder-only notes, which predate the inspected current checkout.
- The driver explicitly rejects writes spanning multiple tables in one SQLDB
  transaction, commit/rollback-retaining, and memo/blob operations. Some
  record forms are rejected explicitly. These are provider limits, not silent
  success cases.
- `GenealogyDataModule.pas` uses `TParadox` for interim `Table17`/`Table18`
  under FPC and `TSQLTable` for many other tables; it also imports
  `Cmp_SQLTable`. No direct `TDBParadoxConnection` reference was found in the
  inspected AhnWin52 Pascal source. Trace the actual registered `TSQLTable`
  connection and the `Cmp_SQLTable` source/package before asserting that the
  tested SQLDB DML and family publisher power application writes.
- The inspected DBParadox source directory did not expose a package manifest or
  license/readme file at its top level. **License and dependency
  redistribution terms remain unknown** and need confirmation from the owner
  or authoritative project metadata.
- `DevOps\AhnWin-Next-Reconstruction-Slices.md` records earlier limitations
  for Paradox writing/integration. The current external checkout now has
  synthetic SQLDB DML/family publication and recovery implementation/tests;
  reconcile the older record with this source. App wiring and reference
  interoperability remain open, so this is not evidence to enable production
  writes.

## Delphi/IDR reference traceability

| Reference evidence | What it establishes | What it does not establish |
|---|---|---|
| User-provided `D:\copy\Pictures\Screenshots\AhnenWin51_main_org.PNG` screenshot | Visual reference for the original AhnenWin 5.1 main window: German menu/tab layout, person fields and family grids. | A screenshot is appearance evidence only; it does not establish behavior, data correctness, tenant lifecycle or pixel-perfect requirements. Keep it as a visual comparator for future main-window work. |
| `Delphi_Ahnenwin\docs\Referenz-Testmatrix.md` | A1/A2 document fresh Delphi build and DUnit/Golden test status at the stated run; other rows distinguish manual scenarios, open comparisons and write cases. M3/M4 are explicitly not executed as write scenarios in the inspected sections. | It is not a Lazarus test result, does not certify tenant isolation or Linux, and does not authorize production probes. |
| `Delphi_Ahnenwin\docs\CrossReference.md` | Address-based IDR method reconstruction map; evidence of reconstructed methods in that Delphi project. | Method bodies reconstructed from listings are not themselves a tested workflow or a Lazarus implementation. |
| `Delphi_Ahnenwin\docs\Unit-Zuordnung.md` | Roles and lifecycle for reference forms; identifies Unit3 as GEDCOM import/export and Unit1 as main person/family UI; records uncertain report roles. | Not a feature-by-feature Lazarus coverage map. |
| `Projects_AhnenWin\AHNWIN51.dpr` | Secondary IDR startup sequence and creation ordering. | Decompiled control flow is not independent confirmation of user-visible expected behavior. |

## Test evidence and limitations

- Fresh Windows product build after the portability edits: **exit 0**,
  x86_64-win64, Lazarus 4.8 / FPC 3.2.2; 19 warnings, 724 hints, 18 notes.
- Latest Windows product build command exited 0 (Lazarus reported the product
  was up to date). Fresh Windows test project build: **exit 0**, 483 warnings,
  1,715 hints, 120 notes. FPCUnit freshly reported **697 tests, 0 errors,
  0 failures, 13 ignored**.
  Optional fixture variables were cleared; the ignored cases do not verify
  native provider behavior or BDE compatibility.
- Latest WSL Linux GTK2 product build: **exit 0**, Lazarus 4.8 / FPC 3.2.2,
  354,548 lines compiled; 19 warnings, 724 hints, 18 notes.
- On 2026-12-07, an isolated Linux profile linked a copy of the user-supplied
  HtmlViewer 11.8 package. The full test build compiled `HtmlView` and
  `Unit10`, then exited 2 on `ReportPdfFilePublisher.pas`: `Can't find unit
  Windows`. A temporary portability probe also reached
  `MormotPdfReportWriter.pas`, where `TPdfDocumentGdi` is unavailable because
  the mORMot PDF unit is Windows-only. The probe was reverted; neither
  portability fix nor full Linux FPCUnit success is claimed.
- On 2026-12-07, a session-local runner containing only the existing
  `TTestAHW52ReadOnlyPersonSearch` suite built and ran under WSL GTK2/X11
  with a locally generated `de_DE.UTF-8` locale: **16 tests, 0 errors,
  0 failures, 2 ignored**. The ignored tests require synthetic BDE fixtures;
  they cover actual Paradox file reads and source collation. The other tests
  include form-level invalid-switch retention but do not prove interactive
  application startup, successful tenant switching or permission handling.
- WSL's globally installed locales remain `C`, `C.utf8` and `POSIX`; the
  temporary locale was generated from installed locale source with
  `localedef --no-archive` and used via `LOCPATH`, without system changes.
- No production or genealogy data was opened; no tenant fixture was generated
  or mutated.
- The separate DBParadox component suite was run only from an isolated copy
  with synthetic temporary fixtures. All optional `DBPARADOX_*` inputs were
  cleared, so no external or BDE fixture was consumed.
- No full Linux test run or interactive application GUI runtime, clean Lazarus
  profile, dependency redistribution
  review, BDE-authored fixture comparison, normal-application tenant switch,
  complete Paradox provider conformance or application-level
  backup/restore/import/export was verified.

## Next evidence gates

1. Make the confirmed DBParadox checkout at
   `C:\Projekte\Delphi\Components\Source\DBParadox` reproducible from the
   project or an explicitly documented dependency checkout; identify version
   and license.
2. Trace the product's actual `TSQLTable`/`TParadox` connection wiring and
   reconcile the existing DevOps writer notes with current provider source.
3. Configure and run the skipped BDE-authored reader/deleted-row and
   publisher/recovery comparison cases using explicitly approved disposable
   fixtures; never use production files.
4. Trace `Cmp_SQLTable`/`TSQLTable` registration into
   `TDBParadoxConnection`/family publication and demonstrate application-level
   commit/reopen before enabling writes.
5. Resolve Windows-specific PDF publication and mORMot GDI rendering in the
   Linux test dependency graph without silently skipping supported behavior;
   then run full Linux FPCUnit. Run source-title cases with approved synthetic
   fixtures and a language-aware UTF-8 collation locale. Separately exercise
   interactive GUI runtime on a supported desktop session.
6. Extend the read-only preview lifecycle into the normal application only
   after path/provider dependencies and tenant-bound data-module ownership are
   established. Exercise GUI switching, cancellation, inaccessible paths,
   Unicode/spaced paths and repeated switches on each supported OS.
7. Map exact Delphi workflows to current Lazarus units and tests, including
   backup/restore and GEDCOM 5.5.1.
8. Keep new writes/restore/import blocked until end-to-end provider transaction
   and recovery behavior is verified.
