program StreamCheck;

{-------------------------------------------------------------------------------
  StreamCheck - verifies that every reconstructed form and the data module
  stream from their DFM resources without raising an exception.

  This is the acceptance test for the resource half of the reconstruction:
  It reads the DFMs with VCL streaming and checks selected components and
  bindings; it does not exercise the production form lifecycle.

  Run: StreamCheck.exe <isoliertes Datenverzeichnis>
  Exit code 0 = all resources streamed, 1 = at least one failed,
  2 = invalid test directory.
-------------------------------------------------------------------------------}

{$APPTYPE CONSOLE}

uses
  Windows, SysUtils, Classes, Forms, Controls, StdCtrls, Buttons, DBCtrls, ExtCtrls, Grids, DBGrids, Graphics, DB, DBTables, DBCommon,
  AHNStart in 'Units\AHNStart.pas',
  AHNHauptfenster  in 'Units\AHNHauptfenster.pas',
  AHNBearbeiten in 'Units\AHNBearbeiten.pas',
  AHNDetails in 'Units\AHNDetails.pas',
  AHNPersonenEntwurfVM in 'ViewModels\AHNPersonenEntwurfVM.pas',
  AHNBilderGalerie in 'Units\AHNBilderGalerie.pas',
  AHNGeschwister in 'Units\AHNGeschwister.pas',
  AHNText in 'Units\AHNText.pas',
  AHNSuche in 'Units\AHNSuche.pas',
  AHNAuswahl in 'Units\AHNAuswahl.pas',
  AHNAuswahlAktionen in 'Units\AHNAuswahlAktionen.pas',
  AHNAuswahlVM in 'ViewModels\AHNAuswahlVM.pas',
  AHNEhe in 'Units\AHNEhe.pas',
  AHNEheVM in 'Units\AHNEheVM.pas',
  AHNEheSignale in 'Units\AHNEheSignale.pas',
  AHNEheVerdrahtung in 'Units\AHNEheVerdrahtung.pas',
  AHNEreignisListe in 'Units\AHNEreignisListe.pas',
  AHNSucheAktionen in 'Units\AHNSucheAktionen.pas',
  AHNAdresse in 'Units\AHNAdresse.pas',
  AHNDatenmodul  in 'Units\AHNDatenmodul.pas',
  AHNImportExport  in 'Units\AHNImportExport.pas',
  AHNKindEinfuegen in 'Units\AHNKindEinfuegen.pas',
  AHNGregorianischerKalender  in 'Units\AHNGregorianischerKalender.pas',
  AHNRevolutionskalender  in 'Units\AHNRevolutionskalender.pas',
  AHNSplash  in 'Units\AHNSplash.pas',
  AHNUeber  in 'Units\AHNUeber.pas',
  AHNBrowserOstern in 'Units\AHNBrowserOstern.pas',
  AHNFamiliengrafik in 'Units\AHNFamiliengrafik.pas',
  AHNGrafikoptionen in 'Units\AHNGrafikoptionen.pas',
  AHNVerwandtschaftsgrafik in 'Units\AHNVerwandtschaftsgrafik.pas',
  AHNOrtsliste in 'Units\AHNOrtsliste.pas',
  AHNDruckvorschau in 'Units\AHNDruckvorschau.pas',
  AHNFamilienblattParameter in 'Units\AHNFamilienblattParameter.pas',
  AHNGlobaleSuche in 'Units\AHNGlobaleSuche.pas',
  AHNListenParameter in 'Units\AHNListenParameter.pas',
  AHNFokoErstellen in 'Units\AHNFokoErstellen.pas',
  AHNFokoBearbeiten in 'Units\AHNFokoBearbeiten.pas',
  AHNTinyTafelParameter in 'Units\AHNTinyTafelParameter.pas',
  AHNOFBParameter in 'Units\AHNOFBParameter.pas',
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
  FrameHost: TForm;

function IsEmptyDirectory(const ADirectory: string): Boolean;
var
  Search: TSearchRec;
  Status: Integer;
begin
  Result := False;
  if not DirectoryExists(ADirectory) then
    Exit;
  Status := FindFirst(IncludeTrailingPathDelimiter(ADirectory) + '*',
    faAnyFile, Search);
  if Status <> 0 then
    Exit;
  try
    while Status = 0 do
    begin
      if (Search.Name <> '.') and (Search.Name <> '..') then
        Exit;
      Status := FindNext(Search);
    end;
    Result := Status = ERROR_NO_MORE_FILES;
  finally
    FindClose(Search);
  end;
