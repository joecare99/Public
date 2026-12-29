@echo off
REM ============================================================================
REM  streamcheck.cmd - verify that every DFM resource streams correctly.
REM ============================================================================
setlocal EnableDelayedExpansion

for %%I in ("%~dp0..") do set "ROOT=%%~fI\"
set "DCC=C:\copy\delphi\RAD Studio\3.0\Bin\DCC32.EXE"
set "LIB=C:\copy\delphi\RAD Studio\3.0\lib"
set "OUT=%ROOT%build"
set "DCU=%OUT%\units"

if not exist "%DCC%" (
  echo [streamcheck] FATAL: dcc32 not found
  exit /b 1
)
if not exist "%OUT%" mkdir "%OUT%"
if not exist "%DCU%" mkdir "%DCU%"

call "%ROOT%quellpfade.cmd"
set "U=%AHN_QUELLEN%;%ROOT%Forms;%ROOT%Compat\WPPDF;%ROOT%Compat\fpPDF;%DCU%;%LIB%"

call "%ROOT%ressourcen.cmd"
if errorlevel 1 exit /b 1

pushd "%ROOT%"
"%DCC%" -B -Q -N0"%DCU%" -E"%OUT%" -U"%U%" "%ROOT%tools\StreamCheck.dpr"
set "RC=%errorlevel%"
popd

if not "%RC%"=="0" (
  echo [streamcheck] BUILD FAILED
  exit /b %RC%
)

"%OUT%\StreamCheck.exe" %*
exit /b %errorlevel%
