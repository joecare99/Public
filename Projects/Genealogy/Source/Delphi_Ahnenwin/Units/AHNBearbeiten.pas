unit AHNBearbeiten;

  { Oberflaeche des Tabs "Bearbeiten". Die gemeinsame DataSource wird vom
  Hauptformular injiziert; die bestehenden VCL-Handler bleiben am Host. }

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, Buttons, ExtCtrls, Grids,
  DB, DBCtrls, DBGrids, ComCtrls, AHNPersonenlisteVertrag, AHNCodeCombo, AHNTextHint;

type
  TBearbeitenFrame = class(TFrame)
  published
    dscBearbeitenPerson: TDataSource;
    lblName: TLabel; //358
    lblVornamen: TLabel; //35C
    lblNr: TLabel; //36C
    lblWert6: TLabel; //378
    lblWert7: TLabel; //37C
    shpWert2: TShape; //380
    lblID: TLabel; //384
    shpWert3: TShape; //39C
    lblVater: TLabel; //3A0
    lblMutter: TLabel; //3A4
    lblGeb: TLabel; //3B8
    lblGet: TLabel; //3CC
    lblGest: TLabel; //3DC
    lblBest: TLabel; //3EC
    lblWert18: TLabel; //400
    lblWert19: TLabel; //404
    lblWert20: TLabel; //41C
    lblWert22: TLabel; //44C
    lblWert23: TLabel; //450
    lblWert24: TLabel; //454
    lblWert25: TLabel; //458
    lblBekenntnis: TLabel; //490
    imgPersonenbild: TImage; //6B8
    lblBeruf: TLabel; //360
    lblProperty: TLabel; //390
    lblGeschlecht: TLabel; //3B4
    lblWert79: TLabel; //778
    dbtNummer: TDBText; //7B4
    lblAdoptv: TLabel; //7DC
    pnlAdoptiveltern: TPanel;
    lblWert81: TLabel; //7E8
    chkAdoptionZeitfilter: TCheckBox;
    edtWert7: TEdit; //8E8
    memKommentar: TMemo; //40C
    dbnPersonen: TDBNavigator; //354
    dbeVornamen: TTextHintDBEdit; //364
    dbeBeruf: TTextHintDBEdit; //368
    grdVerbindungen: TStringGrid; //370
    grdKinder: TStringGrid; //374
    dbeIDNR: TTextHintDBEdit; //388
    dbeHausname: TTextHintDBEdit; //394
    edtName: TEdit; //3A8
    edtVorname: TEdit; //3AC
    edtAdoptivVater: TEdit;
    edtAdoptivMutter: TEdit;
    dbeGeschlecht: TGeschlechtComboBox; //3B0
    dbeGebtag: TDatumTagComboBox; //3BC
    dbeGebmonat: TTextHintDBEdit; //3C0
    dbeGebjahr: TTextHintDBEdit; //3C4
    dbeTauftag: TDatumTagComboBox; //3D0
    dbeTaufmonat: TTextHintDBEdit; //3D4
    dbeTaufjahr: TTextHintDBEdit; //3D8
    dbeSttag: TDatumTagComboBox; //3E0
    dbeStmonat: TTextHintDBEdit; //3E4
    dbeStjahr: TTextHintDBEdit; //3E8
    dbeBegtag: TDatumTagComboBox; //3F0
    dbeBegmonat: TTextHintDBEdit; //3F4
    dbeBegjahr: TTextHintDBEdit; //3F8
    dbeAlter: TTextHintDBEdit; //448
    dbcLebt: TDBCheckBox; //62C
    updWert1: TUpDown; //6C0
    dbeNummer: TDBEdit; //790
    dbcReligion: TReligionComboBox; //7D0
    dbgPersonen: TDBGrid; //7E0
    dbcKistat: TAdoptionComboBox; //7D4
    cmbWert4: TComboBox; //858
    cmbWert6: TTextHintDBComboBox; //85C
    cmbWert7: TTextHintDBComboBox; //860
    cmbWert8: TTextHintDBComboBox; //864
    cmbWert9: TTextHintDBComboBox; //868
    grdListe: TStringGrid; //674
    edtWert3: TEdit; //8E4
    edtWert11: TEdit; //8EC
    edtWert12: TEdit; //8F0
    edtWert16: TEdit; //8F4
    btnWert1: TButton; //9C8
  private
    FListenSchliessen: TSpeedButton;
    FListenSprungdaten: TPersonenSprungdaten;
    FVerbindungsSprungdaten: TPersonenSprungdaten;
    FKinderSprungdaten: TPersonenSprungdaten;
    FKindBeziehungen: TKindBeziehungsdaten;
    FElternSprungdaten: TPersonenSprungdaten;
    procedure ListenSchliessenClick(Sender: TObject);
    procedure ZeigeBeschriftetenFortschritt(const AAnfangswert,
      ABeschreibung: string);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure VerwerfeListenSprungdaten;
    procedure SetzeListenSprungnummer(AZeile, ANummer: Integer);
    function ListenSprungnummer(AZeile: Integer; out ANummer: Integer): Boolean;
    property VerbindungsSprungdaten: TPersonenSprungdaten read FVerbindungsSprungdaten;
    property KinderSprungdaten: TPersonenSprungdaten read FKinderSprungdaten;
    property KindBeziehungen: TKindBeziehungsdaten read FKindBeziehungen;
    property ElternSprungdaten: TPersonenSprungdaten read FElternSprungdaten;
    procedure BindePersonenDaten(ADataSet: TDataSet);
    procedure BereitePersonenlistenRasterVor;
    procedure ZeigeEinzelpersonen(const ARasterZeilen: TPersonenlistenRaster);
    procedure ZeigeFortschritt;
    procedure SetzeFortschrittswert(const AWert: string);
    procedure ZeigeFortschrittsbeschreibung(const ABeschreibung: string);
    procedure ZeigeOFBErstellung;
    procedure SetzeFOKOStartanzeige;
    procedure SetzeAhnenDOSStartanzeige;
    procedure ZeigeTinyTafelFortschritt;
    procedure ZeigeGedcomSchreibfortschritt(const AAnfangswert: string);
    procedure ZeigeGedcomLesefortschritt;
    procedure ZeigeOSBLeseFortschritt;
    procedure VerbergeFortschritt;
  end;

