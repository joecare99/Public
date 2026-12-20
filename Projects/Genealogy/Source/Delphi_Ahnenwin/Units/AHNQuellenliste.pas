unit AHNQuellenliste;

{-------------------------------------------------------------------------------
  AHNQuellenliste (formerly Unit29) - TForm29, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit29.pas and the original resource
  Source\Projects_AhnenWin\Form29.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, ExtCtrls, Buttons, Forms, Controls, Grids, DB;

type
  TForm29 = class(TForm)
  published
    btnSuchen: TButton; //2F0
    chkGenau: TCheckBox; //2F4
    lstQuellen: TListBox; //2F8
    shpTrennlinie: TShape; //2FC
    sbtFertig: TSpeedButton; //300
    btnSpeichern: TButton; //304
    procedure lstQuellenClick(Sender: TObject); //0056223C
    procedure sbtFertigClick(Sender: TObject); //00562254
    procedure btnSpeichernClick(Sender: TObject); //0056227C
    procedure btnSuchenClick(Sender: TObject); //00561434
    procedure lstQuellenDblClick(Sender: TObject); //00562060
    procedure FormActivate(Sender: TObject); //00562128
  end;

var
  Form29: TForm29;

implementation

uses
  AHNGlobals, AHNHauptfenster, AHNDatenmodul, AHNQuelleBearbeiten;

{$R ..\Forms\Quellenliste.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm29.lstQuellenClick(Sender: TObject);
begin
  { The number of the marked source is remembered. }
  gListBoxIndex := lstQuellen.ItemIndex;
end;

procedure TForm29.sbtFertigClick(Sender: TObject);
begin
  { The list is closed; no source is marked any more. }
  gListBoxIndex := 0;
  lstQuellen.ItemIndex := 0;
  ModalResult := mrCancel;
end;

procedure TForm29.btnSpeichernClick(Sender: TObject);
begin
  { The list of the sources is written into a text file. }
  Form1.Lb_speich(Form29);
end;

procedure TForm29.btnSuchenClick(Sender: TObject);
begin
  { Die Liste der Quellen in eine Datei schreiben. }
  Form1.Lb_speich(Form29);
end;

procedure TForm29.lstQuellenDblClick(Sender: TObject);
begin
  if (lstQuellen.ItemIndex < 0) or
    (lstQuellen.ItemIndex >= lstQuellen.Items.Count) then Exit;
  { The source that was clicked is taken over; the dialog for the source
    is shown. }
  gListBoxAuswahl := lstQuellen.Items[lstQuellen.ItemIndex];
  Form30.lblWert3.Caption := 'Aktuelle Quelle: ' + gListBoxAuswahl;
  Form1.OrtEingabe.RegistriereOrtsfeld(Form30.dbeStandort);
  Form30.dbeStandort.OnExit := Form1.OrtEingabe.OrtsvorschlagVerlassen;
  Form30.ShowModal;
end;

procedure TForm29.FormActivate(Sender: TObject);
begin
  { The list of the sources is filled; the source that was marked is
    marked again. }
  if lstQuellen.ItemIndex + 1 > 0 then
    gListBoxIndex := lstQuellen.ItemIndex;
  lstQuellen.Clear;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  DataModule2.tblGedcomQuellenTitel.First;
  while not DataModule2.tblGedcomQuellenTitel.Eof do
  begin
    lstQuellen.Items.Add(DataModule2.tblGedcomQuellenTitelTitel.AsString);
    DataModule2.tblGedcomQuellenTitel.Next;
  end;
  lstQuellen.ItemIndex := gListBoxIndex;
  { The original uses SetActiveControl, which is private in Delphi 9. }
  lstQuellen.SetFocus;
end;


end.
