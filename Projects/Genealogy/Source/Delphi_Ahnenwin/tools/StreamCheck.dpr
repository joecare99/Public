program StreamCheck;

{-------------------------------------------------------------------------------
  StreamCheck - verifies that every reconstructed form and the data module
  stream from their DFM resources without raising an exception.

  This is the acceptance test for the resource half of the reconstruction:
  a unit is only "structurally correct" when its DFM round-trips through
  the VCL streaming mechanism and every published component is reachable.

  Run: StreamCheck.exe
  Exit code 0 = all resources streamed, 1 = at least one failed.
-------------------------------------------------------------------------------}

uses
  SysUtils, Classes, Forms, Controls, StdCtrls, DBCtrls, ExtCtrls, Grids, DBGrids, Graphics, DB, DBTables, DBCommon,
  AHNStart in 'Units\AHNStart.pas',
  AHNHauptfenster  in 'Units\AHNHauptfenster.pas',
  AHNBilderGalerie in 'Units\AHNBilderGalerie.pas',
  AHNGeschwister in 'Units\AHNGeschwister.pas',
  AHNText in 'Units\AHNText.pas',
  AHNSuche in 'Units\AHNSuche.pas',
  AHNAuswahl in 'Units\AHNAuswahl.pas',
  AHNEreignisListe in 'Units\AHNEreignisListe.pas',
  AHNSucheSignale in 'Units\AHNSucheSignale.pas',
  AHNSucheVerdrahtung in 'Units\AHNSucheVerdrahtung.pas',
  AHNAdresse in 'Units\AHNAdresse.pas',
  AHNDatenmodul  in 'Units\AHNDatenmodul.pas',
  AHNImportExport  in 'Units\AHNImportExport.pas',
  AHNKindEinfuegen in 'Units\AHNKindEinfuegen.pas',
  AHNBericht5  in 'Units\AHNBericht5.pas',
  AHNGregorianischerKalender  in 'Units\AHNGregorianischerKalender.pas',
  AHNRevolutionskalender  in 'Units\AHNRevolutionskalender.pas',
  AHNSplash  in 'Units\AHNSplash.pas',
  AHNUeber  in 'Units\AHNUeber.pas',
  AHNBrowserOstern in 'Units\AHNBrowserOstern.pas',
  AHNFamiliengrafik in 'Units\AHNFamiliengrafik.pas',
  AHNGrafikoptionen in 'Units\AHNGrafikoptionen.pas',
  AHNVerwandtschaftsgrafik in 'Units\AHNVerwandtschaftsgrafik.pas',
  AHNOrtsliste in 'Units\AHNOrtsliste.pas',
  AHNZentralerBericht in 'Units\AHNZentralerBericht.pas',
  AHNDruckvorschau in 'Units\AHNDruckvorschau.pas',
  AHNFamilienblattParameter in 'Units\AHNFamilienblattParameter.pas',
  AHNGlobaleSuche in 'Units\AHNGlobaleSuche.pas',
  AHNListenParameter in 'Units\AHNListenParameter.pas',
  AHNFokoErstellen in 'Units\AHNFokoErstellen.pas',
  AHNFokoBearbeiten in 'Units\AHNFokoBearbeiten.pas',
  AHNTinyTafelParameter in 'Units\AHNTinyTafelParameter.pas',
  AHNFokoBericht in 'Units\AHNFokoBericht.pas',
  AHNOFBParameter in 'Units\AHNOFBParameter.pas',
  AHNBericht25 in 'Units\AHNBericht25.pas',
  AHNGedcomSchreiben in 'Units\AHNGedcomSchreiben.pas',
  AHNGedcomParameter in 'Units\AHNGedcomParameter.pas',
  AHNNamensliste in 'Units\AHNNamensliste.pas',
  AHNQuellenliste in 'Units\AHNQuellenliste.pas',
  AHNQuelleBearbeiten in 'Units\AHNQuelleBearbeiten.pas',
  AHNFokoFeldauswahl in 'Units\AHNFokoFeldauswahl.pas',
  AHNFamilienblattBilder in 'Units\AHNFamilienblattBilder.pas',
  AHNOrtBearbeiten in 'Units\AHNOrtBearbeiten.pas',
  AHNNamenUmbenennen in 'Units\AHNNamenUmbenennen.pas',
  AHNFokoVergleichParameter in 'Units\AHNFokoVergleichParameter.pas',
  AHNBerufsliste in 'Units\AHNBerufsliste.pas',
  AHNBerufUmbenennen in 'Units\AHNBerufUmbenennen.pas',
  AHNFokoAbkuerzungen in 'Units\AHNFokoAbkuerzungen.pas',
  AHNHofnamenliste in 'Units\AHNHofnamenliste.pas',
  AHNHofnamenUmbenennen in 'Units\AHNHofnamenUmbenennen.pas';

var
  Failures: Integer;
  Checks: Integer;

