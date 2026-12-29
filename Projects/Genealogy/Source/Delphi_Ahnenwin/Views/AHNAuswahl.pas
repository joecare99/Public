unit AHNAuswahl;

{-------------------------------------------------------------------------------
  Bewusste Abweichung vom Original (2026-12-13): View des Auswahl-Tabs.

  Die zwei Editfelder und der suchen-Button des modalen Dialogs Form3
  (00583D74) stehen jetzt dauerhaft in einem 40 px hohen Panel oben im
  Frame; das Ergebnisgrid liegt darunter. Der Frame ist eine reine View ohne
  eigenes ViewModel. Suchregeln bleiben als pure Funktionen in AHNAuswahlVM;
  BDE-Aktionen laufen direkt ueber IAuswahlAktionen zum Host.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, Grids, DBGrids, DB,
  Windows, Messages, AHNTextHint, AHNAuswahlAktionen, AHNAuswahlVM;

type
  TAuswahlFrame = class(TFrame)
  private
    FAktionen: IAuswahlAktionen;
    procedure MeldeSuche(AQuelle: TAuswahlSuchQuelle);
    procedure MeldePersonOeffnen;
  published
    dscAuswahl: TDataSource;
    panFilter: TPanel; //40 px, Align alTop, Caption leer
    lblNameOder: TLabel;
    lblDatensatzNr: TLabel;
    lblVornamen: TLabel;
    edtNameOderNummer: TTextHintEdit;
    edtVornamen: TTextHintEdit;
    btnSuchen: TButton;
    dbgPersonen: TDBGrid; //424 (adresskompatibler Alias des Original-Grids)
    procedure btnSuchenClick(Sender: TObject);
    procedure edtNameOderNummerExit(Sender: TObject);
    procedure edtVornamenExit(Sender: TObject);
    procedure edtNameOderNummerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtVornamenKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtNameOderNummerKeyPress(Sender: TObject; var Key: Char);
    procedure edtVornamenKeyPress(Sender: TObject; var Key: Char);
    procedure GridDblClick(Sender: TObject);
    procedure GridKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    procedure BindeDaten(ADataSet: TDataSet);
    procedure SetzeAuswahlAktionen(const AAktionen: IAuswahlAktionen);
    procedure AuswahlAktivieren;
  end;

implementation

{$R ..\Forms\Auswahl.DFM}

procedure TAuswahlFrame.BindeDaten(ADataSet: TDataSet);
begin
  dscAuswahl.DataSet := ADataSet;
end;

procedure TAuswahlFrame.SetzeAuswahlAktionen(const AAktionen: IAuswahlAktionen);
begin
  FAktionen := AAktionen;
end;

procedure TAuswahlFrame.AuswahlAktivieren;
begin
  edtNameOderNummer.Text := '';
  edtVornamen.Text := '';
  if edtNameOderNummer.CanFocus then
    edtNameOderNummer.SetFocus;
  dbgPersonen.Refresh;
end;

procedure TAuswahlFrame.MeldeSuche(AQuelle: TAuswahlSuchQuelle);
var
  begriff: TAuswahlSuchbegriff;
begin
  begriff.Quelle := AQuelle;
  begriff.NameOderNummer := edtNameOderNummer.Text;
  begriff.Vorname := edtVornamen.Text;
  if Assigned(FAktionen) then
    FAktionen.PersonSuchen(TAuswahlViewModel.SuchauftragAus(begriff));
  dbgPersonen.Refresh;
  if dbgPersonen.CanFocus then
    dbgPersonen.SetFocus;
end;

procedure TAuswahlFrame.btnSuchenClick(Sender: TObject);
begin
  MeldeSuche(asqButton);
end;

procedure TAuswahlFrame.edtNameOderNummerExit(Sender: TObject);
begin
  MeldeSuche(asqNameExit);
end;

procedure TAuswahlFrame.edtVornamenExit(Sender: TObject);
begin
  MeldeSuche(asqVornameExit);
end;

procedure TAuswahlFrame.edtNameOderNummerKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Key = 27) and Assigned(FAktionen) then
    FAktionen.Schliessen;
end;

procedure TAuswahlFrame.edtVornamenKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = 27) and Assigned(FAktionen) then
    FAktionen.Schliessen;
end;

procedure TAuswahlFrame.edtNameOderNummerKeyPress(Sender: TObject;
  var Key: Char);
begin
  { Original: Enter -> SelectNext. Im Inline-Panel: nachstes Edit. }
  if Key = #13 then
  begin
    edtVornamen.SetFocus;
    Key := #0;
  end;
end;

procedure TAuswahlFrame.edtVornamenKeyPress(Sender: TObject; var Key: Char);
begin
  { Original: Enter -> SelectNext. Im Inline-Panel: suchen-Button. }
  if Key = #13 then
  begin
    btnSuchen.SetFocus;
    Key := #0;
  end;
end;

procedure TAuswahlFrame.GridDblClick(Sender: TObject);
begin
  MeldePersonOeffnen;
end;

procedure TAuswahlFrame.MeldePersonOeffnen;
var
  feld: TField;
begin
  if not Assigned(FAktionen) or not Assigned(dscAuswahl.DataSet) then Exit;
  if not dscAuswahl.DataSet.Active or dscAuswahl.DataSet.IsEmpty then Exit;
  feld := dscAuswahl.DataSet.FindField('Nummer');
  if Assigned(feld) and not feld.IsNull and (feld.AsInteger > 0) then
    FAktionen.PersonOeffnen(feld.AsInteger);
end;

procedure TAuswahlFrame.GridKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Pos(Chr(Key), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') > 0) and Assigned(FAktionen) then
    FAktionen.BuchstabeSuchen(Key);
  if Key = 13 then
    MeldePersonOeffnen;
  if (Key = 27) and Assigned(FAktionen) then
    FAktionen.Schliessen;
end;

end.
