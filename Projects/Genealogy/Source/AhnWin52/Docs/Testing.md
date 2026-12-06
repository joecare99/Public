# Testing and Evidence Policy

## Product and test entry points

- Product project: `..\..\..\FPC\AHNWIN52.lpi`; program entry:
  `..\..\..\FPC\AHNWIN52.lpr`.
- FPCUnit project and existing guidance:
  `..\..\AhnWin52Tests\README.md`.
- The existing external UI automation is Windows-specific and tightly guarded;
  it is not a cross-platform product test framework.
- Confirm actual executable paths, Lazarus/FPC versions, packages, DBParadox
  component path and required widgetsets before recording reproducible commands.
  Do not copy stale machine-specific paths from unrelated README files into
  portable build instructions.
- The inspected Windows baseline and dependency caveats are recorded in
  [Evidence-Matrix](Evidence-Matrix.md); treat it as a bounded run, not a
  guarantee that the current environment or output artifacts remain unchanged.

## Platform matrix

| Platform | Required outcome | Environment status |
|---|---|---|
| Windows | Fresh product build, FPCUnit, disposable Paradox integration where available, installation write-denial and tenant workflows | Lazarus 4.8 / FPC 3.2.2 x86_64-win64. Fresh product/test builds pass; current FPCUnit run: 697 tests, 0 errors, 0 failures, 13 ignored. |
| Linux | Fresh product build, FPCUnit, compatible driver integration and representative tenant workflows | WSL Ubuntu 26.04, Lazarus 4.8 / FPC 3.2.2, GTK2. Product build passes. With the user-supplied HtmlViewer package, the full test build reaches Windows-specific PDF publication and fails. An isolated runner of the read-only preview suite passed 16 tests, 0 errors/failures, 2 fixture-dependent tests ignored, using a locally generated German UTF-8 locale and the WSL X11 display. Full FPCUnit, source-collation fixtures and interactive application GUI remain unverified. |

### Latest reproducible build commands

Run from the Genealogy project root. On Windows, use the installed
`C:\Lazarus\lazbuild.exe`; on WSL use the user-scoped Lazarus binary below.
These commands built the product successfully on both platforms. The Linux
test command needs the HtmlViewer package link described below and still
fails compiling Windows-specific PDF dependencies.

```powershell
& 'C:\Lazarus\lazbuild.exe' --build-all FPC\AHNWIN52.lpi
& 'C:\Lazarus\lazbuild.exe' --build-all FPC\AhnWin52Tests.lpi
.\bin\x86_64-win64\AhnWin52Tests.exe --all --format=plain
```

```bash
/home/mir/fpcupdeluxe/lazarus/lazbuild --build-all FPC/AHNWIN52.lpi
/home/mir/fpcupdeluxe/lazarus/lazbuild --build-all FPC/AhnWin52Tests.lpi
```

For the Linux product build, the equivalent command was run from `Source`:

```bash
/home/mir/fpcupdeluxe/lazarus/lazbuild --build-all ../FPC/AHNWIN52.lpi
```

The Linux Lazarus profile has registered DBParadox and CmpSQLTable package
links. The user-supplied HtmlViewer 11.8 package is at
`C:\Projekte\Lazarus\Package-Repo\packages\HtmlViewer\package\FrameViewer09.lpk`.
It provides `HtmlView`/`THtmlViewer` required by `Unit10`. For the recorded
build, a copy of the package and Lazarus profile was used so compiling it did
not modify the shared HtmlViewer checkout or user profile. With that link,
the full build reaches `ReportPdfFilePublisher.pas`, which imports `Windows`;
an exploratory temporary portability change revealed that
`MormotPdfReportWriter.pas` also relies on Windows-only `TPdfDocumentGdi`.
That change was reverted. The unused `fpvhttp` requirement was removed from
the test project.

For an isolated WSL build, copy the existing profile and the supplied package
to a fresh temporary directory, then register the copied package:

```bash
work="$(mktemp -d)"
cp -a "$HOME/fpcupdeluxe/config_lazarus" "$work/config"
mkdir "$work/HtmlViewer"
cp -a /mnt/c/Projekte/Lazarus/Package-Repo/packages/HtmlViewer/source \
  /mnt/c/Projekte/Lazarus/Package-Repo/packages/HtmlViewer/package "$work/HtmlViewer/"
lazbuild="$HOME/fpcupdeluxe/lazarus/lazbuild"
"$lazbuild" --lazarusdir="$HOME/fpcupdeluxe/lazarus" --pcp="$work/config" \
  --add-package-link "$work/HtmlViewer/package/FrameViewer09.lpk"
"$lazbuild" --lazarusdir="$HOME/fpcupdeluxe/lazarus" --pcp="$work/config" \
  --build-all ../FPC/AhnWin52Tests.lpi
```

