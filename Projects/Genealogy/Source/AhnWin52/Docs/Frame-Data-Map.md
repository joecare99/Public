# Main-window frame and data map

This is a bounded source investigation, not proof of Delphi parity or a
complete read contract. The reconstructed Delphi sources are a behavioral
reference; file readability and synthetic tests do not independently verify
all protected values.

## Host and safety boundary

`frmAhnenWinMain.lfm` contains the eight visible Lazarus frames plus the hidden
related-person selection frame. `AhnWin52Application.pas` selects the legacy
main form for a configured directory and the separate preview otherwise.
The preview loads its own in-memory `TSearchPeople` snapshot; it does not
bind the main form's global data module. The main form connects tab events
and injects `ITextAktionen` into `PersonTextFrame`; its legacy adapter calls
`speich1` only outside the configured read-only binding.

`AHW52PersonDetailsFrame.DBComboBox7Exit` writes directly to
`RequireGenealogyDataModule.Table1Religion`; DB edits, combos, navigators and
host callbacks must not be assumed safe merely because datasets are currently
read-only. `AHW52PersonEditFrame` has database editing/navigation and save
callbacks. The text frame requests a save on exit when wired by the host.
The pictures frame has image click events, and the Delphi gallery can swap
and save files. Other reconstructed frame handlers include empty stubs;
streaming one is not evidence that the original behavior has been migrated.
Reuse requires explicit separation of read display, event handlers, global
data bindings and file access, followed by behavior tests.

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
| Ehen u.a. | `DataSource5` → `Table5` (`MRG.DB`), mastered by `Table1.Nummer`; event date/text and relationship fields. Entry invokes `wt37`–`wt39` and grid selection logic. | Snapshot loads optional MRG partner/event fields and optional `sour2` metadata. Ambiguous source matching and missing files are reported; complete legacy behavior and source/memo values are not proven. |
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
