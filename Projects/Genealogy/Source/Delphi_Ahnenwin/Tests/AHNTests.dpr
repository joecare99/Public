program AHNTests;

{-------------------------------------------------------------------------------
  AHNTests - DUnit-Konsolentest fuer die Rekonstruktion.

  Testet die oeffentlichen Helper, die ViewModels und (headless) das
  Erzeugen von DataModule2 und TForm19. Der Aufruf erfolgt ueber
  ..\tests.cmd.
-------------------------------------------------------------------------------}

{$APPTYPE CONSOLE}

uses
  SysUtils, Forms, TestFramework,
  TestHelpers in 'TestHelpers.pas',
  TestViewModel in 'TestViewModel.pas',
  TestAnzeige in 'TestAnzeige.pas',
  TestStart in 'TestStart.pas',
  TestSmoke in 'TestSmoke.pas',
  TextTestRunner;

begin
  WriteLn('AHNENWIN 5.1 - DUnit Testsuite');
  RunRegisteredTests(rxbHaltOnFailures);
end.
