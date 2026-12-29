@echo off
REM ============================================================================
REM  build.cmd - Delphi 9 (RAD Studio 3.0) build wrapper for AHNENWIN 5.1
REM  Reconstructed from the IDR disassembly in Source\Projects_AhnenWin.
REM
REM  Usage:
REM    build.cmd                 full rebuild (-B) of AHNWIN51.dpr
REM    build.cmd -unit N         compile only the selected application unit
REM    build.cmd -clean          remove build artefacts (DCUs and EXE)
REM ============================================================================
setlocal EnableDelayedExpansion

set "ROOT=%~dp0"
set "DCC=C:\copy\delphi\RAD Studio\3.0\Bin\DCC32.EXE"
set "LIB=C:\copy\delphi\RAD Studio\3.0\lib"
set "OUT=%ROOT%build"
set "DCU=%OUT%\units"

if not exist "%DCC%" (
  echo [build] FATAL: dcc32 not found at "%DCC%"
  exit /b 1
)
if not exist "%OUT%" mkdir "%OUT%"
if not exist "%DCU%" mkdir "%DCU%"

call "%ROOT%quellpfade.cmd"
REM -U search path: application sources, forms, compatibility, output, Delphi RTL
set "U=%AHN_QUELLEN%;%ROOT%Forms;%ROOT%Compat\WPPDF;%ROOT%Compat\fpPDF;%DCU%;%LIB%"

if /I "%1"=="-clean" (
  echo [build] cleaning...
  if exist "%OUT%\*" del /q "%OUT%\*"
  del /q "%DCU%\*.dcu" 2>nul
  del /q "%ROOT%*.dcu" 2>nul
  for %%D in (%AHN_QUELLORDNER%) do del /q "%ROOT%%%D\*.dcu" 2>nul
  del /q "%ROOT%Forms\*.dcu" 2>nul
  del /q "%ROOT%Compat\WPPDF\*.dcu" 2>nul
  echo [build] clean done.
  exit /b 0
)

call "%ROOT%ressourcen.cmd"
if errorlevel 1 exit /b 1

