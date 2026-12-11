# AhnWin52 FPCUnit test sources

This directory contains the registered FPCUnit suites for the reconstructed
AhnWin52 code. The project file is kept separately at
`FPC\AhnWin52Tests.lpi`, alongside the other FreePascal/Lazarus projects.
Each suite imports `fpcunit`, `testutils`, and `testregistry`, following the
structure of `Source\Test_Gen\tst_GedComFile.pas`.

Build and run the full suite from the Genealogie project root:

```powershell
C:\Lazarus\lazbuild.exe FPC\AhnWin52Tests.lpi
.\bin\x86_64-win64\AhnWin52Tests.exe --all --format=plain
```

The default run uses synthetic in-memory datasets and temporary files. It does
not open genealogy databases or launch the application.

Optional integration tests read generated Paradox fixtures. Their generators
(`Unit14NonUniqueFindKeyBDEProbe.dpr` and `PersonSearchGebaBDEProbe.dpr`) require
Delphi 9/Win32 and an installed BDE. The following PowerShell example builds
and runs them from a short temporary path, then runs all integration tests. It
creates only synthetic files; never substitute a production-data directory.

```powershell
$root = (Get-Location).Path # run from the Genealogy project root
$temp = Join-Path $env:LOCALAPPDATA 'Temp\mammouth\ahw52-fixtures'
New-Item -ItemType Directory -Force $temp | Out-Null
$dcc = 'C:\copy\delphi\RAD Studio\3.0\Bin\DCC32.EXE'
$lib = 'C:\copy\delphi\RAD Studio\3.0\lib'
$probeDir = Join-Path $root 'Source\AhnWin52\ReverseEngineering'
$unit14 = Join-Path $probeDir 'Unit14NonUniqueFindKeyBDEProbe.dpr'
$person = Join-Path $probeDir 'PersonSearchGebaBDEProbe.dpr'
& $dcc -B -Q "-N0$temp" "-E$temp" "-U$lib" $unit14
if ($LASTEXITCODE -ne 0) { throw 'Unit14 BDE probe build failed' }
& $dcc -B -Q "-N0$temp" "-E$temp" "-U$lib" $person
if ($LASTEXITCODE -ne 0) { throw 'Person-search BDE probe build failed' }

$unitOutput = & (Join-Path $temp 'Unit14NonUniqueFindKeyBDEProbe.exe') --create
if ($LASTEXITCODE -ne 0) { throw 'Unit14 synthetic fixture generation failed' }
$dbFixture = ($unitOutput | Where-Object { $_ -like 'FIXTURE=*' } |
  Select-Object -First 1).Substring(8)
$asciiFixture = Join-Path $temp ('geba-' + [guid]::NewGuid().ToString('N'))
$intlFixture = Join-Path $temp ('intl850-' + [guid]::NewGuid().ToString('N'))
& (Join-Path $temp 'PersonSearchGebaBDEProbe.exe') $asciiFixture
if ($LASTEXITCODE -ne 0) { throw 'ASCII synthetic fixture generation failed' }
& (Join-Path $temp 'PersonSearchGebaBDEProbe.exe') $intlFixture --intl850
if ($LASTEXITCODE -ne 0) { throw 'intl850 synthetic fixture generation failed' }

$env:DBPARADOX_TEST_FIXTURE_DIR = $dbFixture
$env:AHNWIN52_GEBA_TEST_FIXTURE = $asciiFixture
$env:AHNWIN52_GEBA_INTL850_FIXTURE = $intlFixture
& (Join-Path $temp 'PersonSearchGebaBDEProbe.exe') `
  (Join-Path $temp ('sort-' + [guid]::NewGuid().ToString('N'))) --intl850 --sort-probe
if ($LASTEXITCODE -ne 0) { throw 'BDE sort-collation probe failed' }
& C:\Lazarus\lazbuild.exe FPC\AhnWin52Tests.lpi
if ($LASTEXITCODE -ne 0) { throw 'FPCUnit build failed' }
.\bin\x86_64-win64\AhnWin52Tests.exe --all --format=plain
if ($LASTEXITCODE -ne 0) { throw 'FPCUnit suite failed' }
```

The `--intl850` fixture includes `AWD.DB`, `MRG.DB`, and `sour2.DB`; it checks
title-index collation, duplicate source titles, case-insensitive lookup,
accent-distinct titles, duplicate relationship reverse rows, and a separate
event to exercise ambiguity handling. For the separate BDE sort-collation
experiment, use a fresh path and add `--sort-probe` after `--intl850`; do not
use that edge-case fixture as the normal integration fixture.
On Unix-like systems use an active UTF-8 `LC_COLLATE` locale such as
`de_DE.UTF-8` or `en_GB.UTF-8`; `C` and `POSIX` are rejected when source rows
need collation. Unix source titles must be losslessly representable in CP1252,
the encoding used by `ANSIINTL`; unsupported titles are rejected instead of
silently normalized. Unset fixture variables cause their dependent tests to be
reported as ignored.
Run from the Genealogy project root or `Source` so report tests can find their
repository templates.
