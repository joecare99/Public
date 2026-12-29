unit AHNOrtEingabe;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, DB, DBCtrls, ExtCtrls, AHNWinModel;

type
  TOrtsvorschlagAbfrage = procedure(const AFilter: string;
    AVerwendeteOrte, AErgebnis: TStrings) of object;

  TOrtEingabe = class(TComponent)
  private
    FPersonen: TDataSet;
    FPersonenNummer, FPartnerNummer: TField;
    FVorschlaege: TOrtsvorschlagAbfrage;
    FModel: TOrtEingabeModel;
    FFilterTimer: TTimer;
    FFilterBox: TDBComboBox;
    FListeIntern: Boolean;
    FFelder: TList;
    procedure FuelleVorschlag(ACombo: TDBComboBox; const AFilter: string);
    procedure OrtsfeldAenderung(Sender: TObject);
    procedure OrtsfeldAufklappen(Sender: TObject);
    procedure FilterTimer(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  public
    constructor Create(APersonen: TDataSet; APersonenNummer,
      APartnerNummer: TField; AVorschlaege: TOrtsvorschlagAbfrage); reintroduce;
    destructor Destroy; override;
    procedure RegistriereOrtsfeld(ACombo: TDBComboBox);
    procedure MerkeOrtseingabe(Sender: TObject);
    procedure OrtsvorschlagVerlassen(Sender: TObject);
    function PersonenortAbschliessen(Sender: TObject): Boolean;
    function EheortAbschliessen(Sender: TObject): Boolean;
  end;

implementation

uses
  SysUtils;

{$WARN 5024 OFF}

constructor TOrtEingabe.Create(APersonen: TDataSet; APersonenNummer,
  APartnerNummer: TField; AVorschlaege: TOrtsvorschlagAbfrage);
begin
  inherited Create(nil);
  FPersonen := APersonen;
  FPersonenNummer := APersonenNummer;
  FPartnerNummer := APartnerNummer;
  FVorschlaege := AVorschlaege;
  FFelder := TList.Create;
  FModel := TOrtEingabeModel.Create;
  FFilterTimer := TTimer.Create(Self);
  FFilterTimer.Enabled := False;
  FFilterTimer.Interval := 200;
  FFilterTimer.OnTimer := @FilterTimer;
end;

destructor TOrtEingabe.Destroy;
var
  I: Integer;
  Combo: TDBComboBox;
begin
  if FFilterTimer <> nil then FFilterTimer.Enabled := False;
  if FFelder <> nil then
    for I := FFelder.Count - 1 downto 0 do
    begin
      Combo := TDBComboBox(FFelder[I]);
      if TMethod(Combo.OnChange).Data = Pointer(Self) then Combo.OnChange := nil;
      if TMethod(Combo.OnDropDown).Data = Pointer(Self) then Combo.OnDropDown := nil;
      if TMethod(Combo.OnExit).Data = Pointer(Self) then Combo.OnExit := nil;
      Combo.RemoveFreeNotification(Self);
    end;
  FreeAndNil(FFelder);
  FreeAndNil(FModel);
  inherited Destroy;
end;

procedure TOrtEingabe.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then Exit;
  if FModel <> nil then FModel.Vergessen(AComponent);
  if AComponent = FFilterBox then
  begin
    FFilterBox := nil;
    FFilterTimer.Enabled := False;
  end;
  if FFelder <> nil then FFelder.Remove(AComponent);
end;

procedure TOrtEingabe.RegistriereOrtsfeld(ACombo: TDBComboBox);
begin
  if FFelder.IndexOf(ACombo) < 0 then
  begin
    FFelder.Add(ACombo);
    ACombo.FreeNotification(Self);
  end;
  ACombo.AutoComplete := False;
  ACombo.OnChange := @OrtsfeldAenderung;
  ACombo.OnDropDown := @OrtsfeldAufklappen;
end;

procedure TOrtEingabe.MerkeOrtseingabe(Sender: TObject);
begin
  FModel.Merken(Sender, TDBComboBox(Sender).Text,
    FPersonenNummer.AsInteger, FPartnerNummer.AsInteger);
end;

procedure TOrtEingabe.OrtsvorschlagVerlassen(Sender: TObject);
begin
  FFilterTimer.Enabled := False;
  FFilterBox := nil;
  TDBComboBox(Sender).Items.Clear;
end;

function TOrtEingabe.PersonenortAbschliessen(Sender: TObject): Boolean;
begin
  OrtsvorschlagVerlassen(Sender);
  Result := FModel.Abschliessen(Sender, TDBComboBox(Sender).Text,
    FPersonenNummer.AsInteger, 0, False);
end;

function TOrtEingabe.EheortAbschliessen(Sender: TObject): Boolean;
begin
  OrtsvorschlagVerlassen(Sender);
  Result := FModel.Abschliessen(Sender, TDBComboBox(Sender).Text,
    FPersonenNummer.AsInteger, FPartnerNummer.AsInteger, True);
end;

procedure TOrtEingabe.FuelleVorschlag(ACombo: TDBComboBox; const AFilter: string);
const
  Felder: array[0..4] of string = ('Gebort', 'Taufort', 'Stort', 'Begort', 'Ort');
var
  Verwendet, Vorschlag: TStringList;
  Datensatz: TDataSet;
  Feld: TField;
  I, Start, Laenge: Integer;
  Text: string;
begin
  Verwendet := TStringList.Create;
  Vorschlag := TStringList.Create;
  try
    Datensatz := nil;
    if ACombo.Field <> nil then Datensatz := ACombo.Field.DataSet;
    if (Datensatz = nil) or (Datensatz.FindField('Gebort') = nil) then
      Datensatz := FPersonen;
    if (Datensatz <> nil) and Datensatz.Active then
      for I := Low(Felder) to High(Felder) do
      begin
        Feld := Datensatz.FindField(Felder[I]);
        if Feld <> nil then Verwendet.Add(Feld.AsString);
      end;
    FVorschlaege(AFilter, Verwendet, Vorschlag);
    Text := ACombo.Text;
    Start := ACombo.SelStart;
    Laenge := ACombo.SelLength;
    FListeIntern := True;
    try
      ACombo.Items.Assign(Vorschlag);
      if ACombo.Text <> Text then ACombo.Text := Text;
      ACombo.SelStart := Start;
      ACombo.SelLength := Laenge;
    finally
      FListeIntern := False;
    end;
  finally
    Vorschlag.Free;
    Verwendet.Free;
  end;
end;

procedure TOrtEingabe.OrtsfeldAufklappen(Sender: TObject);
begin
  if FListeIntern then Exit;
  FFilterTimer.Enabled := False;
  FFilterBox := nil;
  FuelleVorschlag(TDBComboBox(Sender), '');
end;

procedure TOrtEingabe.OrtsfeldAenderung(Sender: TObject);
var
  Combo: TDBComboBox;
  Wert: string;
begin
  if FListeIntern or not TDBComboBox(Sender).Focused then Exit;
  Combo := TDBComboBox(Sender);
  if not FModel.GleicheEingabe(Sender, FPersonenNummer.AsInteger,
    FPartnerNummer.AsInteger) then
  begin
    if Combo.Field <> nil then
      Wert := Combo.Field.AsString
    else
      Wert := Combo.Text;
    FModel.Merken(Sender, Wert, FPersonenNummer.AsInteger,
      FPartnerNummer.AsInteger);
  end;
  FFilterBox := TDBComboBox(Sender);
  FFilterTimer.Enabled := False;
  FFilterTimer.Enabled := True;
end;

procedure TOrtEingabe.FilterTimer(Sender: TObject);
var
  Combo: TDBComboBox;
  Text: string;
  Start, Laenge: Integer;
begin
  FFilterTimer.Enabled := False;
  Combo := FFilterBox;
  FFilterBox := nil;
  if (Combo = nil) or not Combo.Focused then Exit;
  Text := Combo.Text;
  Start := Combo.SelStart;
  Laenge := Combo.SelLength;
  FuelleVorschlag(Combo, Text);
  if not Combo.DroppedDown then
  begin
    FListeIntern := True;
    try
      Combo.DroppedDown := True;
      if Combo.Text <> Text then Combo.Text := Text;
      Combo.SelStart := Start;
      Combo.SelLength := Laenge;
    finally
      FListeIntern := False;
    end;
  end;
end;

end.
