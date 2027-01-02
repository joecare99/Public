unit AHNQuelleBearbeiten;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
  AHNGlobals, AHNDatenmodul, AHNTextHint;

type
  TForm30 = class(TForm)
  private
    FQuelle: TDataSet;
    procedure SicherstellenDaten;
  public
    procedure BindeDaten(AQuelle: TDataSet);
  published
    dscQuelle: TDataSource;
    lblNeueQuelle: TLabel; //2F0
    shpWert1: TShape; //2F4
    shpWert2: TShape; //2F8
    lblAllegleichlautendenQuellenwe: TLabel; //2FC
    lblWert3: TLabel; //300
    bbtAbbruch: TBitBtn; //304
    bbtFertig: TBitBtn; //308
    shpWert3: TShape; //30C
    dbeTitel: TTextHintDBEdit; //310
    lblAbk: TLabel; //314
    dbeAbk: TTextHintDBEdit; //318
    lblEreignis: TLabel; //31C
    dbeEreig: TTextHintDBEdit; //320
    lblVon: TLabel; //324
    lblBis: TLabel; //328
    dbeVon: TTextHintDBEdit; //32C
    dbeBis: TTextHintDBEdit; //330
    lblStandort: TLabel; //334
    dbeStandort: TTextHintDBComboBox; //338
    lblWert9: TLabel; //33C
    dbmPubl: TDBMemo; //340
    lblRep: TLabel; //344
    dbeRep: TTextHintDBEdit; //348
    lblBemerkung: TLabel; //34C
    dbmBem: TDBMemo; //350
    lblBestand: TLabel; //354
    dbeBestand: TTextHintDBEdit; //358
    lblMedium: TLabel; //35C
    dbeMed: TTextHintDBEdit; //360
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
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure bbtAbbruchClick(Sender: TObject); //005601E8
    procedure bbtFertigClick(Sender: TObject); //005601F4
  end;

var
  Form30: TForm30;

implementation

uses
  AHNHauptfenster, AHNDatenmodulUIStrings;

{$R ..\Forms\QuelleBearbeiten.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm30.BindeDaten(AQuelle: TDataSet);
begin
  FQuelle := AQuelle;
  dscQuelle.DataSet := FQuelle;
end;

procedure TForm30.SicherstellenDaten;
begin
  if (FQuelle = nil) and (DataModule2 <> nil) then
    BindeDaten(DataModule2.GedcomQuellenTitelDataSet);
end;

procedure TForm30.FormKeyPress(Sender: TObject; var Key: Char);
begin
  { Enter bestaetigt den Dialog direkt; kein PostMessage an das eigene
    Handle, weil KeyPreview sonst WM_CHAR erneut zustellt (Endlosschleife). }
  if Key = #13 then
  begin
    Key := #0;
    bbtFertig.Click;
  end;
end;

procedure TForm30.FormShow(Sender: TObject);
begin
  SicherstellenDaten;
  if not DataModule2.OeffneQuellenbearbeitung(gListBoxAuswahl) then
    raise Exception.Create(DMQuelleNichtGefunden);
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

procedure TForm30.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  DataModule2.VerwerfeQuellenbearbeitung;
end;

procedure TForm30.bbtAbbruchClick(Sender: TObject);
begin
  Close;
end;

procedure QuellenauswahlUmbenennen(ACombo: TComboBox; const AAlt, ANeu: string);
var
  I: Integer;
  Text: string;
begin
  Text := ACombo.Text;
  for I := ACombo.Items.Count - 1 downto 0 do
    if SameText(Trim(ACombo.Items[I]), Trim(AAlt)) then
      ACombo.Items.Delete(I);
  if ACombo.Items.IndexOf(ANeu) < 0 then ACombo.Items.Add(ANeu);
  if SameText(Trim(Text), Trim(AAlt)) then Text := ANeu;
  ACombo.Text := Text;
end;

procedure TForm30.bbtFertigClick(Sender: TObject);
var
  Alt, Neu: string;
begin
  Neu := DataModule2.LeseQuellenbearbeitungTitel;
  Alt := gListBoxAuswahl;
  if Neu = '' then
    raise Exception.Create(DMQuellentitelLeer);

  if Neu <> Alt then
  begin
    DataModule2.BenenneQuelleUm(Alt, Neu);
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert11, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert12, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert13, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert14, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert15, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.EheFrame.cmbWert23, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.EheFrame.cmbWert24, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.EheFrame.cmbWert25, Alt, Neu);
    gListBoxAuswahl := Neu;
  end
  else
    DataModule2.SpeichereQuellenbearbeitung;

  DataModule2.MerkeOrtsvorschlag(DataModule2.LeseQuellenbearbeitungStandort);
  Close;
end;


end.
