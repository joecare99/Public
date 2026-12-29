@echo off
REM ============================================================================
REM  formtest.cmd [data directory] - builds and runs tools\FormTest.dpr.
REM
REM  The test creates the data module and the main form and reports the
REM  state of the table of the persons. An optional data directory lets the
REM  caller select an isolated copy instead of the default test data.
REM ============================================================================
setlocal

for %%I in ("%~dp0..") do set "ROOT=%%~fI\"
set "DATA=%~1"
if not defined DATA set "DATA=%AHNENWIN_DATEN%"
if not defined DATA set "DATA=C:\ProgramData\AHNENWIN Test"
set "DCC=C:\copy\delphi\RAD Studio\3.0\Bin\DCC32.EXE"
set "LIB=C:\copy\delphi\RAD Studio\3.0\lib"
set "OUT=%~dp0build"
if not exist "%OUT%" mkdir "%OUT%"
del /q "%OUT%\*.dcu" 2>nul

call "%ROOT%ressourcen.cmd"
if errorlevel 1 exit /b 1

REM The resource of the form is included relative to the current directory
REM ("..\Forms\Hauptfenster.DFM"), so the compiler runs in the directory of the
REM tools.
pushd "%~dp0"
call "%ROOT%quellpfade.cmd"
"%DCC%" -B -Q -TWD -N0"%OUT%" -E"%OUT%" -U"%AHN_QUELLEN%;%ROOT%Forms;%ROOT%Compat\WPPDF;%ROOT%Compat\fpPDF;%OUT%;%LIB%" "%~dp0FormTest.dpr"
set "RC=%errorlevel%"
popd
if not "%RC%"=="0" (
  echo [formtest] FAILED to compile
  exit /b 1
)

if not exist "%DATA%\AWD.DB" (
  echo [formtest] FATAL: no AWD.DB in "%DATA%"
  exit /b 1
)
pushd "%DATA%"
"%OUT%\FormTest.exe"
set "RC=%errorlevel%"
popd
exit /b %RC%
