@echo off
setlocal
set "BRCC=C:\copy\delphi\RAD Studio\3.0\Bin\BRCC32.EXE"
if not exist "%BRCC%" (
  echo [ressourcen] FATAL: brcc32 not found
  exit /b 1
)
pushd "%~dp0Ressourcen"
"%BRCC%" -foAHNNamenstage.res AHNNamenstage.rc
set "RC=%errorlevel%"
popd
exit /b %RC%
