@echo off
REM ============================================================================
REM  tests.cmd - baut und startet die DUnit-Testsuiten:
REM    AHNTests.exe       Unit-Tests und headless Smoketests
REM    AHNGoldenTests.exe W2 Golden-Integrationstest (echter BDE, echte .hej)
REM  -coverage-maps: zusaetzlich detaillierte MAP-Dateien fuer beide EXEs
REM ============================================================================
setlocal
set "ROOT=%~dp0"
set "DCC=C:\copy\delphi\RAD Studio\3.0\Bin\DCC32.EXE"
set "LIB=C:\copy\delphi\RAD Studio\3.0\lib"
set "OUT=%ROOT%build"
set "OUTG=%OUT%\golden"
set "DCU=%OUT%\units"
set "DCUG=%OUTG%\units"
set "TESTDEBUG="
if /I "%~1"=="-coverage-maps" set "TESTDEBUG=-GD -$D+ -$O-"
call "%ROOT%quellpfade.cmd"
set "U=%ROOT%Tests;%AHN_QUELLEN%;%ROOT%Forms;%ROOT%Compat\WPPDF;%ROOT%Compat\fpPDF;%DCU%;%LIB%"
set "UG=%ROOT%Tests;%AHN_QUELLEN%;%ROOT%Forms;%ROOT%Compat\WPPDF;%ROOT%Compat\fpPDF;%DCUG%;%LIB%"

if not exist "%DCC%" (
  echo [tests] FATAL: dcc32 not found
  exit /b 1
)
if not exist "%OUT%" mkdir "%OUT%"
if not exist "%OUTG%" mkdir "%OUTG%"
if not exist "%DCU%" mkdir "%DCU%"
if not exist "%DCUG%" mkdir "%DCUG%"

call "%ROOT%ressourcen.cmd"
if errorlevel 1 goto :fail

cd /d "%OUT%"
echo [tests] compiling test units from source ...
for %%T in (TestOrtVorschlaege TestHelpers TestDatum TestWochentag TestZahl25 TestEheVM TestEheFrame TestFrameGrafik TestEheHost TestAuswahl TestAuswahlVM TestViewModel TestAnzeige TestBild TestStart TestKonfiguration TestArchitektur TestFilterDaten TestTabellenLeerlauf TestDialogDienst TestSicherung TestSicherungsSchreiber TestBilderGalerie TestBilderGalerieVM TestGeschwister TestText TestVirtuelleFelder TestSuche TestAdresse TestPersonenEntwurf GoldenKontext TestGolden TestGeschwisterHost TestTextHost TestSucheHost TestAdresseHost TestAuswahlHost TestKomponentenNamen TestKalender TestFamilienblatt TestAhnenDOSKopie TestGedcomBaum TestGedcomModell TestGedcomEheKopie TestGedcomPhase3EheKopie TestGedcomTextRecordKopie TestGedcomPersonStartKopie TestGedcomPersonContactKopie TestGedcomPersonAddressKopie TestGedcomPersonSourceKopie TestGedcomPersonEreignisQuelleKopie TestGedcomExtendedLocationKopie TestGedcomSourceTitleRecordKopie TestGedcomNoteRecordKopie TestGedcomPlaceRecordKopie TestOSBPersonKopie TestOSBEhenKopie TestListenvorschau TestGlobaleSucheDruck TestQuellenlisteDruck TestOrtslisteDruck TestPersonenlisteDruck TestFamilienblattDruck TestSpitzbasisDruck TestGeschachtelteNachfahren TestSmoke TestFpPdf) do (
  "%DCC%" -B -Q -N0"%DCU%" -E"%OUT%" -U"%U%" "%ROOT%Tests\%%T.pas"
  if errorlevel 1 goto :fail
)

echo [tests] compiling AHNTests.dpr from source ...
"%DCC%" -B -Q %TESTDEBUG% -N0"%DCU%" -E"%OUT%" -U"%U%" "%ROOT%Tests\AHNTests.dpr"
if errorlevel 1 goto :fail

echo [tests] running freshly compiled suite ...
"%OUT%\AHNTests.exe"
if not "%errorlevel%"=="0" goto :fail

echo [tests] compiling AHNGoldenTests.dpr from source ...
cd /d "%OUTG%"
for %%T in (GoldenKontext TestGolden TestGalerieHost TestGeschwisterHost TestTextHost TestSucheHost TestAdresseHost TestAuswahlHost TestEheHost TestPersonenTabsHost TestGrafikHost) do (
  "%DCC%" -B -Q %TESTDEBUG% -N0"%DCUG%" -E"%OUTG%" -U"%UG%" "%ROOT%Tests\%%T.pas"
  if errorlevel 1 goto :fail
)
cd /d "%ROOT%Tests"
"%DCC%" -Q %TESTDEBUG% -N0"%DCUG%" -E"%OUTG%" -U"%UG%" "AHNGoldenTests.dpr"
if errorlevel 1 goto :fail

echo [tests] running W2 golden integration test ...
cd /d "%OUTG%"
"%OUTG%\AHNGoldenTests.exe"
if not "%errorlevel%"=="0" goto :fail

echo [tests] SUCCESS
exit /b 0

:fail
echo [tests] FAILED
exit /b 1