end;

procedure CheckClosedDataSets;
var
  I: Integer;
begin
  if DataModule2 = nil then
    raise Exception.Create('DataModule2 is missing');
  for I := 0 to DataModule2.ComponentCount - 1 do
    if (DataModule2.Components[I] is TDataSet) and
       TDataSet(DataModule2.Components[I]).Active then
      raise Exception.CreateFmt('dataset %s is unexpectedly open',
        [DataModule2.Components[I].Name]);
end;

procedure CheckForm(const AClass: TFormClass);
var
  F: TForm;
begin
  Inc(Checks);
  try
    F := AClass.CreateNew(nil);
    try
      if not InitInheritedComponent(F, TForm) then
        raise Exception.CreateFmt('resource not found for %s', [AClass.ClassName]);
      CheckClosedDataSets;
      if AClass = TForm1 then
      begin
        if not Assigned(F.OnCreate) then
          raise Exception.Create('TForm1.OnCreate is not bound');
        if TForm1(F).BearbeitenFrame = nil then
          raise Exception.Create('TForm1.BearbeitenFrame is missing');
        if (DataModule2.qryAdoptiveltern = nil) or
           (DataModule2.qryAdoptiveltern.DataSource <> DataModule2.dscPersonen) then
          raise Exception.Create('Adoption query data source is not bound');
      end;
      WriteLn('  OK   ', AClass.ClassName, '  (', F.Name, ', ', F.ComponentCount,
              ' components)');
    finally
      F.OnDestroy := nil;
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
    CheckClosedDataSets;
    n := 0;
    for i := 0 to DataModule2.ComponentCount - 1 do
      if DataModule2.Components[i] is TDataSet then Inc(n);
    WriteLn('  OK   TDataModule2  (', DataModule2.ComponentCount, ' components, ', n, ' datasets)');
    WriteLn('       Table1  =', DataModule2.tblPersonen.TableName, '  (', DataModule2.tblPersonen.FieldCount, ' fields)');
    WriteLn('       Table5  =', DataModule2.tblEhen.TableName);
    WriteLn('       Table13 =', DataModule2.tblOrte.TableName);
    WriteLn('       Table20 =', DataModule2.tblFokoMitglieder.TableName);
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL TDataModule2: ', E.ClassName, ' - ', E.Message);
    end;
  end;
end;

type
  TPersonenFrameClass = class of TFrame;

procedure CheckPersonenFrame(AClass: TPersonenFrameClass; AComponentCount: Integer);
var
  Frame: TFrame;
  I: Integer;
  ListenSchliessenGefunden: Boolean;
begin
  Inc(Checks);
  try
    Frame := AClass.Create(nil);
    try
      if Frame.ComponentCount <> AComponentCount then
        raise Exception.CreateFmt('expected %d components, got %d',
          [AComponentCount, Frame.ComponentCount]);
      if Frame is TBearbeitenFrame then
      begin
        ListenSchliessenGefunden := False;
        for I := 0 to Frame.ComponentCount - 1 do
          if (Frame.Components[I] is TSpeedButton) and
             (TSpeedButton(Frame.Components[I]).Parent =
               TBearbeitenFrame(Frame).grdListe) and
             (TSpeedButton(Frame.Components[I]).Caption = 'X') and
             Assigned(TSpeedButton(Frame.Components[I]).OnClick) then
            ListenSchliessenGefunden := True;
        if not ListenSchliessenGefunden then
          raise Exception.Create('TBearbeitenFrame: Listen-Schliessen fehlt');
        with TBearbeitenFrame(Frame) do
          if (pnlAdoptiveltern = nil) or (chkAdoptionZeitfilter = nil) or
             (dbgPersonen.Parent <> pnlAdoptiveltern) or
             (chkAdoptionZeitfilter.Parent <> pnlAdoptiveltern) or
             not chkAdoptionZeitfilter.Checked or pnlAdoptiveltern.Visible then
            raise Exception.Create('TBearbeitenFrame: Adoptionsfilter ungueltig');
      end;
      WriteLn('  OK   ', AClass.ClassName, '  (', Frame.Name, ', ',
        Frame.ComponentCount, ' components)');
    finally
      Frame.Free;
    end;
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL ', AClass.ClassName, ': ', E.ClassName, ' - ', E.Message);
    end;
  end;
