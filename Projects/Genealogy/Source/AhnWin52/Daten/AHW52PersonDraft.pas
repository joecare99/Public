unit AHW52PersonDraft;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, DB, BufDataset, GenealogyDataModuleAccess,
  AHNPersonenDaten;

type
  { Der Host schreibt den Entwurf atomar in die Personentabelle und die
    zugehoerigen Beziehungstabellen. Der Entwurf selbst schreibt niemals in
    produktive Tabellen. }
  TPersonenEntwurfCommitEvent = function(const AEntwurf: IPersonenEntwurf;
    const ADaten: TPersonenEntwurfDaten): LongInt of object;

  { Fluessiger Personenentwurf auf einem eigenen Memory-DataSet. Post/Cancel
    wirken ausschliesslich auf dieses DataSet; erst Bestaetigen ruft den
    Commit-Callback auf. }
  TPersonenEntwurf = class(TInterfacedObject, IPersonenEntwurf)
  private
    FDataset: TBufDataset;
    FDataSource: TDataSource;
    FAktiv: Boolean;
    FBeziehung: TNeuePersonBeziehung;
    FBezugspersonNummer: LongInt;
    FOnCommit: TPersonenEntwurfCommitEvent;
    procedure BuildSchema(ASchema: TDataSet);
    procedure SetzeFeld(const AName: string; const AValue: string);
    procedure SetzeFeldInteger(const AName: string; const AValue: Integer);
    function GetDataSource: TDataSource;
    function GetAktiv: Boolean;
    function GetBeziehung: TNeuePersonBeziehung;
    function GetBezugspersonNummer: LongInt;
  public
    function Bestaetigen: LongInt;
    procedure Verwerfen;
    constructor Create(ASchema: TDataSet;
      ABezugspersonNummer: LongInt; ABeziehung: TNeuePersonBeziehung;
      const ABezugspersonGeschlecht, ABezugspersonName: string;
      AVaterNummer, AMutterNummer, APartnerNummer: Integer;
      AVaterNachnameUebernehmen: Boolean;
      const AOnCommit: TPersonenEntwurfCommitEvent);
    destructor Destroy; override;
    procedure BeginneEntwurf;
    function PersonenDaten: TPersonenEntwurfDaten;
    property Dataset: TBufDataset read FDataset;
    property DataSource: TDataSource read GetDataSource;
    property Aktiv: Boolean read GetAktiv;
    property Beziehung: TNeuePersonBeziehung read GetBeziehung;
    property BezugspersonNummer: LongInt read GetBezugspersonNummer;
  end;

implementation

uses
  AHW52BufDataset;


function EntwurfGeschlechtFuer(ABeziehung: TNeuePersonBeziehung): string;
begin
  case ABeziehung of
    npbVater, npbPartnerMann: Result := 'm';
    npbMutter, npbPartnerFrau: Result := 'w';
  else
    Result := '';
  end;
end;

function IstEntwurfsSchemaFeld(AField: TField): Boolean;
begin
  Result := (AField <> nil) and
    not (AField.DataType in [ftBlob, ftGraphic, ftBytes, ftVarBytes,
      ftUnknown]) and
    not SameText(AField.FieldName, 'Bild');
end;

constructor TPersonenEntwurf.Create(ASchema: TDataSet;
  ABezugspersonNummer: LongInt; ABeziehung: TNeuePersonBeziehung;
  const ABezugspersonGeschlecht, ABezugspersonName: string;
  AVaterNummer, AMutterNummer, APartnerNummer: Integer;
  AVaterNachnameUebernehmen: Boolean;
  const AOnCommit: TPersonenEntwurfCommitEvent);
