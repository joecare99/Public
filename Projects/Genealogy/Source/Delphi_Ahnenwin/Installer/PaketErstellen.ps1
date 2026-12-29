$ErrorActionPreference = 'Stop'
$Projekt = Split-Path -Parent $PSScriptRoot
$Compiler = 'C:\copy\delphi\RAD Studio\3.0\Bin\DCC32.EXE'
$Bibliothek = 'C:\copy\delphi\RAD Studio\3.0\lib'
$Ausgabe = Join-Path $Projekt 'build\installer'
$Programm = Join-Path $Projekt 'build\AhnWin51a.exe'
if (-not (Test-Path -LiteralPath $Compiler -PathType Leaf)) { throw 'Delphi-Compiler fehlt.' }
if (-not (Test-Path -LiteralPath $Programm -PathType Leaf)) { throw 'Zuerst build.cmd ausfuehren.' }
New-Item -ItemType Directory -Force -Path $Ausgabe | Out-Null
& $Compiler -B -Q "-E$Ausgabe" "-N0$Ausgabe" "-U$Bibliothek" (Join-Path $PSScriptRoot 'AhnenWinSetup.dpr')
if ($LASTEXITCODE -ne 0) { throw 'Installer konnte nicht kompiliert werden.' }
$Paket = Join-Path $Ausgabe 'AhnenWin-Installation.zip'
Compress-Archive -LiteralPath (Join-Path $Ausgabe 'AhnenWinSetup.exe'), $Programm, (Join-Path $PSScriptRoot 'Installation.txt') -DestinationPath $Paket -Force
Write-Host "Paket: $Paket"