end;

begin
  if (ParamCount <> 1) or not IsEmptyDirectory(ParamStr(1)) then
  begin
    WriteLn('Usage: StreamCheck.exe <empty isolated test directory>');
    Halt(2);
  end;
  Failures := 0;
  Checks := 0;

  { Keep BDE work files in the caller's empty test directory. }
  if not SetCurrentDir(DatenVerzeichnis) then
  begin
    WriteLn('Cannot enter test directory: ', DatenVerzeichnis);
    Halt(2);
  end;
  { The BDE of Delphi 9 writes its net file into the root of the drive
    when it has no configuration; it belongs next to the data. }
  Session.NetFileDir := DatenVerzeichnis;

  Application.Initialize;
  { In a console application VCL does not create its usual hidden window.
    Frames need one while their controls are streamed. }
  FrameHost := TForm.CreateNew(nil);
  try
  Application.Handle := FrameHost.Handle;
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
      if ComponentCount <> 5 then
        raise Exception.CreateFmt('TGeschwisterFrame: expected 5 child components, got %d',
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
      if ComponentCount <> 3 then
        raise Exception.CreateFmt('TTextFrame: expected 3 components, got %d',
          [ComponentCount]);
      if not (FindComponent('dbmKommentar') is TDBMemo) then
        raise Exception.Create('TTextFrame: dbmKommentar ist kein TDBMemo');
      if not (FindComponent('lblTextTitel') is TLabel) then
        raise Exception.Create('TTextFrame: lblTextTitel ist kein TLabel');
      if not Assigned(dbmKommentar.OnExit) then
        raise Exception.Create('TTextFrame: dbmKommentarExit ist nicht verdrahtet');
      if (dscKommentar = nil) or (dbmKommentar.DataSource <> dscKommentar) or
         (dbmKommentar.DataField <> 'Kommentar') then
        raise Exception.Create('TTextFrame: lokale Kommentar-Bindung fehlt');
      WriteLn('  OK   TTextFrame  (', Name, ', ', ComponentCount,
        ' components)');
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
      if ComponentCount <> 3 then
        raise Exception.CreateFmt('TSucheFrame: expected 3 components, got %d',
          [ComponentCount]);
      if not (FindComponent('grdSuchtreffer') is TDBGrid) then
        raise Exception.Create('TSucheFrame: grdSuchtreffer ist kein TDBGrid');
      if not (FindComponent('lblSuchTitel') is TLabel) then
        raise Exception.Create('TSucheFrame: lblSuchTitel ist kein TLabel');
      if not (FindComponent('dscSuche') is TDataSource) then
        raise Exception.Create('TSucheFrame: dscSuche fehlt');
      if (grdSuchtreffer.DataSource <> dscSuche) or
         not Assigned(grdSuchtreffer.OnDblClick) then
        raise Exception.Create('TSucheFrame: lokale Bindung/OnDblClick fehlt');
      WriteLn('  OK   TSucheFrame  (', Name, ', ', ComponentCount,
        ' components)');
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
      if ComponentCount <> 31 then
        raise Exception.CreateFmt('TAdresseFrame: expected 31 components, got %d',
          [ComponentCount]);
      if not (FindComponent('panAdresse') is TPanel) then
        raise Exception.Create('TAdresseFrame: panAdresse ist kein TPanel');
      if not (FindComponent('lblAdresseTitel') is TLabel) then
        raise Exception.Create('TAdresseFrame: lblAdresseTitel ist kein TLabel');
      if (dbeAnschrift1 = nil) or (dbeTelefon = nil) or (dscAdresse = nil) or
         (dbeAnschrift1.DataSource <> dscAdresse) or (dbeTelefon.DataSource <> dscAdresse) then
        raise Exception.Create('TAdresseFrame: lokale Adressbindung fehlt');
      if (cmbAdressort = nil) or not Assigned(cmbAdressort.OnExit) then
        raise Exception.Create('TAdresseFrame: cmbAdressortExit ist nicht verdrahtet');
      WriteLn('  OK   TAdresseFrame  (', Name, ', ', ComponentCount,
        ' components)');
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
      if ComponentCount <> 9 then
        raise Exception.CreateFmt('TAuswahlFrame: expected 9 child controls, got %d',
          [ComponentCount]);
      if not (FindComponent('panFilter') is TPanel) then
        raise Exception.Create('TAuswahlFrame: panFilter ist kein TPanel');
      if TPanel(FindComponent('panFilter')).Height <> 40 then
        raise Exception.Create('TAuswahlFrame: panFilter ist nicht 40 px hoch');
      if TPanel(FindComponent('panFilter')).Caption <> '' then
        raise Exception.Create('TAuswahlFrame: panFilter.Caption ist nicht leer');
      if not (FindComponent('dbgPersonen') is TDBGrid) then
        raise Exception.Create('TAuswahlFrame: DBGrid1 ist kein TDBGrid');
      if not (FindComponent('dscAuswahl') is TDataSource) then
        raise Exception.Create('TAuswahlFrame: dscAuswahl ist keine TDataSource');
      if TDBGrid(FindComponent('dbgPersonen')).DataSource <>
        TDataSource(FindComponent('dscAuswahl')) then
        raise Exception.Create('TAuswahlFrame: Grid bindet nicht an dscAuswahl');
      if not (FindComponent('edtNameOderNummer') is TEdit) then
        raise Exception.Create('TAuswahlFrame: edtNameOderNummer ist kein TEdit');
      if not (FindComponent('edtVornamen') is TEdit) then
        raise Exception.Create('TAuswahlFrame: edtVornamen ist kein TEdit');
      if not (FindComponent('btnSuchen') is TButton) then
        raise Exception.Create('TAuswahlFrame: btnSuchen ist kein TButton');
      if not Assigned(TButton(FindComponent('btnSuchen')).OnClick) then
        raise Exception.Create('TAuswahlFrame: btnSuchenClick ist nicht verdrahtet');
      if not Assigned(TDBGrid(FindComponent('dbgPersonen')).OnDblClick) then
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
  Inc(Checks);
  try
    with TEheFrame.Create(nil) do
    try
      if ComponentCount <> 38 then
        raise Exception.CreateFmt('TEheFrame: expected 38 components, got %d',
          [ComponentCount]);
      if not (FindComponent('grdPartner') is TStringGrid) then
        raise Exception.Create('TEheFrame: grdPartner ist kein TStringGrid');
      if not Assigned(grdPartner.OnClick) then
        raise Exception.Create('TEheFrame: grdPartnerClick ist nicht verdrahtet');
      if (dscEhe = nil) or (dbeHtag.DataSource <> dscEhe) then
        raise Exception.Create('TEheFrame: lokale dscEhe-Bindung fehlt');
      if not (FindComponent('lblWert67') is TLabel) then
        raise Exception.Create('TEheFrame: Label67 ist kein TLabel');
      if not (FindComponent('cmbWert20') is TComboBox) then
        raise Exception.Create('TEheFrame: Ort-Kombo fehlt');
      if not (FindComponent('cmbWert23') is TComboBox) then
        raise Exception.Create('TEheFrame: Quellen-Kombo fehlt');
      WriteLn('  OK   TEheFrame  (', Name, ', ', ComponentCount,
        ' components)');
    finally
      Free;
    end;
  except
    on E: Exception do
    begin
      Inc(Failures);
      WriteLn('  FAIL TEheFrame: ', E.ClassName, ' - ', E.Message);
    end;
  end;
  CheckPersonenFrame(TBearbeitenFrame, 78);
  CheckPersonenFrame(TDetailsFrame, 87);
  CheckForm(TForm1);
  CheckForm(TForm3);
  CheckForm(TForm4);
  CheckForm(TForm6);
  CheckForm(TForm7);
  CheckForm(TForm8);
  CheckForm(TForm9);
  CheckForm(TForm10);
  CheckForm(TForm11);
  CheckForm(TForm12);
  CheckForm(TForm13);
  CheckForm(TForm14);
  CheckForm(TDruckvorschauForm);
  CheckForm(TForm17);
  CheckForm(TForm18);
  CheckForm(TForm19);
  CheckForm(TForm20);
  CheckForm(TForm21);
  CheckForm(TOKBottomDlg);
  CheckForm(TForm24);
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
  finally
    Application.Handle := 0;
    FrameHost.Free;
  end;
  if Failures > 0 then
  begin
    WriteLn('RESULT: FAILED');
    Halt(1);
  end;
  WriteLn('RESULT: OK');
end.