begin
  inherited Create;
  if not Assigned(AOnCommit) then
    raise EArgumentNilException.Create('AOnCommit');
  if (ABeziehung <> npbAllgemein) and (ABezugspersonNummer <= 0) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Für einen Personenentwurf muss eine aktuelle Person ausgewählt sein.');
  if (ABeziehung = npbAllgemein) and
    ((AVaterNummer > 0) or (AMutterNummer > 0) or (APartnerNummer > 0)) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Ein freier Personenentwurf darf keine Beziehung vorgeben.');
  if (ABeziehung in [npbGeschwister]) and
    (AVaterNummer <= 0) and (AMutterNummer <= 0) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Ein Geschwisterentwurf braucht mindestens einen bekannten Elternteil.');
  if (ABeziehung = npbKind) and
    (UpperCase(Trim(ABezugspersonGeschlecht)) <> 'M') and
    (UpperCase(Trim(ABezugspersonGeschlecht)) <> 'W') and
    (UpperCase(Trim(ABezugspersonGeschlecht)) <> 'D') then
    raise EDataModuleWriteRequestInvalid.Create(
      'Für die Beziehung Kind muss das Geschlecht der Bezugsperson bekannt sein.');
  if (ABeziehung = npbKind) and (APartnerNummer > 0) and
    (APartnerNummer = ABezugspersonNummer) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Die Bezugsperson kann nicht zugleich Partner des Kindes sein.');

  FBezugspersonNummer := ABezugspersonNummer;
  FBeziehung := ABeziehung;
  FOnCommit := AOnCommit;
  FDataset := TAHW52BufDataset.Create(nil);
  try
    BuildSchema(ASchema);
    FDataset.CreateDataset;
    FDataset.Open;
    FDataSource := TDataSource.Create(nil);
    FDataSource.AutoEdit := True;
    FDataSource.DataSet := FDataset;
  except
    FDataSource.Free;
    FDataset.Free;
    raise;
  end;

  { Die Startwerte werden aus dem aktuellen Bezug und der Beziehungsart
    abgeleitet. Der Entwurf bleibt bis zum expliziten Bestaetigen oder
    Verwerfen aktiv. }
  FAktiv := False;
  FDataset.Append;
  try
    SetzeFeld('Geschlecht', EntwurfGeschlechtFuer(ABeziehung));
    SetzeFeld('Lebt', 'n');
    if ABeziehung in [npbGeschwister] then
    begin
      SetzeFeldInteger('Vater', AVaterNummer);
      SetzeFeldInteger('Mutter', AMutterNummer);
    end
    else if ABeziehung = npbAllgemein then
    begin
      SetzeFeldInteger('Vater', 0);
      SetzeFeldInteger('Mutter', 0);
    end
    else if ABeziehung = npbKind then
    begin
      if UpperCase(Trim(ABezugspersonGeschlecht)) = 'M' then
      begin
        SetzeFeldInteger('Vater', ABezugspersonNummer);
        SetzeFeldInteger('Mutter', APartnerNummer);
      end
      else
      begin
        SetzeFeldInteger('Mutter', ABezugspersonNummer);
        SetzeFeldInteger('Vater', APartnerNummer);
      end;
    end;

    case ABeziehung of
      npbVater:
        if AVaterNachnameUebernehmen then
          SetzeFeld('Name', Trim(ABezugspersonName));
      npbMutter, npbPartnerMann, npbPartnerFrau, npbPartner:
        if Trim(ABezugspersonName) <> '' then
          SetzeFeld('Name', '(' + Trim(ABezugspersonName) + ')');
      npbKind, npbGeschwister:
        SetzeFeld('Name', Trim(ABezugspersonName));
      npbAllgemein:
        ; { Freier Datensatz: keine Beziehung und kein Namensdefault. }
    end;
    FDataset.Post;
    FAktiv := True;
  except
    if FDataset.State in [dsEdit, dsInsert] then FDataset.Cancel;
    FDataset.First;
    while not FDataset.EOF do FDataset.Delete;
    raise;
  end;
end;

destructor TPersonenEntwurf.Destroy;
begin
  if FDataSource <> nil then FDataSource.DataSet := nil;
  FreeAndNil(FDataSource);
  FreeAndNil(FDataset);
  inherited Destroy;
end;

procedure TPersonenEntwurf.BuildSchema(ASchema: TDataSet);
var
  I: Integer;
  Field: TField;
  Size: Integer;
