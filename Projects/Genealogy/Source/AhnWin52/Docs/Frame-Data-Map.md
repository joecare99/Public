# Main-window frame and data map

This is a bounded source investigation, not proof of Delphi parity or a
complete read contract. The reconstructed Delphi sources are a behavioral
reference; file readability and synthetic tests do not independently verify
all protected values.

## Host and safety boundary

`frmAhnenWinMain.lfm` was the legacy main form that contained the eight
visible Lazarus frames plus the hidden related-person selection frame; it was
removed in Slice 79. `Views/AHNHauptfenster.pas` (`TAHNHauptfenster`) now
builds the production main window, connects the tab lifecycle events and binds
the frames. `AhnWin52Application.pas` selects `TAHNHauptfenster` for a
configured directory and the separate preview otherwise. The preview loads its
own in-memory `TSearchPeople` snapshot; it does not bind the main form's global
data module. The legacy `speich1` adapter no longer exists.

`AHW52PersonDetailsFrame.DBComboBox7Exit` now uses an explicitly injected
`IGenealogyDataModule` for the religion field and exits without a write in its
read-only selection mode. The edit frame's checkbox-exit refresh also uses an
injected interface. Other DB edits, combos, navigators and host callbacks must
not be assumed safe merely because datasets are currently read-only.
`AHW52PersonEditFrame` still has database editing/navigation and save
callbacks. The text frame requests a save on exit when wired by the host.
The pictures frame has image click events, and the Delphi gallery can swap
and save files. Other reconstructed frame handlers include empty stubs;
streaming one is not evidence that the original behavior has been migrated.
Reuse requires explicit separation of read display, event handlers, global
data bindings and file access, followed by behavior tests.

## Backup, restore and table idle mode

Slice 82 binds the `Sicherung` menu (`Datensichern1`, `SicherungsDateieinlesen2`)
and `Datei > Ruhemodus` through the main-form ViewModel/Model chain to
`IGenealogyDataModule`. The data module writes `.hej` files through the
buffered `TSicherungsSchreiber` and restores them by replacing the
`AWD.DB`/`MRG.DB`/`adp`/`LOC.db`/`sour2`/`NUMRES.DB` table families with
DBParadox `ReplaceTableData`; open `TSQLTable`/`TSQLQuery` datasets are
temporarily closed through the ported `TLeerlaufDataSet` and restored with
their index, filter, position and edit state. The same dataset snapshot is used
by `SchliesseTabellenLeerlauf`/`OeffneTabellenLeerlauf`: after 10 minutes
without user input (or 1 minute while minimized), the configured read-only
connection is disconnected and its DBParadox table cache released; the next
LCL user-input event reconnects and reopens the datasets. Long-running main-form
operations bracket their work with `BeginneProgrammarbeit`/`BeendeProgrammarbeit`,
and the existing modal-dialog/cursor/visible-form guards prevent closing tables
while a user interaction is still pending. The `[Anzeige] TabellenLeerlauf=0`
setting in `AHNWIN51.ini` disables only the automatic timer; the manual
`Ruhemodus` entry still works. Documented differences are the DBParadox
per-table publication instead of the BDE background index-rebuild thread,
skipping empty backup sections, no cross-table compensation during restore,
LCL user-input hooks instead of VCL `Application.OnMessage`, and no
`LockWindowUpdate` call on Linux.

Legacy `.hej` files are decoded section by section (`persons`/`mrg`/`adop`/`ortv`
as CP850 or CP1252 by score, `quellv` as CP1252) so old BDE backups and current
CP1252 backups both restore without warnings. DBParadox maps undefined CP1252
bytes to C1 controls and back, encodes memo text in the table code page, and
compares/orders non-ASCII alpha values through the table-code-page bytes and
the registered sort-order comparator; unrepresentable characters contribute
their raw byte value. Empty secondary index files are accepted when the table
itself is empty.

## Reference mapping

`Delphi_Ahnenwin\Forms\Hauptfenster.dfm` and `Datenmodul.dfm` supply the
bindings; `Views\AHNHauptfenster.pas` supplies the tab-entry and navigation
logic. All listed fields are legacy references, not promises that the
preview loads them or that their values are verified.

