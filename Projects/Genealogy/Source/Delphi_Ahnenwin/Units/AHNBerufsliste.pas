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
  SysUtils, Classes, ExtCtrls, Buttons, StdCtrls, Forms, Controls, Grids, DB,
  AHNPersonenDaten;

type
  TForm36 = class(TForm)
  private
    FSuchberuf: string;
    FSuchzeile: Integer;
    FGenau: Boolean;
    function PruefeBeruf(const AWert: string): Boolean;
    procedure ZeigePerson(const ATreffer: TPersonenSuchtreffer);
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
  AHNGlobals, AHNHauptfenster, AHNDatenmodul, AHNBerufUmbenennen,
  AHNBerufsfilter;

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
  DataModule2.LeseBerufsliste(lstBerufe.Items);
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

function TForm36.PruefeBeruf(const AWert: string): Boolean;
begin
  Result := BerufPasst(AWert, FSuchberuf, FGenau);
end;

procedure TForm36.ZeigePerson(const ATreffer: TPersonenSuchtreffer);
begin
  Form1.BearbeitenFrame.grdListe.Cells[1, FSuchzeile] := 'Beruf: ' + FSuchberuf;
  Inc(FSuchzeile);
  Form1.BearbeitenFrame.grdListe.Visible := True;
  Form1.BearbeitenFrame.grdListe.RowCount :=
    Form1.BearbeitenFrame.grdListe.RowCount + 1;
  Form1.BearbeitenFrame.grdListe.Cells[0, FSuchzeile] := IntToStr(ATreffer.Nummer);
  Form1.BearbeitenFrame.SetzeListenSprungnummer(FSuchzeile, ATreffer.Nummer);
  Form1.BearbeitenFrame.grdListe.Cells[1, FSuchzeile] :=
    ATreffer.Name + ' ' + ATreffer.Vornamen;
  if Trim(ATreffer.Gebjahr) <> '' then
    Form1.BearbeitenFrame.grdListe.Cells[2, FSuchzeile] := '* ' + ATreffer.Gebjahr
  else if Trim(ATreffer.Taufjahr) <> '' then
    Form1.BearbeitenFrame.grdListe.Cells[2, FSuchzeile] := '~ ' + ATreffer.Taufjahr;
  if Trim(ATreffer.Stjahr) <> '' then
    Form1.BearbeitenFrame.grdListe.Cells[3, FSuchzeile] := '+ ' + ATreffer.Stjahr;
end;

procedure TForm36.btnSuchenClick(Sender: TObject);
var
  anzahl, i: Integer;
begin
  FSuchberuf := Copy(lstBerufe.Items[lstBerufe.ItemIndex], 1, 32);
  if FSuchberuf <> '' then
  begin
    FGenau := chkGenau.Checked;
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

    FSuchzeile := 0;
    DataModule2.ScanneBerufspersonen(PruefeBeruf, ZeigePerson);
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