Run the build command from `Source`. This profile inherits the existing
DBParadox/CmpSQLTable links; a clean machine must register those first. The
full build still fails at the PDF code, and may reveal other blockers later.

The WSL system has only C-style installed locales. A local locale can be
generated and used without changing system locale configuration:

```bash
mkdir -p "$HOME/.cache/ahnwin52-locales"
localedef --no-archive -i de_DE -f UTF-8 "$HOME/.cache/ahnwin52-locales/de_DE.utf8"
LOCPATH="$HOME/.cache/ahnwin52-locales" LC_ALL=de_DE.UTF-8 locale charmap
```

The existing preview suite was also compiled in a separate session-local
runner (`files\AhnWin52LinuxPreviewTests.lpi` in the current Copilot session)
and run under WSL GTK2/X11 with this locale and both optional fixture
variables unset: 16 tests, 0 errors, 0 failures, 2 ignored. This is not a full
test-project run or evidence of source-title collation, since the fixture tests
were ignored. Do not mark the Linux gate passed until the PDF dependency graph,
full suite and fixture-dependent cases are addressed.

Mark tests as **pass**, **fail**, **blocked** or **skipped with reason**. A
missing environment, optional fixture or unsupported driver is not a pass.
Record exact commands, tool versions, fixture type/provenance, exit status,
relevant output, test count, skipped count and evidence path.

## Test layers

1. **Unit/contract tests:** deterministic services, path resolution,
   tenant-switch lifecycle, encoding, mapping and provider-independent behavior.
2. **Synthetic integration tests:** generated disposable full Paradox file
   families; no production genealogy data. Verify actual reopen and provider
   behavior rather than only testing mocks/builders.
3. **Reference comparisons:** isolated original and reconstruction copies;
   never open the same data copy concurrently. Use Delphi/BDE comparison where
   required and available. Separate manual observations from automated tests.
4. **UI/platform tests:** menu workflows, permission errors, startup outside
   the install directory and OS/widgetset-specific behavior. Use separate
   platform adapters where GUI automation differs.
5. **Release smoke tests:** install to read-only location; open/switch readable
   tenant; search/navigate; verify no files appear beside the executable.
   Exercise write workflows only after their own gates pass.

## Required cases

- Paths with spaces and Unicode, arbitrary current directory, missing files,
  inaccessible directories, long paths as supported, and read-only install.
- Readable but non-writable tenant; writable tenant; failed open and failed
  switch; cancellation; active tenant remains correct; no state/data leakage
  after repeated switching.
- Search/name encoding and existing preview edge cases; family references and
  deterministic navigation. Preserve unsupported/ambiguous data diagnostics.
- Full Paradox file-family read/write/reopen: primary and secondary indexes,
  memo sidecars, encoding/collation, duplicate keys, provider errors, locking,
  cancellation and injected partial failure.
- Backup consistency, manifest/integrity verification, destination permission
  and overwrite behavior. Restore into an existing tenant with warning,
  cancellation, corrupt archive, insufficient space, partial replacement,
  interruption, rollback and successful reopen checks.
- GEDCOM 5.5.1 parse/validation, escaping, encoding, dates, unsupported fields,
  identity mapping, duplicates/conflicts and round trip. Export must prove no
  tenant mutation. Import must prove preview, explicit confirmation, rollback
  and post-import relationships before activation.

## Safe fixture rules

Use synthetic or explicitly approved disposable fixtures only. Do not copy
production genealogy data into tickets, logs, screenshots, commits or shared
agent context. Before a write/restore probe, create and verify a fresh complete
test-copy backup and inventory. Keep original and reconstruction on separate
copies. Compare hashes/manifests before and after; discard a fixture if its
state is uncertain. Do not infer safety from application close or a successful
command alone.

## Completion gates

A ticket is Done only when its acceptance criteria pass on the required
platform(s), tests were freshly built/run, failures and skips are explained,
and results/evidence are recorded. Provider integration is not complete until
the relevant fixture is reopened and verified. Build success, resource
streaming, synthetic mocks or static review alone do not prove feature
behavior, cross-platform support or safe writes.