| Tab | Delphi data and behavior | Preview coverage and gap |
|---|---|---|
| Auswahl | `DBGrid1` uses `DataSource1` → `Table1` (`AWD.DB`): number, name, given names, birth/baptism/death and other columns. Grid activation and search use host navigation. | Number, names and bounded event fields are in `TSearchPerson`; the preview uses its own list/search and related-person history. Legacy sorting and grid behavior are not established. |
| Bearbeiten | `Table1` (`AWD.DB`) person fields; parent/family grids and host editing/save handlers. | Only the subset below is in the snapshot; frame contains mutable controls and navigator. Editing is unavailable until provider, lifecycle and recovery gates pass. |
| Details | `DataSource1` → `Table1` (`AWD.DB`): number, ID, names, birth/baptism/death/burial components, occupation, residence, religion, sex, living flag and other fields. `TabSheet3Enter` fills place and source combo values from `Table1`. | Snapshot contains number, names, dates, places, occupation, residence and parent numbers, but not religion, sex, ID, sources, godparents and other details. The current text view is not a full legacy details form. |
| Ehen u.a. | `DataSource5` → `Table5` (`MRG.DB`), mastered by `Table1.Nummer`; event date/text and relationship fields. Entry invokes `wt37`–`wt39` and grid selection logic. | The frame retains the legacy controls and injects `IAHW52RelationshipsViewModel`; a click selects by `Numr` without moving the person. An editable buffer posts existing relationships through the data module, which updates both directions in a separate transaction; a read-only MRG file remains viewable. Weekday labels and date-exit warnings follow Delphi rules. Source titles are registered using the source-index comparator in a separate transaction; place/source suggestions come from the data module. Creation/deletion, place registration and full visual parity remain unfinished. See AW52-0035. |
| Geschwister | `Table1` and `Table8` (`AWD.DB`) parent links, numbers, names and year fields; `Table10` (`MRG.DB`) supports additional step-sibling paths. Grid double-click finds the person in `Table1`. | `GetFamily` uses available parent references to derive shared-parent siblings; it does not implement MRG-based step siblings or legacy grid navigation. Missing/invalid parent references and ordering are not legacy parity. |
| Text | `DataSource1` → `Table1.Kommentar` (`AWD.DB` memo/sidecar); tab heading uses person names and event years. | The configured main UI uses the ported Delphi title rule and visible-comment projection. The preview snapshot has no memo. CP850 is transitional and does not prove all real memo values or line endings. |
| Adresse | `DataSource1` → `Table1` (`AWD.DB`) fields `Adr1`, `Adr2`, `PLZ`, `Adrzus`, `Tel`, `Ema`, `Ur`; city combo uses `Ort`; tab heading uses name. | The configured main UI uses the adapted Delphi address frame and UTF-8-aware title; it and the separate preview display eight supported fields with explicit missing/unsupported states. Provider-level encoding restrictions still apply. |
| Bilder | The Delphi gallery scans `Bilder\b<person number><slot>.jpg` for `a`–`y`, loads existing images into slots 2–26 and can write swapped files. | The configured main UI loads read-only slots through a tenant-bound `IAHW52PictureGalleryRepository`; the frame/ViewModel see no storage path. The current file adapter uses anchored handles and bounded reads. Relationship charts use the same data-module adapter and pass deferred image-byte handles to the renderer; they do not construct image paths or eagerly load every portrait. Swap/save is disabled. A media-table adapter can implement the same contract; hostile/truncated JPEG handling and live tenant switching remain unproven. The separate preview has no gallery. |

The Delphi hidden related-selection tab uses `DataSource9` → `Table9`
(`AWD.DB`). The adapted 5.2 `AHNSuche` frame has a local, currently unbound
data source and does not yet implement the host's selection workflow.
These mappings do not exhaust derived controls, all lookup tables or every
handler. Investigate individual controls and side effects before reusing them.

The gallery and relationship-chart sources now share a
`CreateConfiguredPictureDataModuleAdapter` tied to the active selection,
directory and data-access generation. The chart models retain a deferred
`IAHNGrafikBild`; the renderer loads the bytes through the data-module-backed
view model and decodes them from a stream. A stale handle refuses access after
the module closes or reopens. Focused tests cover slot selection, missing and
invalid images, tenant lifecycle, rendering from JPEG bytes, and unchanged
ancestor/descendant chart behavior on Windows and Linux. The `Reports` folder
currently has no person-picture file consumer; its PDF writer consumes
rendered page bitmaps. Report-specific portrait composition remains to be
connected if/when a report workflow includes person images.

## Evidence and remaining gates

