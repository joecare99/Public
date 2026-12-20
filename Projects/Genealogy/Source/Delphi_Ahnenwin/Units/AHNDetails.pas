unit AHNDetails;

{ Oberflaeche des Tabs "Details". Die normale Personenansicht verwendet eine
  lokale DataSource auf dem vorhandenen Table1. Neue Personen werden in einem
  fluechtigen, getrennten Entwurfs-DataSet erfasst; BDE-Schreibzugriffe bleiben
  ausserhalb des Frames. }

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, DB, DBCtrls, DBClient,
  Dialogs,
  AHNPersonenEntwurfVM, AHNCodeCombo, AHNTextHint, AHNVirtuelleEditoren;

type
  TDetailsFrame = class(TFrame)
  private
    FPersonenEntwurf: TPersonenEntwurfViewModel;
    FEheEntwurf: TClientDataSet;
    FEheEntwurfQuelle: TDataSource;
    procedure SetzeGebundeneFelder(AQuelle: TDataSource);
  published
    dscDetailsPerson: TDataSource;
    dscPersonenEntwurf: TDataSource;
    btnPersonBestaetigen: TButton;
    btnPersonAbbrechen: TButton;
    lblKindvon: TLabel; //494
    lblNr: TLabel; //498
    lblID: TLabel; //4A0
    lblUID: TPersonenUIDLabel;
    lblName: TLabel; //4A4
    lblVornamen: TLabel; //4A8
    lblBeruf: TLabel; //4AC
    lblGeschlecht: TLabel; //4B0
    lblLebtein: TLabel; //4B4
    lblGeb: TLabel; //4B8
    lblGet: TLabel; //4BC
    lblTaufp: TLabel; //4C0
    lblGest: TLabel; //4C4
    lblTU: TLabel; //4C8
    lblBest: TLabel; //4CC
    lblWert60: TLabel; //520
    lblWert59: TLabel; //524
    lblWert58: TLabel; //528
    lblWert57: TLabel; //52C
    lblAndereNamensschreibweisen: TLabel; //534
    lblHeirat: TLabel; //538
    lblKirchlich: TLabel; //53C
    lblTrauzeugen: TLabel; //540
    lblStandesamt: TLabel; //544
    lblTrauzeugen2: TLabel; //548
    lblScheidTrenn: TLabel; //54C
    shpWert4: TShape; //55C
    shpWert5: TShape; //560
    dbtNummer: TDBText; //594
    lblBekenntnis: TLabel; //60C
    lblQuellen: TLabel; //51C
    lblRufname: TLabel; //9B0
    lblTitel: TLabel;
    dbeTitel: TPersonenTitelEdit;
    edtWert32: TEdit; //518
    dbeIDNR: TTextHintDBEdit; //49C
    dbeBegtag: TDatumTagComboBox; //4D0
    dbeBegmonat: TTextHintDBEdit; //4D4
    dbeBegjahr: TTextHintDBEdit; //4D8
    dbeTodesurs: TTextHintDBEdit; //4DC
    dbeStjahr: TTextHintDBEdit; //4E0
    dbeStmonat: TTextHintDBEdit; //4E4
    dbeSttag: TDatumTagComboBox; //4E8
    dbeTaufpat: TTextHintDBEdit; //4EC
    dbeTauftag: TDatumTagComboBox; //4F0
    dbeTaufmonat: TTextHintDBEdit; //4F4
    dbeTaufjahr: TTextHintDBEdit; //4F8
    dbeGebjahr: TTextHintDBEdit; //4FC
    dbeGebmonat: TTextHintDBEdit; //500
    dbeGebtag: TDatumTagComboBox; //504
    dbeLebensort: TTextHintDBEdit; //508
    dbeGeschlecht: TGeschlechtComboBox; //50C
    dbcReligion: TReligionComboBox; //510
    dbcLebt: TDBCheckBox; //514
    dbeNamex: TTextHintDBEdit; //530
    edtWert4: TEdit; //550
    edtWert5: TEdit; //554
    edtWert6: TEdit; //558
    edtWert30: TEdit; //564
    edtWert10: TEdit; //568
    edtWert9: TEdit; //56C
    edtWert8: TEdit; //570
    edtWert31: TEdit; //574
    edtWert13: TEdit; //578
    edtWert14: TEdit; //57C
    edtWert15: TEdit; //580
    panWert1: TPanel; //584
    lblArtderVerbindung: TLabel; //588
    cmbWert5: TComboBox; //598
    dbeBeruf: TTextHintDBEdit; //58C
    dbeVornamen: TTextHintDBEdit; //590
    cmbWert1: TTextHintDBComboBox; //7B8
    cmbWert2: TTextHintDBComboBox; //7BC
    cmbWert3: TTextHintDBComboBox; //7C0
    cmbWert10: TComboBox; //86C
    cmbWert11: TComboBox; //870
    cmbWert12: TComboBox; //874
    cmbWert13: TComboBox; //878
    cmbWert14: TComboBox; //87C
    cmbWert15: TComboBox; //880
    cmbWert16: TTextHintDBComboBox; //884
    cmbWert17: TTextHintDBComboBox; //888
    cmbWert18: TTextHintDBComboBox; //88C
    cmbWert19: TTextHintDBComboBox; //890
    dbeRufname: TTextHintDBEdit; //9B4
    procedure btnPersonBestaetigenClick(Sender: TObject);
    procedure btnPersonAbbrechenClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure BindePersonenDaten(ADataSet: TDataSet);
    procedure LeereEheEntwurf;
    procedure BeginnePersonenEntwurf(AAktuellePersonNummer: Integer;
      ABeziehung: TNeuePersonBeziehung; const AAktuellesGeschlecht: string;
      AVaterNummer, AMutterNummer: Integer);
    function BeginnePersonenEntwurfAusAktuellemBezug(
      ABeziehung: TNeuePersonBeziehung): Boolean;
    procedure VerwerfePersonenEntwurf;
    function ErzeugeBestaetigungsAuftrag: TNeuePersonAuftrag;
    function BestaetigePersonenEntwurf: Integer;
    procedure SetzePersonenEntwurfAktionen(
      const AAktionen: IPersonenEntwurfAktionen);
    procedure PersonenentwurfBestaetigt;
    function PersonenEntwurfAktiv: Boolean;
    function PersonenEntwurfBeziehung: TNeuePersonBeziehung;
    property PersonenEntwurf: TPersonenEntwurfViewModel read FPersonenEntwurf;
  end;