begin
  if (ASchema = nil) or not ASchema.Active then
    raise EDataModuleWriteUnavailable.Create(
      'Das Personen-Schema für den Entwurf ist nicht verfügbar.');
  for I := 0 to ASchema.FieldCount - 1 do
  begin
    Field := ASchema.Fields[I];
    if not IstEntwurfsSchemaFeld(Field) then Continue;
    case Field.DataType of
      ftString, ftFixedChar, ftWideString, ftFixedWideChar:
        begin
          Size := Field.Size;
          if Size <= 0 then Size := 255;
          { UTF-8 kann je Zeichen mehrere Bytes belegen; der Entwurf nimmt
            dieselben Feldnamen und -typen wie die Personentabelle, aber
            ausreichend Platz fuer die LCL-Eingabe. }
          FDataset.FieldDefs.Add(Field.FieldName, ftString, Size * 4);
        end;
      ftSmallint: FDataset.FieldDefs.Add(Field.FieldName, ftSmallint);
      ftInteger: FDataset.FieldDefs.Add(Field.FieldName, ftInteger);
      ftWord: FDataset.FieldDefs.Add(Field.FieldName, ftWord);
      ftLargeint: FDataset.FieldDefs.Add(Field.FieldName, ftLargeint);
      ftBoolean: FDataset.FieldDefs.Add(Field.FieldName, ftBoolean);
      ftFloat: FDataset.FieldDefs.Add(Field.FieldName, ftFloat);
      ftDateTime: FDataset.FieldDefs.Add(Field.FieldName, ftDateTime);
      ftDate: FDataset.FieldDefs.Add(Field.FieldName, ftDate);
      ftTime: FDataset.FieldDefs.Add(Field.FieldName, ftTime);
      ftMemo, ftFmtMemo:
        FDataset.FieldDefs.Add(Field.FieldName, ftMemo);
    end;
  end;
  if FDataset.FieldDefs.IndexOf('Nummer') < 0 then
    FDataset.FieldDefs.Add('Nummer', ftInteger);
  if FDataset.FieldDefs.IndexOf('Vater') < 0 then
    FDataset.FieldDefs.Add('Vater', ftInteger);
  if FDataset.FieldDefs.IndexOf('Mutter') < 0 then
    FDataset.FieldDefs.Add('Mutter', ftInteger);
  if FDataset.FieldDefs.IndexOf('Name') < 0 then
    FDataset.FieldDefs.Add('Name', ftString, 180);
  if FDataset.FieldDefs.IndexOf('Vornamen') < 0 then
    FDataset.FieldDefs.Add('Vornamen', ftString, 180);
  if FDataset.FieldDefs.IndexOf('Geschlecht') < 0 then
    FDataset.FieldDefs.Add('Geschlecht', ftString, 4);
  if FDataset.FieldDefs.IndexOf('Kommentar') < 0 then
    FDataset.FieldDefs.Add('Kommentar', ftMemo);
end;

procedure TPersonenEntwurf.SetzeFeld(const AName: string; const AValue: string);
var
  Field: TField;
begin
  Field := FDataset.FindField(AName);
  if Field <> nil then Field.AsString := AValue;
end;

procedure TPersonenEntwurf.SetzeFeldInteger(const AName: string;
  const AValue: Integer);
var
  Field: TField;
begin
  Field := FDataset.FindField(AName);
  if Field <> nil then Field.AsInteger := AValue;
end;

function TPersonenEntwurf.GetDataSource: TDataSource;
begin
  Result := FDataSource;
end;

function TPersonenEntwurf.GetAktiv: Boolean;
begin
  Result := FAktiv and (FDataset <> nil) and FDataset.Active and
    not FDataset.IsEmpty;
end;

function TPersonenEntwurf.GetBeziehung: TNeuePersonBeziehung;
begin
  Result := FBeziehung;
end;

function TPersonenEntwurf.GetBezugspersonNummer: LongInt;
begin
  Result := FBezugspersonNummer;
end;