if /I "%1"=="-unit" (
  set "UNITNAME=Unit%2"
  if "%2"=="4" set "UNITNAME=AHNKindEinfuegen"
  if "%2"=="1" set "UNITNAME=AHNHauptfenster"
  if "%2"=="2" set "UNITNAME=AHNDatenmodul"
  if "%2"=="3" set "UNITNAME=AHNImportExport"
  if "%2"=="10" set "UNITNAME=AHNBrowserOstern"
  if "%2"=="11" set "UNITNAME=AHNFamiliengrafik"
  if "%2"=="13" set "UNITNAME=AHNVerwandtschaftsgrafik"
  if "%2"=="16" set "UNITNAME=AHNDruckvorschau"
  if "%2"=="17" set "UNITNAME=AHNFamilienblattParameter"
  if "%2"=="19" set "UNITNAME=AHNListenParameter"
  if "%2"=="6" set "UNITNAME=AHNGregorianischerKalender"
  if "%2"=="7" set "UNITNAME=AHNRevolutionskalender"
  if "%2"=="8" set "UNITNAME=AHNSplash"
  if "%2"=="9" set "UNITNAME=AHNUeber"
  if "%2"=="12" set "UNITNAME=AHNGrafikoptionen"
  if "%2"=="14" set "UNITNAME=AHNOrtsliste"
  if "%2"=="18" set "UNITNAME=AHNGlobaleSuche"
  if "%2"=="20" set "UNITNAME=AHNFokoErstellen"
  if "%2"=="21" set "UNITNAME=AHNFokoBearbeiten"
  if "%2"=="22" set "UNITNAME=AHNTinyTafelParameter"
  if "%2"=="24" set "UNITNAME=AHNOFBParameter"
  if "%2"=="26" set "UNITNAME=AHNGedcomSchreiben"
  if "%2"=="27" set "UNITNAME=AHNGedcomParameter"
  if "%2"=="28" set "UNITNAME=AHNNamensliste"
  if "%2"=="29" set "UNITNAME=AHNQuellenliste"
  if "%2"=="30" set "UNITNAME=AHNQuelleBearbeiten"
  if "%2"=="31" set "UNITNAME=AHNFokoFeldauswahl"
  if "%2"=="32" set "UNITNAME=AHNFamilienblattBilder"
  if "%2"=="33" set "UNITNAME=AHNOrtBearbeiten"
  if "%2"=="34" set "UNITNAME=AHNNamenUmbenennen"
  if "%2"=="35" set "UNITNAME=AHNFokoVergleichParameter"
  if "%2"=="36" set "UNITNAME=AHNBerufsliste"
  if "%2"=="37" set "UNITNAME=AHNBerufUmbenennen"
  if "%2"=="38" set "UNITNAME=AHNFokoAbkuerzungen"
  if "%2"=="39" set "UNITNAME=AHNHofnamenliste"
  if "%2"=="40" set "UNITNAME=AHNHofnamenUmbenennen"
  if /I "%2"=="BilderGalerie" set "UNITNAME=AHNBilderGalerie"
  if /I "%2"=="BilderGalerieVM" set "UNITNAME=AHNBilderGalerieVM"
  if /I "%2"=="BilderGalerieSignale" set "UNITNAME=AHNBilderGalerieSignale"
  if /I "%2"=="BilderGalerieVerdrahtung" set "UNITNAME=AHNBilderGalerieVerdrahtung"
  if /I "%2"=="Geschwister" set "UNITNAME=AHNGeschwister"
  if /I "%2"=="GeschwisterVM" set "UNITNAME=AHNGeschwisterVM"
  if /I "%2"=="GeschwisterSignale" set "UNITNAME=AHNGeschwisterSignale"
  if /I "%2"=="GeschwisterVerdrahtung" set "UNITNAME=AHNGeschwisterVerdrahtung"
  if /I "%2"=="Text" set "UNITNAME=AHNText"
  if /I "%2"=="TextVM" set "UNITNAME=AHNTextVM"
  if /I "%2"=="TextAktionen" set "UNITNAME=AHNTextAktionen"
  if /I "%2"=="Suche" set "UNITNAME=AHNSuche"
  if /I "%2"=="SucheVM" set "UNITNAME=AHNSucheVM"
  if /I "%2"=="SucheAktionen" set "UNITNAME=AHNSucheAktionen"
  if /I "%2"=="EreignisListe" set "UNITNAME=AHNEreignisListe"
  if /I "%2"=="Adresse" set "UNITNAME=AHNAdresse"
  if /I "%2"=="AdresseVM" set "UNITNAME=AHNAdresseVM"
  if /I "%2"=="AdresseAktionen" set "UNITNAME=AHNAdresseAktionen"
  set "UNITFILE="
  for %%D in (%AHN_QUELLORDNER%) do if exist "%ROOT%%%D\!UNITNAME!.pas" set "UNITFILE=%ROOT%%%D\!UNITNAME!.pas"
  if not defined UNITFILE (
    echo [build] FATAL: !UNITNAME!.pas not found
    exit /b 1
  )
  echo [build] compiling !UNITNAME!.pas ...
  pushd "%DCU%"
  "%DCC%" -B -Q -N0"%DCU%" -U"%U%" "!UNITFILE!"
  set "RC=!errorlevel!"
  popd
  exit /b !RC!
)

echo [build] removing the cached units (a stale DCU hides errors) ...
del /q "%OUT%\*.dcu" "%DCU%\*.dcu" 2>nul
for %%D in (%AHN_QUELLORDNER%) do del /q "%ROOT%%%D\*.dcu" 2>nul

echo [build] compiling AHNStart ...
pushd "%OUT%"
"%DCC%" -B -Q -N0"%DCU%" -U"%U%" "%ROOT%Infrastruktur\AHNStart.pas"
if errorlevel 1 (
  echo [build] FAILED compiling AHNStart.pas
  popd
  exit /b 1
)
popd

