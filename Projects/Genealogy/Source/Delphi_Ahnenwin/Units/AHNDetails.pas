unit AHNDetails;

{ Oberflaeche des Tabs "Details". Die normale Personenansicht verwendet eine
  lokale DataSource auf dem vorhandenen Table1. Neue Personen werden in einem
  fluechtigen, getrennten Entwurfs-DataSet erfasst; BDE-Schreibzugriffe bleiben
  ausserhalb des Frames. }

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, DB, DBCtrls,
  Dialogs,
  AHNPersonenEntwurfVM;

type
  TDetailsFrame = class(TFrame)
  private
    FPersonenEntwurf: TPersonenEntwurfViewModel;
    procedure SetzeGebundeneFelder(AQuelle: TDataSource);
  published
    dscDetailsPerson: TDataSource;
    dscPersonenEntwurf: TDataSource;
    btnPersonBestaetigen: TButton;
    btnPersonAbbrechen: TButton;
    Label35: TLabel; //494
    Label41: TLabel; //498
    Label63: TLabel; //4A0
    Label29: TLabel; //4A4
    Label30: TLabel; //4A8
    Label31: TLabel; //4AC
    Label32: TLabel; //4B0
    Label52: TLabel; //4B4
    Label33: TLabel; //4B8
    Label34: TLabel; //4BC
    Label39: TLabel; //4C0
    Label40: TLabel; //4C4
    Label42: TLabel; //4C8
    Label43: TLabel; //4CC
    Label60: TLabel; //520
    Label59: TLabel; //524
    Label58: TLabel; //528
    Label57: TLabel; //52C
    Label50: TLabel; //534
    Label44: TLabel; //538
    Label45: TLabel; //53C
    Label46: TLabel; //540
    Label47: TLabel; //544
    Label49: TLabel; //548
    Label48: TLabel; //54C
    Shape4: TShape; //55C
    Shape5: TShape; //560
    DBText2: TDBText; //594
    Label68: TLabel; //60C
    Label53: TLabel; //51C
    Label99: TLabel; //9B0
    Edit32: TEdit; //518
    DBEdit25: TDBEdit; //49C
    DBEdit57: TDBEdit; //4D0
    DBEdit56: TDBEdit; //4D4
    DBEdit55: TDBEdit; //4D8
    DBEdit60: TDBEdit; //4DC
    DBEdit52: TDBEdit; //4E0
    DBEdit51: TDBEdit; //4E4
    DBEdit50: TDBEdit; //4E8
    DBEdit59: TDBEdit; //4EC
    DBEdit49: TDBEdit; //4F0
    DBEdit48: TDBEdit; //4F4
    DBEdit47: TDBEdit; //4F8
    DBEdit44: TDBEdit; //4FC
    DBEdit43: TDBEdit; //500
    DBEdit42: TDBEdit; //504
    DBEdit26: TDBEdit; //508
    DBEdit40: TDBEdit; //50C
    DBComboBox7: TDBComboBox; //510
    DBCheckBox2: TDBCheckBox; //514
    DBEdit31: TDBEdit; //530
    Edit4: TEdit; //550
    Edit5: TEdit; //554
    Edit6: TEdit; //558
    Edit30: TEdit; //564
    Edit10: TEdit; //568
    Edit9: TEdit; //56C
    Edit8: TEdit; //570
    Edit31: TEdit; //574
    Edit13: TEdit; //578
    Edit14: TEdit; //57C
    Edit15: TEdit; //580
    Panel1: TPanel; //584
    Label64: TLabel; //588
    ComboBox5: TComboBox; //598
    DBEdit32: TDBEdit; //58C
    DBEdit33: TDBEdit; //590
    ComboBox1: TComboBox; //7B8
    ComboBox2: TComboBox; //7BC
    ComboBox3: TComboBox; //7C0
    ComboBox10: TComboBox; //86C
    ComboBox11: TComboBox; //870
    ComboBox12: TComboBox; //874
    ComboBox13: TComboBox; //878
    ComboBox14: TComboBox; //87C
    ComboBox15: TComboBox; //880
    ComboBox16: TComboBox; //884
    ComboBox17: TComboBox; //888
    ComboBox18: TComboBox; //88C
    ComboBox19: TComboBox; //890
    DBEdit19: TDBEdit; //9B4
    procedure btnPersonBestaetigenClick(Sender: TObject);
    procedure btnPersonAbbrechenClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure BindePersonenDaten(ADataSet: TDataSet);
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
  DBText2.DataSource := AQuelle;
  DBEdit25.DataSource := AQuelle;
  DBEdit57.DataSource := AQuelle;
  DBEdit56.DataSource := AQuelle;
  DBEdit55.DataSource := AQuelle;
  DBEdit60.DataSource := AQuelle;
  DBEdit52.DataSource := AQuelle;
  DBEdit51.DataSource := AQuelle;
  DBEdit50.DataSource := AQuelle;
  DBEdit59.DataSource := AQuelle;
  DBEdit49.DataSource := AQuelle;
  DBEdit48.DataSource := AQuelle;
  DBEdit47.DataSource := AQuelle;
  DBEdit44.DataSource := AQuelle;
  DBEdit43.DataSource := AQuelle;
  DBEdit42.DataSource := AQuelle;
  DBEdit26.DataSource := AQuelle;
  DBEdit40.DataSource := AQuelle;
  DBComboBox7.DataSource := AQuelle;
  DBCheckBox2.DataSource := AQuelle;
  DBEdit31.DataSource := AQuelle;
  DBEdit32.DataSource := AQuelle;
  DBEdit33.DataSource := AQuelle;
  DBEdit19.DataSource := AQuelle;
end;

end.
