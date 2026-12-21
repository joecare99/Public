unit AHNNamensliste;

{-------------------------------------------------------------------------------
  AHNNamensliste (formerly Unit28) - TForm28, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit28.pas and the original resource
  Source\Projects_AhnenWin\Form28.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Buttons, ExtCtrls, StdCtrls, Forms, Controls, Grids, DB;

type
  TForm28 = class(TForm)
  published
    bbtFertig: TBitBtn; //2F0
    shpTrennlinie: TShape; //2F4
    btnSuchen: TButton; //2F8
    chkGenau: TCheckBox; //2FC
    lstNamen: TListBox; //300
    btnSpeichern: TButton; //304
    procedure FormActivate(Sender: TObject); //005749AC
    procedure lstNamenClick(Sender: TObject); //00574AA0
    procedure btnSpeichernClick(Sender: TObject); //00574AB8
    procedure lstNamenDblClick(Sender: TObject); //005748EC
    procedure bbtFertigClick(Sender: TObject); //00574124
    procedure btnSuchenClick(Sender: TObject); //00574220
    procedure lstNamenKeyPress(Sender: TObject; var Key: Char); //005747C0
  end;

var
  Form28: TForm28;

implementation

uses
  Dialogs, AHNGlobals, AHNHauptfenster, AHNDatenmodul, AHNNamenUmbenennen, AHNHelpers;

{$R ..\Forms\Namensliste.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm28.FormActivate(Sender: TObject);
begin
  { The list of the names is filled; the name that was marked is marked
    again. }
  if lstNamen.ItemIndex + 1 > 0 then
    gIntListIndex28 := lstNamen.ItemIndex;
  lstNamen.Clear;
  DataModule2.tblNachnamen.First;
  while not DataModule2.tblNachnamen.Eof do
  begin
    lstNamen.Items.Add(DataModule2.tblNachnamenName.AsString);
    DataModule2.tblNachnamen.Next;
  end;
  lstNamen.ItemIndex := gIntListIndex28;
  { The original uses SetActiveControl, which is private in Delphi 9. }
  lstNamen.SetFocus;
end;

procedure TForm28.lstNamenClick(Sender: TObject);
begin
  { The number of the marked name is remembered. }
  gIntListIndex28 := lstNamen.ItemIndex;
end;

procedure TForm28.btnSpeichernClick(Sender: TObject);
begin
  { The list of the names is written into a text file. }
  Form1.Lb_speich(Form28);
end;

procedure TForm28.lstNamenDblClick(Sender: TObject);
begin
  { The name that was clicked is taken over; the dialog for the name is
    shown. }
  gStrListAuswahl28 := lstNamen.Items[gIntListIndex28];
  Form34.lblAktuellerName.Caption := 'Aktueller Name: ' + gStrListAuswahl28;
  Form34.Show;
end;

procedure TForm28.bbtFertigClick(Sender: TObject);
begin
  { A new name is created: the list gets a blank entry at the end. }
  DataModule2.tblNachnamen.Last;
  DataModule2.tblNachnamen.First;
  if Trim(DataModule2.tblNachnamenName.AsString) <> '' then
  begin
    DataModule2.tblNachnamen.Append;
    DataModule2.tblNachnamenName.AsString := ' ';
    DataModule2.tblNachnamen.Post;
  end;
  gIntListIndex28 := 0;
  lstNamen.ItemIndex := 0;
  ModalResult := mrCancel;
end;

procedure TForm28.btnSuchenClick(Sender: TObject);
var
  personennummer, zeile, anzahl, i: Integer;
  name: string;
  oben: AnsiString;
  gefunden: Boolean;
begin
  { The persons whose name is the same as the marked entry of the list are
    collected in the grid of the main form.  The first row of the grid
    shows the name that was searched for. }
  personennummer := DataModule2.tblPersonenNummer.AsInteger;
  name := Copy(lstNamen.Items[lstNamen.ItemIndex], 1, 32);
  if name <> '' then
  begin
    DataModule2.tblPersonen.DisableControls;

    { The grid is cleared. }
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
      oben := UmlautObercase(DataModule2.tblPersonenName.AsString);
      gefunden := Pos(oben, name) > 0;
      if chkGenau.Checked then
        gefunden := name = DataModule2.tblPersonenName.AsString;
      if gefunden then
      begin
        Form1.BearbeitenFrame.grdListe.Cells[1, zeile] := 'Name: ' + name;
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

procedure TForm28.lstNamenKeyPress(Sender: TObject; var Key: Char);
begin
  { The return key has the same effect as a double click. }
  if Key = #13 then
  begin
    gStrListAuswahl28 := lstNamen.Items[lstNamen.ItemIndex];
    if Trim(gStrListAuswahl28) = '' then
    begin
      ShowMessage('Der leere Eintrag kann nicht ge' + #228 + 'ndert werden.');
      Exit;
    end;
    Form34.lblAktuellerName.Caption := 'Aktueller Name: ' + gStrListAuswahl28;
    Form34.Show;
  end;
end;


end.
