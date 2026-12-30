unit AHNGlobaleSuche;

{ Portiertes Referenzformular TForm18 (Globale Suche). Die Oberflaeche und
  die Kriterienaufbereitung entsprechen der Referenz; die Suche selbst wird
  ueber das ViewModel an das Datenmodul delegiert. }

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, StdCtrls, Buttons, ExtCtrls, Dialogs, Forms, Controls,
  AHNTextHint, AHW52GlobaleSucheViewModel, AHNGlobaleSucheVertrag;

type
  TGlobaleSucheAbgeschlossen = procedure(Sender: TObject;
    const AOrtFilter: string) of object;

  TForm18 = class(TForm)
    lblOrtSucheinallenOrtsfeldern: TLabel;
    sbtSuchen: TSpeedButton;
    memKommentar: TMemo;
    panUndoder: TPanel;
    lblUndoder: TLabel;
    lblWert: TLabel;
    lblBedingung: TLabel;
    lblFeld: TLabel;
    shpWert1: TShape;
    sbtWert2: TSpeedButton;
    sbtWert3: TSpeedButton;
    sbtWert4: TSpeedButton;
    sbtWert5: TSpeedButton;
    sbtWert6: TSpeedButton;
    sbtWert7: TSpeedButton;
    sbtWert8: TSpeedButton;
    sbtWert9: TSpeedButton;
    sbtWert10: TSpeedButton;
    cmbWert1: TComboBox;
    cmbWert2: TComboBox;
    edtName: TTextHintEdit;
    cmbWert3: TComboBox;
    cmbWert4: TComboBox;
    edtVorname: TTextHintEdit;
    cmbWert5: TComboBox;
    cmbWert6: TComboBox;
    edtWert3: TTextHintEdit;
    cmbWert7: TComboBox;
    cmbWert8: TComboBox;
    edtWert4: TTextHintEdit;
    cmbWert9: TComboBox;
    cmbWert10: TComboBox;
    edtWert5: TTextHintEdit;
    cmbWert11: TComboBox;
    cmbWert12: TComboBox;
    edtWert6: TTextHintEdit;
    cmbWert13: TComboBox;
    cmbWert14: TComboBox;
    edtWert7: TTextHintEdit;
    cmbWert15: TComboBox;
    cmbWert16: TComboBox;
    cmbWert17: TComboBox;
    cmbWert18: TComboBox;
    cmbWert19: TComboBox;
    cmbWert20: TComboBox;
    edtWert8: TTextHintEdit;
    cmbWert21: TComboBox;
    cmbWert22: TComboBox;
    cmbWert23: TComboBox;
    cmbWert24: TComboBox;
    cmbWert25: TComboBox;
    cmbWert26: TComboBox;
    edtWert9: TTextHintEdit;
    btnAllel246schen: TButton;
    btnSpeichern: TButton;
    edtWert23: TTextHintEdit;
    bbtEnde: TBitBtn;
    btnGedcomschr: TButton;
    dlgWert1: TSaveDialog;
    procedure cmbWert1Exit(Sender: TObject);
    procedure cmbWert3Exit(Sender: TObject);
    procedure cmbWert5Exit(Sender: TObject);
    procedure sbtWert10Click(Sender: TObject);
    procedure sbtWert7Click(Sender: TObject);
    procedure sbtWert8Click(Sender: TObject);
    procedure sbtWert9Click(Sender: TObject);
    procedure cmbWert22Exit(Sender: TObject);
    procedure cmbWert25Exit(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure cmbWert13Exit(Sender: TObject);
    procedure cmbWert7Exit(Sender: TObject);
    procedure cmbWert9Exit(Sender: TObject);
    procedure cmbWert11Exit(Sender: TObject);
    procedure sbtSuchenClick(Sender: TObject);
    procedure suchen;
    procedure FormShow(Sender: TObject);
    procedure speichern;
    procedure bbtEndeClick(Sender: TObject);
    procedure btnAllel246schenClick(Sender: TObject);
    procedure btnSpeichernClick(Sender: TObject);
    procedure sbtWert4Click(Sender: TObject);
    procedure sbtWert5Click(Sender: TObject);
    procedure sbtWert6Click(Sender: TObject);
    procedure sbtWert3Click(Sender: TObject);
    procedure btnGedcomschrClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure sbtWert2Click(Sender: TObject);
  private
    FViewModel: IAHW52GlobaleSucheViewModel;
    FOnSucheAbgeschlossen: TGlobaleSucheAbgeschlossen;
    function GetOnSucheAbgeschlossen: TGlobaleSucheAbgeschlossen;
    procedure SetOnSucheAbgeschlossen(
      const AValue: TGlobaleSucheAbgeschlossen);
  protected
    function FrageSpeicherdatei(var ADateiname: string): Boolean; virtual;
    procedure ZeigeSpeicherhinweis; virtual;
  public
    Mode: Integer;
    procedure SetViewModel(const AViewModel: IAHW52GlobaleSucheViewModel);
    property OnSucheAbgeschlossen: TGlobaleSucheAbgeschlossen
      read GetOnSucheAbgeschlossen write SetOnSucheAbgeschlossen;
  end;

implementation

uses AHNGlobaleSucheModell, AHW52LegacySharedState;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TForm18.SetViewModel(
  const AViewModel: IAHW52GlobaleSucheViewModel);
begin
  FViewModel := AViewModel;
end;

function TForm18.GetOnSucheAbgeschlossen: TGlobaleSucheAbgeschlossen;
begin
  Result := FOnSucheAbgeschlossen;
end;

procedure TForm18.SetOnSucheAbgeschlossen(
  const AValue: TGlobaleSucheAbgeschlossen);
begin
  FOnSucheAbgeschlossen := AValue;
end;

procedure TForm18.sbtWert3Click(Sender: TObject);
begin
  cmbWert15.Text := '';
  cmbWert3.Text := '';
  cmbWert4.Text := '';
  edtVorname.Text := '';
end;

procedure TForm18.sbtWert4Click(Sender: TObject);
begin
  cmbWert16.Text := '';
  cmbWert5.Text := '';
  cmbWert6.Text := '';
  edtWert3.Text := '';
end;

procedure TForm18.sbtWert5Click(Sender: TObject);
begin
  cmbWert17.Text := '';
  cmbWert7.Text := '';
  cmbWert8.Text := '';
  edtWert4.Text := '';
end;

procedure TForm18.sbtWert6Click(Sender: TObject);
begin
  cmbWert18.Text := '';
  cmbWert9.Text := '';
  cmbWert10.Text := '';
  edtWert5.Text := '';
end;

procedure TForm18.sbtWert7Click(Sender: TObject);
begin
  cmbWert19.Text := '';
  cmbWert11.Text := '';
  cmbWert12.Text := '';
  edtWert6.Text := '';
end;

procedure TForm18.sbtWert8Click(Sender: TObject);
begin
  cmbWert20.Text := '';
  cmbWert13.Text := '';
  cmbWert14.Text := '';
  edtWert7.Text := '';
end;

procedure TForm18.sbtWert9Click(Sender: TObject);
begin
  cmbWert23.Text := '';
  cmbWert22.Text := '';
  cmbWert21.Text := '';
  edtWert8.Text := '';
end;

procedure TForm18.sbtWert10Click(Sender: TObject);
begin
  cmbWert24.Text := '';
  cmbWert25.Text := '';
  cmbWert26.Text := '';
  edtWert9.Text := '';
end;

procedure TForm18.cmbWert1Exit(Sender: TObject);
begin
  if cmbWert1.Text = 'lebt' then
  begin
    cmbWert2.Text := '=';
    edtName.Text := 'j';
  end;
end;

procedure TForm18.cmbWert3Exit(Sender: TObject);
begin
  if cmbWert3.Text = 'lebt' then
  begin
    cmbWert4.Text := '=';
    edtVorname.Text := 'j';
  end;
end;

procedure TForm18.cmbWert5Exit(Sender: TObject);
begin
  if cmbWert5.Text = 'lebt' then
  begin
    cmbWert6.Text := '=';
    edtWert3.Text := 'j';
  end;
end;

procedure TForm18.cmbWert7Exit(Sender: TObject);
begin
  if cmbWert7.Text = 'lebt' then
  begin
    cmbWert8.Text := '=';
    edtWert4.Text := 'j';
  end;
end;

procedure TForm18.cmbWert9Exit(Sender: TObject);
begin
  if cmbWert9.Text = 'lebt' then
  begin
    cmbWert10.Text := '=';
    edtWert5.Text := 'j';
  end;
end;

procedure TForm18.cmbWert11Exit(Sender: TObject);
begin
  if cmbWert11.Text = 'lebt' then
  begin
    cmbWert12.Text := '=';
    edtWert6.Text := 'j';
  end;
end;

procedure TForm18.cmbWert13Exit(Sender: TObject);
begin
  if cmbWert13.Text = 'lebt' then
  begin
    cmbWert14.Text := '=';
    edtWert7.Text := 'j';
  end;
end;

procedure TForm18.cmbWert22Exit(Sender: TObject);
begin
  if cmbWert22.Text = 'lebt' then
  begin
    cmbWert21.Text := '=';
    edtWert8.Text := 'j';
  end;
end;

procedure TForm18.cmbWert25Exit(Sender: TObject);
begin
  if cmbWert25.Text = 'lebt' then
  begin
    cmbWert26.Text := '=';
    edtWert9.Text := 'j';
  end;
end;

procedure TForm18.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  gStrWert18 := edtWert23.Text;
end;

function TForm18.FrageSpeicherdatei(var ADateiname: string): Boolean;
begin
  dlgWert1.FilterIndex := 1;
  dlgWert1.DefaultExt := 'txt';
  Result := dlgWert1.Execute;
  if not Result then Exit;
  ADateiname := dlgWert1.FileName;
end;

procedure TForm18.ZeigeSpeicherhinweis;
begin
  ShowMessage('Zum Drucken diese Datei in MS-Excel einlesen.');
end;

procedure TForm18.speichern;
var
  Dateiname: string;
begin
  Dateiname := '';
  if not FrageSpeicherdatei(Dateiname) then Exit;
  if Pos('.txt', Dateiname) = 0 then
    Dateiname := Dateiname + '.txt';
  if FViewModel <> nil then
    FViewModel.SchreibeGlobaleSucheExport(Dateiname);
end;

procedure TForm18.bbtEndeClick(Sender: TObject);
begin
  Mode := 2;
  Close;
end;

procedure TForm18.btnAllel246schenClick(Sender: TObject);
begin
  cmbWert1.Text := '';
  cmbWert2.Text := '';
  cmbWert3.Text := '';
  cmbWert4.Text := '';
  cmbWert5.Text := '';
  cmbWert6.Text := '';
  cmbWert7.Text := '';
  cmbWert8.Text := '';
  cmbWert9.Text := '';
  cmbWert10.Text := '';
  cmbWert11.Text := '';
  cmbWert12.Text := '';
  cmbWert13.Text := '';
  cmbWert14.Text := '';
  cmbWert15.Text := '';
  cmbWert16.Text := '';
  cmbWert17.Text := '';
  cmbWert18.Text := '';
  cmbWert19.Text := '';
  cmbWert20.Text := '';
  cmbWert21.Text := '';
  cmbWert22.Text := '';
  cmbWert23.Text := '';
  cmbWert24.Text := '';
  cmbWert25.Text := '';
  cmbWert26.Text := '';
  edtName.Text := '';
  edtVorname.Text := '';
  edtWert3.Text := '';
  edtWert4.Text := '';
  edtWert5.Text := '';
  edtWert6.Text := '';
  edtWert7.Text := '';
  edtWert8.Text := '';
  edtWert9.Text := '';
  edtWert23.Text := '';
  ActiveControl := cmbWert1;
end;

procedure TForm18.btnSpeichernClick(Sender: TObject);
begin
  speichern;
  ZeigeSpeicherhinweis;
end;

procedure TForm18.sbtSuchenClick(Sender: TObject);
begin
  suchen;
end;

procedure TForm18.suchen;
var
  Eingaben: TGlobaleSucheZeilenEingaben;
  Auftrag: TGlobaleSucheAuftrag;
  HatVorherigen: Boolean;

  procedure FixiereItemIndex(ACb: TComboBox);
  var
    J: Integer;
  begin
    if Trim(ACb.Text) = '' then Exit;
    for J := 0 to ACb.Items.Count - 1 do
      if Trim(ACb.Items[J]) = Trim(ACb.Text) then
      begin
        ACb.ItemIndex := J;
        Break;
      end;
  end;

  procedure SetzeZeile(AIndex: Integer; const AVerknuepfung, AFeld,
    ABedingung, AWert: string);
  begin
    Eingaben[AIndex].Verknuepfung := AVerknuepfung;
    Eingaben[AIndex].Feld := AFeld;
    Eingaben[AIndex].Bedingung := ABedingung;
    Eingaben[AIndex].Wert := AWert;
  end;

  function ZeileAktiv(AIndex: Integer): Boolean;
  begin
    Result := (Trim(Eingaben[AIndex].Feld) <> '') and
      not SameText(Trim(Eingaben[AIndex].Feld), 'Partner-Name') and
      (Eingaben[AIndex].Bedingung <> '');
  end;

  procedure NormalisiereZeile(AIndex: Integer; ACombo: TComboBox;
    AZweiteZeile: Boolean);
  begin
    if not ZeileAktiv(AIndex) then Exit;
    ACombo.Text := NormalisiereGlobaleSucheVerknuepfung(ACombo.Text,
      HatVorherigen, False, AZweiteZeile);
    HatVorherigen := True;
  end;

begin
  FixiereItemIndex(cmbWert1);
  FixiereItemIndex(cmbWert3);
  FixiereItemIndex(cmbWert5);
  FixiereItemIndex(cmbWert7);
  FixiereItemIndex(cmbWert9);
  FixiereItemIndex(cmbWert11);
  FixiereItemIndex(cmbWert13);
  FixiereItemIndex(cmbWert22);
  FixiereItemIndex(cmbWert25);

  Eingaben := Default(TGlobaleSucheZeilenEingaben);
  SetzeZeile(0, '', cmbWert1.Text, cmbWert2.Text, edtName.Text);
  SetzeZeile(1, cmbWert15.Text, cmbWert3.Text, cmbWert4.Text, edtVorname.Text);
  SetzeZeile(2, cmbWert16.Text, cmbWert5.Text, cmbWert6.Text, edtWert3.Text);
  SetzeZeile(3, cmbWert17.Text, cmbWert7.Text, cmbWert8.Text, edtWert4.Text);
  SetzeZeile(4, cmbWert18.Text, cmbWert9.Text, cmbWert10.Text, edtWert5.Text);
  SetzeZeile(5, cmbWert19.Text, cmbWert11.Text, cmbWert12.Text, edtWert6.Text);
  SetzeZeile(6, cmbWert20.Text, cmbWert13.Text, cmbWert14.Text, edtWert7.Text);
  SetzeZeile(7, cmbWert23.Text, cmbWert22.Text, cmbWert21.Text, edtWert8.Text);
  SetzeZeile(8, cmbWert24.Text, cmbWert25.Text, cmbWert26.Text, edtWert9.Text);

  HatVorherigen := Trim(edtWert23.Text) <> '';
  if ZeileAktiv(0) then HatVorherigen := True;
  NormalisiereZeile(1, cmbWert15, True);
  NormalisiereZeile(2, cmbWert16, False);
  NormalisiereZeile(3, cmbWert17, False);
  NormalisiereZeile(4, cmbWert18, False);
  NormalisiereZeile(5, cmbWert19, False);
  NormalisiereZeile(6, cmbWert20, False);
  NormalisiereZeile(7, cmbWert23, False);
  NormalisiereZeile(8, cmbWert24, False);

  gSuchKriterien := GlobaleSucheKriterienText(Eingaben, edtWert23.Text);
  Auftrag := ErzeugeGlobaleSucheAuftrag(Eingaben, edtWert23.Text);

  btnGedcomschr.Enabled := False;
  btnSpeichern.Enabled := True;
  Screen.Cursor := crHourGlass;
  try
    if FViewModel <> nil then
      FViewModel.FuehreGlobaleSucheAus(Auftrag);
  finally
    Screen.Cursor := crDefault;
  end;
  if Assigned(FOnSucheAbgeschlossen) then
    FOnSucheAbgeschlossen(Self, edtWert23.Text);
end;

procedure TForm18.FormShow(Sender: TObject);
begin
  btnGedcomschr.Enabled := False;
  btnSpeichern.Enabled := False;
  ActiveControl := cmbWert1;
end;

procedure TForm18.btnGedcomschrClick(Sender: TObject);
begin
  ShowMessage('GEDCOM-Ausgabe ist in dieser Portierung noch nicht verfügbar.');
end;

procedure TForm18.FormActivate(Sender: TObject);
var
  s: string;

  function BisSep(ASep: Char): string;
  var
    p: Integer;
  begin
    p := Pos(ASep, s);
    if p = 0 then
      Result := Trim(s)
    else
    begin
      Result := Trim(Copy(s, 1, p - 1));
      s := Copy(s, p + 1, Length(s));
    end;
  end;

begin
  edtWert23.Text := gStrWert18;
  if gSuchKriterien <> '' then
  begin
    s := gSuchKriterien;
    edtWert23.Text := BisSep(#$A7);
    cmbWert1.Text := BisSep('%');
    cmbWert2.Text := BisSep('%');
    edtName.Text := BisSep(#$A7);
    cmbWert15.Text := BisSep('%');
    cmbWert3.Text := BisSep('%');
    cmbWert4.Text := BisSep('%');
    edtVorname.Text := BisSep(#$A7);
    cmbWert16.Text := BisSep('%');
    cmbWert5.Text := BisSep('%');
    cmbWert6.Text := BisSep('%');
    edtWert3.Text := BisSep(#$A7);
  end;
end;

procedure TForm18.sbtWert2Click(Sender: TObject);
begin
  cmbWert1.Text := '';
  cmbWert2.Text := '';
  edtName.Text := '';
end;

end.