echo [build] compiling the application units ...
pushd "%OUT%"
for %%U in (AHNKonfiguration AHNGedcomBaum AHNGedcomModell AHNGedcomBDEImport AHNTextHint AHNHauptfenster AHNDatenmodul AHNImportExport AHNKindEinfuegen AHNGregorianischerKalender AHNRevolutionskalender AHNSplash AHNUeber AHNBrowserOstern AHNFamiliengrafik AHNGrafikoptionen AHNVerwandtschaftsgrafik AHNOrtsliste AHNDruckvorschau AHNFamilienblattParameter AHNFamilienblattDruckDienst AHNFamilienblattDruckKomposition AHNSpitzbasisVertrag AHNSpitzbasisDruckDienst AHNSpitzbasisDruckKomposition AHNGeschachtelteNachfahrenVertrag AHNGeschachtelteNachfahrenDienst AHNGeschachtelteNachfahrenKomposition AHNGlobaleSuche AHNListenParameter AHNFokoErstellen AHNFokoBearbeiten AHNTinyTafelParameter AHNOFBParameter AHNGedcomSchreiben AHNGedcomParameter AHNNamensliste AHNQuellenliste AHNQuelleBearbeiten AHNFokoFeldauswahl AHNFamilienblattBilder AHNOrtBearbeiten AHNNamenUmbenennen AHNFokoVergleichParameter AHNBerufsliste AHNBerufUmbenennen AHNFokoAbkuerzungen AHNHofnamenliste AHNHofnamenUmbenennen) do (
  set "UNITFILE="
  for %%D in (%AHN_QUELLORDNER%) do if exist "%ROOT%%%D\%%U.pas" set "UNITFILE=%ROOT%%%D\%%U.pas"
  if not defined UNITFILE (
    echo [build] FAILED locating %%U.pas
    popd
    exit /b 1
  )
  "%DCC%" -B -Q -N0"%DCU%" -U"%U%" "!UNITFILE!"
  if errorlevel 1 (
    echo [build] FAILED compiling %%U.pas
    popd
    exit /b 1
  )
)
popd

echo [build] compiling AHNWIN51.dpr ...
echo [build]   dcc32  : %DCC%
echo [build]   output : %OUT%
echo [build]   -U path: %U%
echo.

pushd "%OUT%"
"%DCC%" -B -Q -N0"%DCU%" -E"%OUT%" -U"%U%" "%ROOT%AHNWIN51.dpr"
set "RC=%errorlevel%"
popd

echo.
if "%RC%"=="0" (
  if exist "%OUT%\AhnWin51a.exe" del /q "%OUT%\AhnWin51a.exe"
  move /Y "%OUT%\AHNWIN51.exe" "%OUT%\AhnWin51a.exe" >nul
  if errorlevel 1 (
    echo [build] FAILED to create AhnWin51a.exe
    set "RC=1"
  ) else (
    echo [build] SUCCESS
    echo [build] output: %OUT%\AhnWin51a.exe
  )
) else (
  echo [build] FAILED (exit %RC%)
)

REM ---------------------------------------------------------------------------
REM  B3.2: the program looks for its data (tables, pictures, par.cfg) via
REM  AHNStart. To be able to start from the build directory, AHNWIN51.ini
REM  next to the program file can name the data directory. The build creates
REM  the file only when it does not exist yet: a locally maintained INI is
REM  never overwritten by the build/test configuration. The initial value
REM  can be set with AHNENWIN_DATEN, otherwise the default is used.
REM ---------------------------------------------------------------------------
if "%RC%"=="0" (
  if exist "%OUT%\AHNWIN51.ini" (
    echo [build] AHNWIN51.ini: vorhanden, nicht ueberschrieben
  ) else (
    if not defined AHNENWIN_DATEN set "AHNENWIN_DATEN=C:\ProgramData\AHNENWIN Test"
    >"%OUT%\AHNWIN51.ini" echo [Daten]
    >>"%OUT%\AHNWIN51.ini" echo Verzeichnis=!AHNENWIN_DATEN!
    echo [build] AHNWIN51.ini: Verzeichnis=!AHNENWIN_DATEN! ^(neu erzeugt^)
  )
)
exit /b %RC%