implementation

{$R ..\Forms\Bearbeiten.dfm}

constructor TBearbeitenFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FListenSprungdaten := TPersonenSprungdaten.Create;
  FVerbindungsSprungdaten := TPersonenSprungdaten.Create;
  FKinderSprungdaten := TPersonenSprungdaten.Create;
  FKindBeziehungen := TKindBeziehungsdaten.Create;
  FElternSprungdaten := TPersonenSprungdaten.Create;
  FListenSchliessen := TSpeedButton.Create(Self);
  FListenSchliessen.Parent := grdListe;
  FListenSchliessen.SetBounds(grdListe.ClientWidth - 24, 0, 24, 22);
  FListenSchliessen.Anchors := [akTop, akRight];
  FListenSchliessen.Caption := 'X';
  FListenSchliessen.Hint := 'Liste schliessen';
  FListenSchliessen.ShowHint := True;
  FListenSchliessen.OnClick := ListenSchliessenClick;
end;

destructor TBearbeitenFrame.Destroy;
begin
  FElternSprungdaten.Free;
  FKindBeziehungen.Free;
  FKinderSprungdaten.Free;
  FVerbindungsSprungdaten.Free;
  FListenSprungdaten.Free;
  inherited Destroy;
end;

procedure TBearbeitenFrame.ListenSchliessenClick(Sender: TObject);
begin
  grdListe.Visible := False;
end;

procedure TBearbeitenFrame.VerwerfeListenSprungdaten;
begin
  FListenSprungdaten.Leeren;
end;

procedure TBearbeitenFrame.SetzeListenSprungnummer(AZeile, ANummer: Integer);
begin
  FListenSprungdaten.Setze(AZeile, ANummer);
end;

function TBearbeitenFrame.ListenSprungnummer(AZeile: Integer;
  out ANummer: Integer): Boolean;
begin
  Result := FListenSprungdaten.Nummer(AZeile, ANummer);
end;

