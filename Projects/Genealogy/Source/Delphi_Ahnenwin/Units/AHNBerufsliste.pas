unit AHNBerufsliste;

{-------------------------------------------------------------------------------
  AHNBerufsliste (formerly Unit36) - TForm36, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit36.pas and the original resource
  Source\Projects_AhnenWin\Form36.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, Buttons, StdCtrls, Forms, Controls, Grids, DB;

type
  TForm36 = class(TForm)
  published
    shpTrennlinie: TShape; //2F0
    bbtFertig: TBitBtn; //2F4
    btnSuchen: TButton; //2F8
    chkGenau: TCheckBox; //2FC
    lstBerufe: TListBox; //300
    btnSpeichern: TButton; //304
    procedure lstBerufeClick(Sender: TObject); //005758D8
    procedure FormActivate(Sender: TObject); //005758F0
    procedure btnSpeichernClick(Sender: TObject); //00575A04
    procedure bbtFertigClick(Sender: TObject); //0057522C
    procedure btnSuchenClick(Sender: TObject); //00575254
    procedure lstBerufeDblClick(Sender: TObject); //005757F4
  end;

var
  Form36: TForm36;

implementation

uses
  AHNGlobals, AHNHauptfenster, AHNDatenmodul, AHNBerufUmbenennen, AHNHelpers;

{$R ..\Forms\Berufsliste.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm36.lstBerufeClick(Sender: TObject);
begin
  { The number of the marked occupation is remembered. }
  gIntListIndex36 := lstBerufe.ItemIndex;
end;

procedure TForm36.FormActivate(Sender: TObject);
begin
  { The list of the occupations is filled; the occupation that was marked
    is marked again. }
  if lstBerufe.ItemIndex + 1 > 0 then
    gIntListIndex36 := lstBerufe.ItemIndex;
  lstBerufe.Clear;
  DataModule2.tblBerufe.IndexName := 'ber';
  DataModule2.tblBerufe.First;
  while not DataModule2.tblBerufe.Eof do
  begin
    lstBerufe.Items.Add(DataModule2.tblBerufeOcc.AsString);
    DataModule2.tblBerufe.Next;
  end;
  lstBerufe.ItemIndex := gIntListIndex36;
  { The original uses SetActiveControl, which is private in Delphi 9. }
  lstBerufe.SetFocus;
end;

procedure TForm36.btnSpeichernClick(Sender: TObject);
begin
  { The list of the occupations is written into a text file. }
  Form1.Lb_speich(Form36);
end;

procedure TForm36.bbtFertigClick(Sender: TObject);
begin
  { The list is closed; no occupation is marked any more. }
  gIntListIndex36 := 0;
  lstBerufe.ItemIndex := 0;
  ModalResult := mrCancel;
end;

procedure TForm36.btnSuchenClick(Sender: TObject);
var
  personennummer, zeile, anzahl, i: Integer;
  beruf: string;
  oben: AnsiString;
  gefunden: Boolean;
begin
  { The persons whose occupation is the same as the marked entry of the
    list are collected in the grid of the main form. }
  personennummer := DataModule2.tblPersonenNummer.AsInteger;
  beruf := Copy(lstBerufe.Items[lstBerufe.ItemIndex], 1, 32);
  if beruf <> '' then
  begin
    DataModule2.tblPersonen.DisableControls;

    Form1.BearbeitenFrame.VerwerfeListenSprungdaten;
    anzahl := Form1.BearbeitenFrame.grdListe.RowCount - 1;
    if anzahl >= 0 then
    begin
      Inc(anzahl);
      for i := 0 to anzahl - 1 do
      begin
        Form1.BearbeitenFrame.grdListe.Cells[0, i] := '';
        Form1.BearbeitenFrame.grdListe.Cells[1, i] := '';
        Form1.BearbeitenFrame.grdListe.Cells[2, i] := '';
        Form1.BearbeitenFrame.grdListe.Cells[3, i] := '';
      end;
    end;
    Form1.BearbeitenFrame.grdListe.RowCount := 1;

    DataModule2.tblPersonen.IndexName := 'namgeb';
    DataModule2.tblPersonen.First;
    zeile := 0;
    while not DataModule2.tblPersonen.Eof do
    begin
      oben := UmlautObercase(DataModule2.tblPersonenBeruf.AsString);
      gefunden := Pos(oben, beruf) > 0;
      if chkGenau.Checked then
        gefunden := beruf = DataModule2.tblPersonenBeruf.AsString;
      if gefunden then
      begin
        Form1.BearbeitenFrame.grdListe.Cells[1, zeile] := 'Beruf: ' + beruf;
        Inc(zeile);
        Form1.BearbeitenFrame.grdListe.Visible := True;
        Form1.BearbeitenFrame.grdListe.RowCount := Form1.BearbeitenFrame.grdListe.RowCount + 1;
        Form1.BearbeitenFrame.grdListe.Cells[0, zeile] := IntToStr(DataModule2.tblPersonenNummer.AsInteger);
        Form1.BearbeitenFrame.SetzeListenSprungnummer(zeile, DataModule2.tblPersonenNummer.AsInteger);
        Form1.BearbeitenFrame.grdListe.Cells[1, zeile] := DataModule2.tblPersonenName.AsString + ' ' +
          DataModule2.tblPersonenVornamen.AsString;
        if Trim(DataModule2.tblPersonenGebjahr.AsString) <> '' then
          Form1.BearbeitenFrame.grdListe.Cells[2, zeile] := '* ' + DataModule2.tblPersonenGebjahr.AsString
        else if Trim(DataModule2.tblPersonenTaufjahr.AsString) <> '' then
          Form1.BearbeitenFrame.grdListe.Cells[2, zeile] := '~ ' + DataModule2.tblPersonenTaufjahr.AsString;
        if Trim(DataModule2.tblPersonenStjahr.AsString) <> '' then
          Form1.BearbeitenFrame.grdListe.Cells[3, zeile] := '+ ' + DataModule2.tblPersonenStjahr.AsString;
      end;
      DataModule2.tblPersonen.Next;
    end;

    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([personennummer]);
    DataModule2.tblPersonen.EnableControls;
    Close;
  end;
end;

procedure TForm36.lstBerufeDblClick(Sender: TObject);
begin
  { The occupation that was clicked is taken over; the dialog for the
    occupation is shown. }
  gStrListIndex36 := lstBerufe.Items[lstBerufe.ItemIndex];
  Form37.lblAktuellerBeruf.Caption := 'Aktueller Beruf :    ' + gStrListIndex36;
  Form37.edtNeuerBeruf.Text := gStrListIndex36;
  Form37.Show;
end;


end.