procedure CheckForm(const AClass: TFormClass);
var
  F: TForm;
begin
  Inc(Checks);
  try
    Application.CreateForm(AClass, F);
    try
      WriteLn('  OK   ', AClass.ClassName, '  (', F.Name, ', ', F.ComponentCount,
              ' components)');
    finally
      F.Free;
    end;
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL ', AClass.ClassName, ': ', E.ClassName, ' - ', E.Message);
    end;
  end;
end;

procedure CheckDataModule;
var
  i, n: Integer;
begin
  Inc(Checks);
  try
    { The global instance is used, because the form resources reference it
      directly ("DataSource = DataModule2.DataSource1"). It also has to
      stay alive for the whole run: a released data module would leave
      those references dangling. }
    Application.CreateForm(TDataModule2, DataModule2);
    n := 0;
    for i := 0 to DataModule2.ComponentCount - 1 do
      if DataModule2.Components[i] is TDataSet then Inc(n);
    WriteLn('  OK   TDataModule2  (', DataModule2.ComponentCount, ' components, ', n, ' datasets)');
    WriteLn('       Table1  =', DataModule2.Table1.TableName, '  (', DataModule2.Table1.FieldCount, ' fields)');
    WriteLn('       Table5  =', DataModule2.Table5.TableName);
    WriteLn('       Table13 =', DataModule2.Table13.TableName);
    WriteLn('       Table20 =', DataModule2.Table20.TableName);
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL TDataModule2: ', E.ClassName, ' - ', E.Message);
    end;
  end;
end;