The Delphi source-list form (`Views\AHNQuellenliste.pas` and
`Forms\Quellenliste.dfm`) is being ported as `AHW52SourceListForm` with an
injected `IAHW52SourceListRepository` and view model. The isolated form loads
and selects supplied UTF-8 titles; it clears old titles on read failure.
The main-window menu opens it through an adapter bound to the configured
tenant session; the data module reads `sour2` using its existing read-only
connection and transaction. Focused form and data tests pass on Windows and
Linux, including a copied M12 golden fixture with 11 titles and unchanged
fixture files. Search, save and source editing are not yet wired. The Delphi
golden test `TestOrtsUndQuellenlistenDaten` expects `tit` index order; parity
with the current sorted list has not been established.

Cache-free Windows and Linux product builds pass without the removed units.
The graphics menu remains disabled. The profession and house-name menus open
the shared derived-list form, but search and save are still unavailable. The
old `Unit34`, `Unit36`-`Unit40` list/editor tests that asserted shared globals
and decompiled callbacks have been removed from the active suite and replaced
with tests against the modern derived-list form. This does not claim parity for
legacy search/save actions or the old edit dialogs. The complete Windows test
project now gets past those dependencies but cannot resolve the old `Unit20`
used by `tst_AHW52_FokoDialogCancelTests`. The Delphi reference is
`Delphi_Ahnenwin\Views\AHNFokoErstellen.pas`; the new form is not a drop-in
implementation of the old global-form contract. No full-suite pass is claimed.

The Delphi `AHNNamensliste` / `Namensliste.dfm` has a 5.2 counterpart,
opened from `Namens-Verwaltung`. Names, professions and house names are
tenant-scoped in-memory datasets derived from the corresponding person
fields; `NM.db`, `occ.db` and `ndh.db` are not needed. Blank values are
omitted and identical trimmed values are deduplicated. `Listen aktualisieren`
rebuilds these three datasets from persons. Locations and sources remain
persistent tenant data and are not cleared by the rebuild.

The view model and injected tenant repository obtain UTF-8 names from the
data module. Change subscriptions are forwarded through the repository and
view model; the form reloads when notified. The person rename commits only
person changes, then updates the affected cached surname without rebuilding
the other lists. The data module also exposes profession and house-name rename
operations with separate change subscriptions; they update the corresponding
person field and only that cached list. Their menus open a shared injected
derived-list form. Like the existing surname list, a successful rename clears
the selection during refresh.
If an in-memory update fails after commit, the cache is
invalidated, subscribers are notified and the partial outcome is reported.
The next read rebuilds it. SQLite tests exercise updates, UTF-8, rollback,
cache failure, tenant isolation and notifications. The configured DBParadox
session remains read-only, so productive rename is still unavailable.
A keyed update of one person was attempted on a disposable M12 copy with the
current DBParadox sources: the connector rejected its `intl850` secondary
index during validation. Hashes of the copied person-table family still
matched the original after rejection; this is not evidence of a successful
person write.
The copied-M12 write test checks for unchanged files and no event on this
specific rejection, then reports itself as ignored rather than a successful
write. If the connector accepts the operation, it reopens the connection and
checks all matching person names, the regenerated in-memory list and the
change event. The read-only M12 test omits the three legacy auxiliary table
families, compares all three lists with person data and exercises the menu.
The source-list data suite now runs five tests on Windows and Linux with no
failures; the M12 write test remains ignored for the `intl850` rejection. The
Linux run used a private isolated Xvfb display.

The Unit28-derived selection, double-click and Enter interactions are now
covered against the 5.2 form using an injected synthetic rename prompt; the
legacy test no longer imports the decompiled `Unit28`. The focused name-list
suite passed 23 tests on Windows with zero errors or failures. Search and text
export remain disabled, and the old `Fertig` action that persisted a blank
surname is not ported. The configured session remains read-only, so rename is
not available for a real tenant.

The profession and house-name lists use the shared `AHW52DerivedListForm`.
Its focused FPCUnit tests cover selection/clear, read-only rename gating,
double-click and Enter rename dispatch, prompt cancellation and finish. The
isolated runner passed 6 tests on Windows with no errors, failures or skips.
Product and authoritative test-project builds succeeded through this code;
the latter currently stops later at the separate `Unit20` dependency.