implementation

{$R ..\Forms\Details.dfm}

constructor TDetailsFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPersonenEntwurf := TPersonenEntwurfViewModel.Create(Self);
  dscPersonenEntwurf.DataSet := FPersonenEntwurf.Dataset;
  FEheEntwurf := TClientDataSet.Create(Self);
  FEheEntwurf.FieldDefs.Add('Hort', ftString, 40);
  FEheEntwurf.FieldDefs.Add('Saort', ftString, 40);
  FEheEntwurf.FieldDefs.Add('Schort', ftString, 40);
  FEheEntwurf.CreateDataSet;
  FEheEntwurf.Append;
  FEheEntwurfQuelle := TDataSource.Create(Self);
  FEheEntwurfQuelle.DataSet := FEheEntwurf;
  cmbWert1.DataSource := FEheEntwurfQuelle;
  cmbWert2.DataSource := FEheEntwurfQuelle;
  cmbWert3.DataSource := FEheEntwurfQuelle;
end;

procedure TDetailsFrame.LeereEheEntwurf;
begin
  if FEheEntwurf.State in [dsEdit, dsInsert] then FEheEntwurf.Cancel;
  FEheEntwurf.EmptyDataSet;
  FEheEntwurf.Append;
end;

destructor TDetailsFrame.Destroy;
begin
  dscPersonenEntwurf.DataSet := nil;
  FPersonenEntwurf := nil;
  inherited Destroy;
end;

procedure TDetailsFrame.BeginnePersonenEntwurf(AAktuellePersonNummer: Integer;
  ABeziehung: TNeuePersonBeziehung; const AAktuellesGeschlecht: string;
  AVaterNummer, AMutterNummer: Integer);
begin
  LeereEheEntwurf;
  FPersonenEntwurf.BeginneEntwurf(AAktuellePersonNummer, ABeziehung,
    AAktuellesGeschlecht, AVaterNummer, AMutterNummer);
  SetzeGebundeneFelder(dscPersonenEntwurf);
  btnPersonBestaetigen.Visible := True;
  btnPersonAbbrechen.Visible := True;
end;

procedure TDetailsFrame.VerwerfePersonenEntwurf;
begin
  if (dscDetailsPerson.DataSet <> nil) and dscDetailsPerson.DataSet.Active then
    SetzeGebundeneFelder(dscDetailsPerson)
  else
    SetzeGebundeneFelder(nil);
  FPersonenEntwurf.VerwerfeEntwurf;
  LeereEheEntwurf;
  btnPersonBestaetigen.Visible := False;
  btnPersonAbbrechen.Visible := False;
