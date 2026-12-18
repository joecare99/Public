unit AHNQuelleBearbeiten;

{-------------------------------------------------------------------------------
  AHNQuelleBearbeiten (formerly Unit30) - TForm30, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit30.pas and the original resource
  Source\Projects_AhnenWin\Form30.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, ExtCtrls, Buttons, DBCtrls, Forms, Controls, Grids, DB, Windows, Messages,
  AHNGlobals, AHNDatenmodul;

type
  TForm30 = class(TForm)
  published
    lblNeueQuelle: TLabel; //2F0
    shpWert1: TShape; //2F4
    shpWert2: TShape; //2F8
    lblAllegleichlautendenQuellenwe: TLabel; //2FC
    lblWert3: TLabel; //300
    bbtAbbruch: TBitBtn; //304
    bbtFertig: TBitBtn; //308
    shpWert3: TShape; //30C
    dbeTitel: TDBEdit; //310
    lblAbk: TLabel; //314
    dbeAbk: TDBEdit; //318
    lblEreignis: TLabel; //31C
    dbeEreig: TDBEdit; //320
    lblVon: TLabel; //324
    lblBis: TLabel; //328
    dbeVon: TDBEdit; //32C
    dbeBis: TDBEdit; //330
    lblStandort: TLabel; //334
    dbeStandort: TDBComboBox; //338
    lblWert9: TLabel; //33C
    dbmPubl: TDBMemo; //340
    lblRep: TLabel; //344
    dbeRep: TDBEdit; //348
    lblBemerkung: TLabel; //34C
    dbmBem: TDBMemo; //350
    lblBestand: TLabel; //354
    dbeBestand: TDBEdit; //358
    lblMedium: TLabel; //35C
    dbeMed: TDBEdit; //360
    shpWert4: TShape; //364
    lblWert15: TLabel; //368
    lblWert16: TLabel; //36C
    lblWert17: TLabel; //370
    lblWert18: TLabel; //374
    lblWert19: TLabel; //378
    lblWert20: TLabel; //37C
    lblWert21: TLabel; //380
    lblWert23: TLabel; //384
    lblWert24: TLabel; //388
    lblWert25: TLabel; //38C
    lblWert26: TLabel; //390
    lblBeispiele: TLabel; //394
    procedure FormKeyPress(Sender: TObject; var Key: Char); //00560EA8
    procedure FormShow(Sender: TObject); //00560EC8
    procedure bbtAbbruchClick(Sender: TObject); //005601E8
    procedure bbtFertigClick(Sender: TObject); //005601F4
  end;

var
  Form30: TForm30;

implementation

{$R ..\Forms\QuelleBearbeiten.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm30.FormKeyPress(Sender: TObject; var Key: Char);
begin
  { The return key is passed on to the form. }
  if Key = #13 then
  begin
    Key := #0;
    PostMessage(Handle, WM_KEYDOWN, VK_RETURN, 0);
  end;
end;

procedure TForm30.FormShow(Sender: TObject);
begin
  { Die gewählte Quelle aus der Liste von Form29 anzeigen. }
  DataModule2.tblGedcomQuellenTitel.FindKey([gListBoxAuswahl]);
  lblWert15.Caption := 'Matrikel Tegernsee';
  lblWert16.Caption := 'Matr.Tegernsee';
  lblWert17.Caption := 'Taufen - Trauungen - Sterbef' + #228 + 'lle';
  lblWert18.Caption := '1756';
  lblWert19.Caption := '1798';
  lblWert20.Caption := 'AEM M' + #252 + 'nchen';
  lblWert21.Caption := 'Erzbistum M' + #252 + 'nchen-Freising';
  lblWert23.Caption := '[Adresse des Archivs]';
  lblWert24.Caption := 'kann im Lesesaal eingesehen werden;' + #13 + #10 +
    'fotografieren nicht erlaubt; Mi...';
  lblWert25.Caption := 'Pfr. Tegernsee Bd. 12';
  lblWert26.Caption := 'Buch - Microfiche - Microfilm';
end;

procedure TForm30.bbtAbbruchClick(Sender: TObject);
begin
  Close;
end;

procedure TForm30.bbtFertigClick(Sender: TObject);
begin
  { Wenn im Bearbeite- oder Einfuegemodus: Datensatz speichern }
  if DataModule2.tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
    DataModule2.tblGedcomQuellenTitel.Post;

  { Quelle suchen oder neu anlegen }
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';

  if DataModule2.tblGedcomQuellenTitel.FindKey([gListBoxAuswahl]) then
  begin
    if DataModule2.tblGedcomQuellenTitelTitel.AsString <> dbeTitel.Text then
      DataModule2.tblGedcomQuellenTitel.Delete;
    DataModule2.tblGedcomQuellenTitel.Edit;
  end
  else
  begin
    DataModule2.tblGedcomQuellenTitel.Append;
    DataModule2.tblGedcomQuellenTitelTitel.AsString := gListBoxAuswahl;
  end;

  { Leere Textfelder aus DBEdit1 fuellen }
  if DataModule2.tblGedcomQuellenTitelAbk.AsString = '' then
    DataModule2.tblGedcomQuellenTitelAbk.AsString := dbeTitel.Text;
  if DataModule2.tblGedcomQuellenTitelEreig.AsString = '' then
    DataModule2.tblGedcomQuellenTitelEreig.AsString := dbeTitel.Text;
  if DataModule2.tblGedcomQuellenTitelVon.AsString = '' then
    DataModule2.tblGedcomQuellenTitelVon.AsString := dbeTitel.Text;
  if DataModule2.tblGedcomQuellenTitelBis.AsString = '' then
    DataModule2.tblGedcomQuellenTitelBis.AsString := dbeTitel.Text;
  if DataModule2.tblGedcomQuellenTitelStandort.AsString = '' then
    DataModule2.tblGedcomQuellenTitelStandort.AsString := dbeTitel.Text;
  if DataModule2.tblGedcomQuellenTitelPubl.AsString = '' then
    DataModule2.tblGedcomQuellenTitelPubl.AsString := dbeTitel.Text;
  if DataModule2.tblGedcomQuellenTitelRep.AsString = '' then
    DataModule2.tblGedcomQuellenTitelRep.AsString := dbeTitel.Text;
  if DataModule2.tblGedcomQuellenTitelBem.AsString = '' then
    DataModule2.tblGedcomQuellenTitelBem.AsString := dbeTitel.Text;
  if DataModule2.tblGedcomQuellenTitelBestand.AsString = '' then
    DataModule2.tblGedcomQuellenTitelBestand.AsString := dbeTitel.Text;
  if DataModule2.tblGedcomQuellenTitelMed.AsString = '' then
    DataModule2.tblGedcomQuellenTitelMed.AsString := dbeTitel.Text;

  DataModule2.tblGedcomQuellenTitel.Post;
  DataModule2.MerkeOrtsvorschlag(DataModule2.tblGedcomQuellenTitelStandort.AsString);

  { Bei Namensänderung: zugehoerige Datensaetze in Tabelle 20 aktualisieren }
  if DataModule2.tblGedcomQuellenTitelTitel.AsString <> gListBoxAuswahl then
  begin
    DataModule2.tblFokoMitglieder.Open;
    DataModule2.tblFokoMitglieder.DisableControls;
    DataModule2.tblFokoMitglieder.First;
    while not DataModule2.tblFokoMitglieder.Eof do
    begin
      DataModule2.tblFokoMitglieder.Next;
    end;
    DataModule2.tblFokoMitglieder.EnableControls;
  end
  else
  begin
    DataModule2.tblFokoMitglieder.Close;
    DataModule2.tblFokoMitglieder.Open;
  end;

  DataModule2.tblFokoMitglieder.IndexName := '';
  DataModule2.tblFokoMitglieder.First;
  DataModule2.tblFokoMitglieder.FindKey([gListBoxAuswahl]);
  DataModule2.tblFokoMitglieder.EnableControls;

  Form30.Close;
end;


end.