begin
  Failures := 0;
  Checks := 0;

  { The data has to be in the current directory, the way the program
    expects it. }
  SetCurrentDir(DatenVerzeichnisSetzen);
  { The BDE of Delphi 9 writes its net file into the root of the drive
    when it has no configuration; it belongs next to the data. }
  Session.NetFileDir := DatenVerzeichnis;

  Application.Initialize;
  SplashZeigen;

  WriteLn('Resource stream check:');
  CheckDataModule;
  Inc(Checks);
  try
    with TBilderGalerieFrame.Create(nil) do
    try
      if ComponentCount <> 31 then
        raise Exception.CreateFmt('TBilderGalerieFrame: expected 31 child controls, got %d',
          [ComponentCount]);
      WriteLn('  OK   TBilderGalerieFrame  (', Name, ', ', ComponentCount,
        ' controls)');
    finally
      Free;
    end;
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL TBilderGalerieFrame: ', E.ClassName, ' - ', E.Message);
    end;
  end;
  Inc(Checks);
  try
    with TGeschwisterFrame.Create(nil) do
    try
      if ComponentCount <> 2 then
        raise Exception.CreateFmt('TGeschwisterFrame: expected 2 child controls, got %d',
          [ComponentCount]);
      WriteLn('  OK   TGeschwisterFrame  (', Name, ', ', ComponentCount,
        ' controls)');
    finally
      Free;
    end;
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL TGeschwisterFrame: ', E.ClassName, ' - ', E.Message);
    end;
  end;
  Inc(Checks);
  try
    with TTextFrame.Create(nil) do
    try
      if ComponentCount <> 2 then
        raise Exception.CreateFmt('TTextFrame: expected 2 child controls, got %d',
          [ComponentCount]);
      if not (FindComponent('DBMemo1') is TDBMemo) then
        raise Exception.Create('TTextFrame: DBMemo1 ist kein TDBMemo');
      if not (FindComponent('Label21') is TLabel) then
        raise Exception.Create('TTextFrame: Label21 ist kein TLabel');
      if not Assigned(TDBMemo(FindComponent('DBMemo1')).OnExit) then
        raise Exception.Create('TTextFrame: MemoExit ist nicht verdrahtet');
      WriteLn('  OK   TTextFrame  (', Name, ', ', ComponentCount,
        ' controls)');
    finally
      Free;
    end;
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL TTextFrame: ', E.ClassName, ' - ', E.Message);
    end;
  end;
  Inc(Checks);
  try
    with TSucheFrame.Create(nil) do
    try
      if ComponentCount <> 2 then
        raise Exception.CreateFmt('TSucheFrame: expected 2 child controls, got %d',
          [ComponentCount]);
      if not (FindComponent('DBGrid2') is TDBGrid) then
        raise Exception.Create('TSucheFrame: DBGrid2 ist kein TDBGrid');
      if not (FindComponent('Label27') is TLabel) then
        raise Exception.Create('TSucheFrame: Label27 ist kein TLabel');
      if not Assigned(TDBGrid(FindComponent('DBGrid2')).OnDblClick) then
        raise Exception.Create('TSucheFrame: GridDblClick ist nicht verdrahtet');
      WriteLn('  OK   TSucheFrame  (', Name, ', ', ComponentCount,
        ' controls)');
    finally
      Free;
    end;
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL TSucheFrame: ', E.ClassName, ' - ', E.Message);
    end;
  end;
  Inc(Checks);
  try
    with TAdresseFrame.Create(nil) do
    try
      if ComponentCount <> 30 then
        raise Exception.CreateFmt('TAdresseFrame: expected 30 child controls, got %d',
          [ComponentCount]);
      if not (FindComponent('Panel2') is TPanel) then
        raise Exception.Create('TAdresseFrame: Panel2 ist kein TPanel');
      if not (FindComponent('Label78') is TLabel) then
        raise Exception.Create('TAdresseFrame: Label78 ist kein TLabel');
      if not (FindComponent('DBEdit64') is TDBEdit) then
        raise Exception.Create('TAdresseFrame: DBEdit64 ist kein TDBEdit');
      if not (FindComponent('DBEdit1') is TDBEdit) then
        raise Exception.Create('TAdresseFrame: DBEdit1 ist kein TDBEdit');
      if not Assigned(TComboBox(FindComponent('ComboBox26')).OnExit) then
        raise Exception.Create('TAdresseFrame: OrtExit ist nicht verdrahtet');
      WriteLn('  OK   TAdresseFrame  (', Name, ', ', ComponentCount,
        ' controls)');
    finally
      Free;
    end;
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL TAdresseFrame: ', E.ClassName, ' - ', E.Message);
    end;
  end;
  Inc(Checks);
  try
    with TAuswahlFrame.Create(nil) do
    try
      if ComponentCount <> 8 then
        raise Exception.CreateFmt('TAuswahlFrame: expected 8 child controls, got %d',
          [ComponentCount]);
      if not (FindComponent('panFilter') is TPanel) then
        raise Exception.Create('TAuswahlFrame: panFilter ist kein TPanel');
      if TPanel(FindComponent('panFilter')).Height <> 40 then
        raise Exception.Create('TAuswahlFrame: panFilter ist nicht 40 px hoch');
      if TPanel(FindComponent('panFilter')).Caption <> '' then
        raise Exception.Create('TAuswahlFrame: panFilter.Caption ist nicht leer');
      if not (FindComponent('DBGrid1') is TDBGrid) then
        raise Exception.Create('TAuswahlFrame: DBGrid1 ist kein TDBGrid');
      if not (FindComponent('edtNameOderNummer') is TEdit) then
        raise Exception.Create('TAuswahlFrame: edtNameOderNummer ist kein TEdit');
      if not (FindComponent('edtVornamen') is TEdit) then
        raise Exception.Create('TAuswahlFrame: edtVornamen ist kein TEdit');
      if not (FindComponent('btnSuchen') is TButton) then
        raise Exception.Create('TAuswahlFrame: btnSuchen ist kein TButton');
      if not Assigned(TButton(FindComponent('btnSuchen')).OnClick) then
        raise Exception.Create('TAuswahlFrame: btnSuchenClick ist nicht verdrahtet');
      if not Assigned(TDBGrid(FindComponent('DBGrid1')).OnDblClick) then
        raise Exception.Create('TAuswahlFrame: GridDblClick ist nicht verdrahtet');
      WriteLn('  OK   TAuswahlFrame  (', Name, ', ', ComponentCount,
        ' controls)');
    finally
      Free;
    end;
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL TAuswahlFrame: ', E.ClassName, ' - ', E.Message);
    end;
  end;
  CheckForm(TForm1);
  CheckForm(TForm3);
  CheckForm(TForm4);
  CheckForm(TForm5);
  CheckForm(TForm6);
  CheckForm(TForm7);
  CheckForm(TForm8);
  CheckForm(TForm9);
  CheckForm(TForm10);
  CheckForm(TForm11);
  CheckForm(TForm12);
  CheckForm(TForm13);
  CheckForm(TForm14);
  CheckForm(TForm15);
  CheckForm(TForm16);
  CheckForm(TForm17);
  CheckForm(TForm18);
  CheckForm(TForm19);
  CheckForm(TForm20);
  CheckForm(TForm21);
  CheckForm(TOKBottomDlg);
  CheckForm(TForm23);
  CheckForm(TForm24);
  CheckForm(TForm25);
  CheckForm(TForm26);
  CheckForm(TOKBottomDlg1);
  CheckForm(TForm28);
  CheckForm(TForm29);
  CheckForm(TForm30);
  CheckForm(TForm31);
  CheckForm(TForm32);
  CheckForm(TForm33);
  CheckForm(TForm34);
  CheckForm(TForm35);
  CheckForm(TForm36);
  CheckForm(TForm37);
  CheckForm(TForm38);
  CheckForm(TForm39);
  CheckForm(TForm40);

  WriteLn;
  WriteLn('checks: ', Checks, '  failures: ', Failures);
  if Failures > 0 then
  begin
    WriteLn('RESULT: FAILED');
    Halt(1);
  end;
  WriteLn('RESULT: OK');
end.
