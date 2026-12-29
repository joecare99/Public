program FormTest;

{-------------------------------------------------------------------------------
  FormTest - creates the main form and reports the exception of its
  OnCreate, so that a problem in the start-up path becomes visible.
-------------------------------------------------------------------------------}

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, Forms, Controls, Graphics, DBTables,
  AHNStart in '..\Infrastruktur\AHNStart.pas',
  AHNHauptfenster in '..\Views\AHNHauptfenster.pas',
  AHNDatenmodul in '..\Daten\AHNDatenmodul.pas';

var
  F: TForm1;

procedure Log(const S: string);
begin
  WriteLn(S);
  Flush(Output);
end;

begin
  SetCurrentDir(DatenVerzeichnisSetzen);
  Application.Initialize;
  SplashZeigen;
  Log('nach Splash');
  try
    Application.CreateForm(TDataModule2, DataModule2);
    Log('nach DataModule');
    Application.CreateForm(TForm1, Form1);
    Log('nach Create');
    F := Form1;
    Log('TForm1 erzeugt, Komponenten: ' + IntToStr(F.ComponentCount));
    Log('Caption   = ' + F.Caption);
    Log('DataModule: Table1 = ' + DataModule2.tblPersonen.TableName +
        '  Active = ' + BoolToStr(DataModule2.tblPersonen.Active, True) +
        '  RecCount = ' + IntToStr(DataModule2.tblPersonen.RecordCount));
    Log('vor Free');
    F.Free;
    Log('nach Free');
  except
    on E: Exception do
    begin
      WriteLn('FEHLER: ', E.ClassName, ': ', E.Message);
      { ExceptAddr is the address of the instruction that raised the
        exception - for an access violation it is the faulting address. }
      WriteLn('  Adresse: ', Integer(ExceptAddr));
      Flush(Output);
      Halt(1);
    end;
  end;
end.