The FOKO creation dialog has been adapted from
`Delphi_Ahnenwin\Views\AHNFokoErstellen.pas` and `Forms\FokoErstellen.dfm`
as `AHW52FokoCreateForm`. Its menu opens a modal dialog; an injected source
reads the `TX` association names from the configured tenant's `FKMG.DB`
through the existing read-only connection. A missing or unreadable list is
reported in the form. Creating a FOKO file remains disabled: the reference
workflow clears and rewrites FOKO data and has not been ported or proven safe.
`FOKO-Datei editieren` is a separate workflow. `TForm21`, sourced from
`Delphi_Ahnenwin\Views\AHNFokoBearbeiten.pas` and
`Forms\FokoBearbeiten.dfm`, displays `FOKO.DBF` in an explicitly read-only
display copy loaded through the strict CP437/schema-checked DBF reader.
Sorting, text export, print preview and the reference finish prompt for missing
postal codes are ported; the context-menu row delete marks the physical DBF
row as deleted after confirmation when the tenant and `FOKO.DBF` are writable.
Cell editing is still not enabled. The editor dataset carries the hidden
physical record number `__FOKO_RECNO` so deletion remains correct after
sorting. Windows and Linux full suites pass; the remaining FOKO gap is full
cell editing and FOKO creation.

The `OrtsfamilienbuchOptionsForm` now receives `IGenealogyDataModule`
explicitly and requests its name, place and house-name lists and list refresh
through that interface; the main-form shutdown
also delegates dataset closure through that interface. Its M12 integration
test verifies list loading and refresh while the concrete `DataModule2`
global is nil. This removes those direct concrete-module accesses, but the
global interface adapter and legacy UI bindings still prevent safe switching.
The current name-list sort order has not been proven equivalent to Delphi/BDE
ordering. Other legacy scratch datasets remain to be migrated as their
workflows are restored.

The historical `chnt.db` names-day table is not tenant data. Following
`Delphi_Ahnenwin\Daten\AHNNamenstageDaten.pas`, the data module loads the
reference's embedded 168-row resource into `Table11` as a `TBufDataset`,
without opening a database or requiring a tenant. `PrepareNameDays` and
`ReadNameDay` expose its values without exposing a storage path; closing and
reloading the dataset reproduces the original values. The resource and its
TSV/RC source are kept with the 5.2 data module. Tests compare every row with
a copied M12 `chnt.DB`, including the date fields and UTF-8 names, on both
platforms. The configured main window's `Christliche Namenstage` menu now
opens an injected, read-only three-column list and a shared page preview.
The source retrieves the resource through a short-lived data module and does
not access a tenant or filesystem path. The preview accepts an
`IReportPageSource`, an fpPDF writer and a print service; its first caller is
the name-day list. Navigation, zoom, PDF output and print dispatch have
focused Windows/Linux tests (7 cases, no failures or skips on each platform).
The print target is a test double, including page-range and abort tests, not
a physical printer test. PDF and print output use a 96-DPI raster of each page, so PDF
text is not searchable. Actual printer behavior, Delphi visual parity,
orientation/paper controls and integration of other reports remain open.

The existing authorized-copy comparisons cover selected fields, not every
field above. The LOC sentinel has bounded independent evidence; real
protected memo/sidecar fidelity, broader field expectations and concurrent
writer behavior remain open in [AW52-0020](Tickets/AW52-0020.md) and
[AW52-0019](Tickets/AW52-0019.md). The user accepted CP850 for transitional
memo reads despite recorded source-memo differences. No new oracle or
fixture is implied by this mapping.

The first bounded reuse is [AW52-0033](Tickets/AW52-0033.md): the
unbound siblings frame fed only by the existing snapshot, without claiming
the additional Delphi relationship semantics. Further tabs need separate
field-specific evidence and explicit write guards. Normal-UI lifecycle remains
blocked by [AW52-0005](Tickets/AW52-0005.md) and
[AW52-0006](Tickets/AW52-0006.md); denied-install and isolated Windows picker
evidence remain incomplete.

### Inject main-form and frame data-module operations

The configured main form now retains one `IGenealogyDataModule` adapter for
its bound module and shares it with the Details and Edit frames. Its main-form
callbacks and action adapters resolve dataset operations through that bound
interface rather than `RequireGenealogyDataModule`; the Details religion-exit
callback exits without attempting a write in read-only mode. The form clears
the interface during unbind and observed module/source teardown. This removes
the service locator from the main-form unit, not the legacy dataset bindings
or global consumers in other units, and does not make tenant switching safe.

Windows product builds passed and the isolated frame/configured-session
runner passed 89 tests (0 errors/failures, 4 ignored); the isolated edit-frame
suite omitted the unrelated Unit32 cleanup test. The configured-main test
clears the global adapter while exercising main-form dataset-control
callbacks. Linux product and focused-test builds passed; Linux tests were not
run because authenticated private Xvfb was unavailable, and the shared
display was not used. The full test project remains blocked by its unrelated
legacy `Unit28` dependency, so no full-suite pass is claimed.