end;

function TDetailsFrame.ErzeugeBestaetigungsAuftrag: TNeuePersonAuftrag;
begin
  Result := FPersonenEntwurf.ErzeugeBestaetigungsAuftrag;
end;

function TDetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(
  ABeziehung: TNeuePersonBeziehung): Boolean;
begin
  LeereEheEntwurf;
  Result := FPersonenEntwurf.BeginneEntwurfAusAktuellemBezug(ABeziehung);
  SetzeGebundeneFelder(dscPersonenEntwurf);
  btnPersonBestaetigen.Visible := True;
  btnPersonAbbrechen.Visible := True;
end;

function TDetailsFrame.BestaetigePersonenEntwurf: Integer;
begin
  Result := FPersonenEntwurf.Bestaetigen;
  if (dscDetailsPerson.DataSet <> nil) and dscDetailsPerson.DataSet.Active then
    SetzeGebundeneFelder(dscDetailsPerson)
  else
    SetzeGebundeneFelder(nil);
  btnPersonBestaetigen.Visible := False;
  btnPersonAbbrechen.Visible := False;
end;

procedure TDetailsFrame.SetzePersonenEntwurfAktionen(
  const AAktionen: IPersonenEntwurfAktionen);
begin
  FPersonenEntwurf.SetzeAktionen(AAktionen);
end;

procedure TDetailsFrame.btnPersonBestaetigenClick(Sender: TObject);
begin
  try
    if PersonenEntwurfAktiv then
      BestaetigePersonenEntwurf;
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TDetailsFrame.btnPersonAbbrechenClick(Sender: TObject);
begin
  if not PersonenEntwurfAktiv then
    Exit;
  VerwerfePersonenEntwurf;
end;

procedure TDetailsFrame.PersonenentwurfBestaetigt;
begin
  if (dscDetailsPerson.DataSet <> nil) and dscDetailsPerson.DataSet.Active then
    SetzeGebundeneFelder(dscDetailsPerson)
  else
    SetzeGebundeneFelder(nil);
  FPersonenEntwurf.BestaetigungAbgeschlossen;
end;

function TDetailsFrame.PersonenEntwurfAktiv: Boolean;
begin
  Result := FPersonenEntwurf.Status = pesErfassung;
end;

function TDetailsFrame.PersonenEntwurfBeziehung: TNeuePersonBeziehung;
begin
  Result := FPersonenEntwurf.Beziehung;
end;

procedure TDetailsFrame.BindePersonenDaten(ADataSet: TDataSet);
begin
  dscDetailsPerson.DataSet := ADataSet;
  SetzeGebundeneFelder(dscDetailsPerson);
end;

procedure TDetailsFrame.SetzeGebundeneFelder(AQuelle: TDataSource);
begin
  lblUID.DataSource := AQuelle;
  cmbWert16.DataSource := AQuelle;
  cmbWert17.DataSource := AQuelle;
  cmbWert18.DataSource := AQuelle;
  cmbWert19.DataSource := AQuelle;
  dbtNummer.DataSource := AQuelle;
  dbeIDNR.DataSource := AQuelle;
  dbeBegtag.DataSource := AQuelle;
  dbeBegmonat.DataSource := AQuelle;
  dbeBegjahr.DataSource := AQuelle;
  dbeTodesurs.DataSource := AQuelle;
  dbeStjahr.DataSource := AQuelle;
  dbeStmonat.DataSource := AQuelle;
  dbeSttag.DataSource := AQuelle;
  dbeTaufpat.DataSource := AQuelle;
  dbeTauftag.DataSource := AQuelle;
  dbeTaufmonat.DataSource := AQuelle;
  dbeTaufjahr.DataSource := AQuelle;
  dbeGebjahr.DataSource := AQuelle;
  dbeGebmonat.DataSource := AQuelle;
  dbeGebtag.DataSource := AQuelle;
  dbeLebensort.DataSource := AQuelle;
  dbeGeschlecht.DataSource := AQuelle;
  dbcReligion.DataSource := AQuelle;
  dbcLebt.DataSource := AQuelle;
  dbeNamex.DataSource := AQuelle;
  dbeBeruf.DataSource := AQuelle;
  dbeVornamen.DataSource := AQuelle;
  dbeRufname.DataSource := AQuelle;
  dbeTitel.DataSource := AQuelle;
end;

end.