procedure TPersonenEntwurf.BeginneEntwurf;
begin
  { Der Entwurf wird im Konstruktor mit Startwerten befuellt; diese Methode
    bleibt als expliziter Startpunkt fuer Aufrufer erhalten. }
  if not GetAktiv then
    FAktiv := (FDataset <> nil) and FDataset.Active and not FDataset.IsEmpty;
end;

function TPersonenEntwurf.PersonenDaten: TPersonenEntwurfDaten;
var
  Field: TField;

  function Text(const AName: string): string;
  begin
    Field := FDataset.FindField(AName);
    if (Field = nil) or Field.IsNull then Exit('');
    Result := Field.AsString;
  end;

  function IntegerWert(const AName: string): Integer;
  begin
    Field := FDataset.FindField(AName);
    if (Field = nil) or Field.IsNull then Exit(0);
    Result := Field.AsInteger;
  end;

begin
  Result := Default(TPersonenEntwurfDaten);
  Result.Vater := IntegerWert('Vater');
  Result.Mutter := IntegerWert('Mutter');
  Result.Name := Text('Name');
  Result.Vornamen := Text('Vornamen');
  Result.Geschlecht := Text('Geschlecht');
  Result.Religion := Text('Religion');
  Result.Beruf := Text('Beruf');
  Result.Gebtag := Text('Gebtag');
  Result.Gebmonat := Text('Gebmonat');
  Result.Gebjahr := Text('Gebjahr');
  Result.Gebort := Text('Gebort');
  Result.Tauftag := Text('Tauftag');
  Result.Taufmonat := Text('Taufmonat');
  Result.Taufjahr := Text('Taufjahr');
  Result.Taufort := Text('Taufort');
  Result.Taufpat := Text('Taufpat');
  Result.Lebensort := Text('Lebensort');
  Result.Sttag := Text('Sttag');
  Result.Stmonat := Text('Stmonat');
  Result.Stjahr := Text('Stjahr');
  Result.Stort := Text('Stort');
  Result.Todesurs := Text('Todesurs');
  Result.Begtag := Text('Begtag');
  Result.Begmonat := Text('Begmonat');
  Result.Begjahr := Text('Begjahr');
  Result.Begort := Text('Begort');
  Result.Quelleg := Text('Quelleg');
  Result.Quellet := Text('Quellet');
  Result.Quelles := Text('Quelles');
  Result.Quelleb := Text('Quelleb');
  Result.Quelle := Text('Quelle');
  Result.Lebt := Text('Lebt');
  Result.Namex := Text('Namex');
  Result.IDNR := Text('IDNR');
  Result.Kistat := Text('Kistat');
  Result.Hausname := Text('Hausname');
  Result.Rufname := Text('Rufname');
  Result.Kommentar := Text('Kommentar');
end;

function TPersonenEntwurf.Bestaetigen: LongInt;
var
  Daten: TPersonenEntwurfDaten;
begin
  if not GetAktiv then
    raise EDataModuleWriteRequestInvalid.Create(
      'Kein Personenentwurf zur Bestätigung vorhanden.');
  FDataset.CheckBrowseMode;
  if FDataset.IsEmpty then
    raise EDataModuleWriteRequestInvalid.Create(
      'Kein Personenentwurf zur Bestätigung vorhanden.');
  Daten := PersonenDaten;
  if (Trim(Daten.Name) = '') and (Trim(Daten.Vornamen) = '') then
    raise EDataModuleWriteRequestInvalid.Create(
      'Bitte mindestens Name oder Vornamen eingeben.');
  Result := FOnCommit(Self, Daten);
  if Result <= 0 then
    raise EDataModuleWriteUnavailable.Create(
      'Die neue Personennummer wurde nicht vergeben.');
  Verwerfen;
end;

procedure TPersonenEntwurf.Verwerfen;
begin
  if FDataset = nil then Exit;
  if FDataset.State in [dsEdit, dsInsert] then FDataset.Cancel;
  if FDataset.Active then
  begin
    FDataset.First;
    while not FDataset.EOF do FDataset.Delete;
  end;
  FAktiv := False;
end;

end.