procedure TBearbeitenFrame.BindePersonenDaten(ADataSet: TDataSet);
begin
  dscBearbeitenPerson.DataSet := ADataSet;
  cmbWert6.DataSource := dscBearbeitenPerson;
  cmbWert7.DataSource := dscBearbeitenPerson;
  cmbWert8.DataSource := dscBearbeitenPerson;
  cmbWert9.DataSource := dscBearbeitenPerson;
  dbtNummer.DataSource := dscBearbeitenPerson;
  dbnPersonen.DataSource := dscBearbeitenPerson;
  dbeVornamen.DataSource := dscBearbeitenPerson;
  dbeBeruf.DataSource := dscBearbeitenPerson;
  dbeIDNR.DataSource := dscBearbeitenPerson;
  dbeHausname.DataSource := dscBearbeitenPerson;
  dbeGeschlecht.DataSource := dscBearbeitenPerson;
  dbeGebtag.DataSource := dscBearbeitenPerson;
  dbeGebmonat.DataSource := dscBearbeitenPerson;
  dbeGebjahr.DataSource := dscBearbeitenPerson;
  dbeTauftag.DataSource := dscBearbeitenPerson;
  dbeTaufmonat.DataSource := dscBearbeitenPerson;
  dbeTaufjahr.DataSource := dscBearbeitenPerson;
  dbeSttag.DataSource := dscBearbeitenPerson;
  dbeStmonat.DataSource := dscBearbeitenPerson;
  dbeStjahr.DataSource := dscBearbeitenPerson;
  dbeBegtag.DataSource := dscBearbeitenPerson;
  dbeBegmonat.DataSource := dscBearbeitenPerson;
  dbeBegjahr.DataSource := dscBearbeitenPerson;
  dbeAlter.DataSource := dscBearbeitenPerson;
  dbcLebt.DataSource := dscBearbeitenPerson;
  dbeNummer.DataSource := dscBearbeitenPerson;
  dbcReligion.DataSource := dscBearbeitenPerson;
  dbcKistat.DataSource := dscBearbeitenPerson;
end;

procedure TBearbeitenFrame.BereitePersonenlistenRasterVor;
begin
  VerwerfeListenSprungdaten;
  grdListe.RowCount := 1;
  grdListe.Cells[1, 0] := 'Einzelpersonen';
end;

procedure TBearbeitenFrame.ZeigeEinzelpersonen(
  const ARasterZeilen: TPersonenlistenRaster);
var
  i: Integer;
begin
  VerwerfeListenSprungdaten;
  grdListe.RowCount := Length(ARasterZeilen) + 1;
  for i := 0 to High(ARasterZeilen) do
  begin
    grdListe.Cells[0, i + 1] := ARasterZeilen[i].Name;
    grdListe.Cells[1, i + 1] := IntToStr(ARasterZeilen[i].Nummer);
    SetzeListenSprungnummer(i + 1, ARasterZeilen[i].Nummer);
  end;
  grdListe.Visible := True;
end;

procedure TBearbeitenFrame.ZeigeFortschritt;
begin
  lblWert18.Show;
  lblWert18.Caption := '0';
  lblWert18.Refresh;
  lblWert19.Show;
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.SetzeFortschrittswert(const AWert: string);
begin
  lblWert18.Caption := AWert;
  lblWert18.Refresh;
end;

procedure TBearbeitenFrame.ZeigeFortschrittsbeschreibung(
  const ABeschreibung: string);
begin
  lblWert19.Visible := True;
  lblWert19.Caption := ABeschreibung;
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.ZeigeOFBErstellung;
begin
  lblWert19.Caption := 'OFB erstellen';
  lblWert19.Visible := True;
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.SetzeFOKOStartanzeige;
begin
  SetzeFortschrittswert('0 %');
  lblWert19.Caption := 'FOKO erstellen       ';
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.SetzeAhnenDOSStartanzeige;
begin
  lblWert18.Caption := '0 %';
  lblWert19.Refresh;
  lblWert19.Caption := 'AHNEN DOS lesen         ';
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.ZeigeTinyTafelFortschritt;
begin
  lblWert19.Caption := 'Tiny-Tafel erstellen';
  ZeigeFortschritt;
end;

procedure TBearbeitenFrame.ZeigeBeschriftetenFortschritt(
  const AAnfangswert, ABeschreibung: string);
begin
  lblWert18.Visible := True;
  SetzeFortschrittswert(AAnfangswert);
  ZeigeFortschrittsbeschreibung(ABeschreibung);
end;

procedure TBearbeitenFrame.ZeigeGedcomSchreibfortschritt(
  const AAnfangswert: string);
begin
  ZeigeBeschriftetenFortschritt(AAnfangswert, 'Gedcom schreiben');
end;

procedure TBearbeitenFrame.ZeigeGedcomLesefortschritt;
begin
  ZeigeBeschriftetenFortschritt('0 %', 'Gedcom einlesen  ');
end;

procedure TBearbeitenFrame.ZeigeOSBLeseFortschritt;
begin
  ZeigeBeschriftetenFortschritt('0 %', 'OSB lesen          ');
end;

procedure TBearbeitenFrame.VerbergeFortschritt;
begin
  lblWert18.Visible := False;
  lblWert19.Visible := False;
end;

end.
