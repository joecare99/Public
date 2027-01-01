unit AHNPersonenEntwurfVM;

{ Fluessiger, vom BDE unabhaengiger Entwurf fuer eine neue Person.
  Dieses ViewModel schreibt niemals in produktive Tabellen. Bestaetigen
  erzeugt einen validierten Wertauftrag; erst ein spaeterer Host-/Service-
  Schritt darf daraus Person und Beziehung in den vorhandenen BDE-Datasets
  anlegen. }

interface

uses
  SysUtils, Classes, DB, DBClient, AHNWinModel, AHNPersonenDaten;

type
  TNeuePersonBeziehung = (
    npbVater,
    npbMutter,
    npbPartnerMann,
    npbPartnerFrau,
    npbKind,
    npbBruder,
    npbSchwester,
    npbPartner,
    npbGeschwister,
    npbAllgemein);

  TNeuePersonAuftrag = class;

  TPersonenEntwurfStatus = (pesInaktiv, pesErfassung);

  IPersonenEntwurfAktionen = interface(IInterface)
    ['{1A8EAB1B-DA7D-49EC-8E21-75A2C646CB8E}']
    function PersonenBezugErmitteln: TPersonenBezug;
    function PersonenEntwurfBestaetigen(
      AAuftrag: TNeuePersonAuftrag): Integer;
  end;

  { Unveraenderlicher Snapshot des zu bestaetigenden Entwurfs. Die Felder
    werden nach ihrem originalen Table1-Feldnamen adressiert. }
  TNeuePersonAuftrag = class
  private
    FWerte: TStringList;
  public
    AktuellePersonNummer: Integer;
    AktuellerVaterNummer: Integer;
    AktuelleMutterNummer: Integer;
    Beziehung: TNeuePersonBeziehung;
    constructor Create;
    destructor Destroy; override;
    class procedure PruefeBestaetigung(AAuftrag: TNeuePersonAuftrag); static;
    function Feldwert(const AFeld: string): string;
    function PersonenDaten: TPersonenEntwurfDaten;
    function ErzeugeBeziehungsPlan(ANeuePersonNummer: Integer):
      TPersonenAenderungen;
    property Werte: TStringList read FWerte;
  end;

  TPersonenEntwurfViewModel = class(TComponent)
  private
    FDataset: TClientDataSet;
    FStatus: TPersonenEntwurfStatus;
    FAktuellePersonNummer: Integer;
    FBeziehung: TNeuePersonBeziehung;
    FAktionen: IPersonenEntwurfAktionen;
    procedure DefiniereEntwurfsfelder;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetzeAktionen(const AAktionen: IPersonenEntwurfAktionen);
    function BeginneEntwurfAusAktuellemBezug(
      ABeziehung: TNeuePersonBeziehung): Boolean;
    procedure SetzePersonenname(const AName: string);
    function Bestaetigen: Integer;
    procedure Abbrechen;
    procedure BeginneEntwurf(AAktuellePersonNummer: Integer;
      ABeziehung: TNeuePersonBeziehung; const AAktuellesGeschlecht: string;
      AVaterNummer, AMutterNummer: Integer);
    procedure VerwerfeEntwurf;
    function ErzeugeBestaetigungsAuftrag: TNeuePersonAuftrag;
    procedure BestaetigungAbgeschlossen;
    class function GeschlechtFuer(ABeziehung: TNeuePersonBeziehung): string; static;
    property Dataset: TClientDataSet read FDataset;
    property Status: TPersonenEntwurfStatus read FStatus;
    property Beziehung: TNeuePersonBeziehung read FBeziehung;
    property AktuellePersonNummer: Integer read FAktuellePersonNummer;
  end;

implementation

uses AHNEheDaten;

constructor TNeuePersonAuftrag.Create;
begin
  inherited Create;
  FWerte := TStringList.Create;
end;

class procedure TNeuePersonAuftrag.PruefeBestaetigung(AAuftrag: TNeuePersonAuftrag);
begin
  if AAuftrag = nil then
    raise Exception.Create('Kein Personenentwurf zur Bestaetigung vorhanden.');
  if (AAuftrag.Beziehung <> npbAllgemein) and
    (AAuftrag.AktuellePersonNummer <= 0) then
    raise Exception.Create('Die Bezugsperson des Entwurfs ist nicht mehr gueltig.');
  if (Trim(AAuftrag.Feldwert('Name')) = '') and
     (Trim(AAuftrag.Feldwert('Vornamen')) = '') then
    raise Exception.Create('Bitte mindestens Name oder Vornamen eingeben.');
end;

destructor TNeuePersonAuftrag.Destroy;
begin
  FWerte.Free;
  inherited Destroy;
end;

function TNeuePersonAuftrag.Feldwert(const AFeld: string): string;
begin
  Result := FWerte.Values[AFeld];
end;

function TNeuePersonAuftrag.PersonenDaten: TPersonenEntwurfDaten;
begin
  Result.Vater := StrToIntDef(Feldwert('Vater'), 0);
  Result.Mutter := StrToIntDef(Feldwert('Mutter'), 0);
  Result.Name := Feldwert('Name');
  Result.Vornamen := Feldwert('Vornamen');
  Result.Geschlecht := Feldwert('Geschlecht');
  Result.Religion := Feldwert('Religion');
  Result.Beruf := Feldwert('Beruf');
  Result.Gebtag := Feldwert('Gebtag');
  Result.Gebmonat := Feldwert('Gebmonat');
  Result.Gebjahr := Feldwert('Gebjahr');
  Result.Gebort := Feldwert('Gebort');
  Result.Tauftag := Feldwert('Tauftag');
  Result.Taufmonat := Feldwert('Taufmonat');
  Result.Taufjahr := Feldwert('Taufjahr');
  Result.Taufort := Feldwert('Taufort');
  Result.Taufpat := Feldwert('Taufpat');
  Result.Lebensort := Feldwert('Lebensort');
  Result.Sttag := Feldwert('Sttag');
  Result.Stmonat := Feldwert('Stmonat');
  Result.Stjahr := Feldwert('Stjahr');
  Result.Stort := Feldwert('Stort');
  Result.Todesurs := Feldwert('Todesurs');
  Result.Begtag := Feldwert('Begtag');
  Result.Begmonat := Feldwert('Begmonat');
  Result.Begjahr := Feldwert('Begjahr');
  Result.Begort := Feldwert('Begort');
  Result.Quelleg := Feldwert('Quelleg');
  Result.Quellet := Feldwert('Quellet');
  Result.Quelles := Feldwert('Quelles');
  Result.Quelleb := Feldwert('Quelleb');
  Result.Quelle := Feldwert('Quelle');
  Result.Lebt := Feldwert('Lebt');
  Result.Namex := Feldwert('Namex');
  Result.IDNR := Feldwert('IDNR');
  Result.Kistat := Feldwert('Kistat');
  Result.Hausname := Feldwert('Hausname');
  Result.Rufname := Feldwert('Rufname');
  Result.Kommentar := Feldwert('Kommentar');
end;

function TNeuePersonAuftrag.ErzeugeBeziehungsPlan(
  ANeuePersonNummer: Integer): TPersonenAenderungen;
var
  aenderung: TPersonenAenderung;
begin
  if ANeuePersonNummer <= 0 then
    raise Exception.Create('Fuer den Beziehungsplan muss eine neue Personennummer vorliegen.');
  if (Beziehung <> npbAllgemein) and (AktuellePersonNummer <= 0) then
    raise Exception.Create('Fuer den Beziehungsplan fehlt die aktuelle Person.');

  SetLength(Result, 0);
  if Beziehung = npbAllgemein then Exit;
  case Beziehung of
    npbVater, npbMutter:
      begin
        { Der neue Vater/die neue Mutter wird bei der bestehenden aktuellen
          Person in der passenden Elternspalte vermerkt. }
        SetLength(Result, 1);
        aenderung.Art := paaElternverweis;
        aenderung.PersonNummer := AktuellePersonNummer;
        if Beziehung = npbVater then
          aenderung.Elternfeld := pefVater
        else
          aenderung.Elternfeld := pefMutter;
        aenderung.Wert := ANeuePersonNummer;
        aenderung.PartnerNummer := 0;
        Result[0] := aenderung;
      end;
    npbPartnerMann, npbPartnerFrau, npbPartner:
      begin
        SetLength(Result, 2);
        aenderung.Art := paaPartnerverbindung;
        aenderung.PersonNummer := AktuellePersonNummer;
        aenderung.PartnerNummer := ANeuePersonNummer;
        aenderung.Verbindungsart := EheVerbindungEheschliessung;
        aenderung.Elternfeld := pefVater;
        aenderung.Wert := 0;
        Result[0] := aenderung;
        aenderung.PersonNummer := ANeuePersonNummer;
        aenderung.PartnerNummer := AktuellePersonNummer;
        aenderung.Verbindungsart := EheVerbindungEheschliessung;
        Result[1] := aenderung;
      end;
    npbKind:
      begin
        SetLength(Result, 1);
        aenderung.Art := paaElternverweis;
        aenderung.PersonNummer := ANeuePersonNummer;
        if UpperCase(Trim(Feldwert('BezugspersonGeschlecht'))) = 'M' then
          aenderung.Elternfeld := pefVater
        else
          aenderung.Elternfeld := pefMutter;
        aenderung.Wert := AktuellePersonNummer;
        aenderung.PartnerNummer := 0;
        Result[0] := aenderung;
      end;
    npbBruder, npbSchwester, npbGeschwister:
      begin
        SetLength(Result, 0);
        if AktuellerVaterNummer > 0 then
        begin
          SetLength(Result, Length(Result) + 1);
          aenderung.Art := paaElternverweis;
          aenderung.PersonNummer := ANeuePersonNummer;
          aenderung.Elternfeld := pefVater;
          aenderung.Wert := AktuellerVaterNummer;
          aenderung.PartnerNummer := 0;
          Result[High(Result)] := aenderung;
        end;
        if AktuelleMutterNummer > 0 then
        begin
          SetLength(Result, Length(Result) + 1);
          aenderung.Art := paaElternverweis;
          aenderung.PersonNummer := ANeuePersonNummer;
          aenderung.Elternfeld := pefMutter;
          aenderung.Wert := AktuelleMutterNummer;
          aenderung.PartnerNummer := 0;
          Result[High(Result)] := aenderung;
        end;
      end;
  end;
end;

constructor TPersonenEntwurfViewModel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDataset := TClientDataSet.Create(Self);
  DefiniereEntwurfsfelder;
  FDataset.CreateDataSet;
  FStatus := pesInaktiv;
end;

procedure TPersonenEntwurfViewModel.SetzeAktionen(
  const AAktionen: IPersonenEntwurfAktionen);
begin
  FAktionen := AAktionen;
end;

function TPersonenEntwurfViewModel.BeginneEntwurfAusAktuellemBezug(
  ABeziehung: TNeuePersonBeziehung): Boolean;
var
  bezug: TPersonenBezug;
begin
  if not Assigned(FAktionen) then
    raise Exception.Create('Fuer den Personenentwurf ist kein Host-Aktionsvertrag gesetzt.');
  bezug := FAktionen.PersonenBezugErmitteln;
  BeginneEntwurf(bezug.Nummer, ABeziehung, bezug.Geschlecht,
    bezug.VaterNummer, bezug.MutterNummer);
  Result := True;
end;

procedure TPersonenEntwurfViewModel.SetzePersonenname(const AName: string);
begin
  if FStatus <> pesErfassung then
    raise Exception.Create('Es gibt keinen aktiven Personenentwurf.');
  if FDataset.State = dsBrowse then
    FDataset.Edit;
  FDataset.FieldByName('Name').AsString := AName;
end;

function TPersonenEntwurfViewModel.Bestaetigen: Integer;
var
  auftrag: TNeuePersonAuftrag;
begin
  if not Assigned(FAktionen) then
    raise Exception.Create('Fuer die Bestaetigung ist kein Host-Aktionsvertrag gesetzt.');
  auftrag := ErzeugeBestaetigungsAuftrag;
  try
    Result := FAktionen.PersonenEntwurfBestaetigen(auftrag);
  finally
    auftrag.Free;
  end;
  BestaetigungAbgeschlossen;
end;

procedure TPersonenEntwurfViewModel.Abbrechen;
begin
  VerwerfeEntwurf;
end;

procedure TPersonenEntwurfViewModel.DefiniereEntwurfsfelder;
begin
  { Schema und Laengen entsprechen den Table1-Feldern, die in den Personen-
    Frames erfasst bzw. bei der spaeteren Uebernahme gebraucht werden. }
  FDataset.FieldDefs.Add('Nummer', ftInteger, 0, False);
  FDataset.FieldDefs.Add('Vater', ftInteger, 0, False);
  FDataset.FieldDefs.Add('Mutter', ftInteger, 0, False);
  FDataset.FieldDefs.Add('BezugspersonGeschlecht', ftString, 1, False);
  FDataset.FieldDefs.Add('BezugspersonVater', ftInteger, 0, False);
  FDataset.FieldDefs.Add('BezugspersonMutter', ftInteger, 0, False);
  FDataset.FieldDefs.Add('Name', ftString, 45, False);
  FDataset.FieldDefs.Add('Vornamen', ftString, 45, False);
  FDataset.FieldDefs.Add('Geschlecht', ftString, 1, False);
  FDataset.FieldDefs.Add('Religion', ftString, 2, False);
  FDataset.FieldDefs.Add('Beruf', ftString, 70, False);
  FDataset.FieldDefs.Add('Gebtag', ftString, 2, False);
  FDataset.FieldDefs.Add('Gebmonat', ftString, 2, False);
  FDataset.FieldDefs.Add('Gebjahr', ftString, 4, False);
  FDataset.FieldDefs.Add('Gebort', ftString, 40, False);
  FDataset.FieldDefs.Add('Tauftag', ftString, 2, False);
  FDataset.FieldDefs.Add('Taufmonat', ftString, 2, False);
  FDataset.FieldDefs.Add('Taufjahr', ftString, 4, False);
  FDataset.FieldDefs.Add('Taufort', ftString, 40, False);
  FDataset.FieldDefs.Add('Taufpat', ftString, 120, False);
  FDataset.FieldDefs.Add('Lebensort', ftString, 80, False);
  FDataset.FieldDefs.Add('Sttag', ftString, 2, False);
  FDataset.FieldDefs.Add('Stmonat', ftString, 2, False);
  FDataset.FieldDefs.Add('Stjahr', ftString, 4, False);
  FDataset.FieldDefs.Add('Stort', ftString, 40, False);
  FDataset.FieldDefs.Add('Todesurs', ftString, 40, False);
  FDataset.FieldDefs.Add('Begtag', ftString, 2, False);
  FDataset.FieldDefs.Add('Begmonat', ftString, 2, False);
  FDataset.FieldDefs.Add('Begjahr', ftString, 4, False);
  FDataset.FieldDefs.Add('Begort', ftString, 40, False);
  FDataset.FieldDefs.Add('Quelleg', ftString, 150, False);
  FDataset.FieldDefs.Add('Quellet', ftString, 150, False);
  FDataset.FieldDefs.Add('Quelles', ftString, 150, False);
  FDataset.FieldDefs.Add('Quelleb', ftString, 150, False);
  FDataset.FieldDefs.Add('Quelle', ftString, 150, False);
  FDataset.FieldDefs.Add('Lebt', ftString, 1, False);
  FDataset.FieldDefs.Add('Namex', ftString, 60, False);
  FDataset.FieldDefs.Add('IDNR', ftString, 10, False);
  FDataset.FieldDefs.Add('Kistat', ftString, 2, False);
  FDataset.FieldDefs.Add('Hausname', ftString, 70, False);
  FDataset.FieldDefs.Add('Rufname', ftString, 40, False);
  FDataset.FieldDefs.Add('Kommentar', ftMemo, 0, False);
end;

procedure TPersonenEntwurfViewModel.BeginneEntwurf(
  AAktuellePersonNummer: Integer; ABeziehung: TNeuePersonBeziehung;
  const AAktuellesGeschlecht: string; AVaterNummer, AMutterNummer: Integer);
var
  geschlecht: string;
begin
  if (ABeziehung <> npbAllgemein) and (AAktuellePersonNummer <= 0) then
    raise Exception.Create('Fuer einen Personenentwurf muss eine aktuelle Person ausgewaehlt sein.');

  geschlecht := UpperCase(Trim(AAktuellesGeschlecht));
  if ABeziehung = npbAllgemein then
  begin
    AAktuellePersonNummer := 0;
    geschlecht := '';
    AVaterNummer := 0;
    AMutterNummer := 0;
  end;
  if (ABeziehung = npbBruder) or (ABeziehung = npbSchwester) or
     (ABeziehung = npbGeschwister) then
    if (AVaterNummer <= 0) and (AMutterNummer <= 0) then
      raise Exception.Create('Ein Geschwisterentwurf braucht mindestens einen bekannten gemeinsamen Elternteil.');
  if (ABeziehung = npbKind) and (geschlecht <> 'M') and
     (geschlecht <> 'W') and (geschlecht <> 'D') then
    raise Exception.Create('Fuer die Beziehung Kind muss das Geschlecht der Bezugsperson bekannt sein.');
  VerwerfeEntwurf;
  FAktuellePersonNummer := AAktuellePersonNummer;
  FBeziehung := ABeziehung;
  FDataset.Append;
  FDataset.FieldByName('Geschlecht').AsString := GeschlechtFuer(ABeziehung);
  FDataset.FieldByName('Lebt').AsString := 'n';
  FDataset.FieldByName('BezugspersonGeschlecht').AsString := geschlecht;
  FDataset.FieldByName('BezugspersonVater').AsInteger := AVaterNummer;
  FDataset.FieldByName('BezugspersonMutter').AsInteger := AMutterNummer;

  { Eine Geschwisterperson uebernimmt die bereits bekannten Eltern.
    Ein neuer Elternteil wird dagegen spaeter als Beziehung zur aktuellen
    Person gespeichert, nicht als Elternteil des neuen Datensatzes. }
  if (ABeziehung = npbBruder) or (ABeziehung = npbSchwester) or
     (ABeziehung = npbGeschwister) then
  begin
    FDataset.FieldByName('Vater').AsInteger := AVaterNummer;
    FDataset.FieldByName('Mutter').AsInteger := AMutterNummer;
  end;

  { Bei einem Kind wird die aktuelle Person als passender Elternteil des
    Entwurfs vorgemerkt; der zweite Elternteil bleibt optional. }
  if ABeziehung = npbKind then
    if geschlecht = 'M' then
      FDataset.FieldByName('Vater').AsInteger := AAktuellePersonNummer
    else
      FDataset.FieldByName('Mutter').AsInteger := AAktuellePersonNummer;

  FStatus := pesErfassung;
end;

procedure TPersonenEntwurfViewModel.VerwerfeEntwurf;
begin
  if FDataset.State in [dsEdit, dsInsert] then
    FDataset.Cancel;
  if FDataset.Active then
    FDataset.EmptyDataSet;
  FStatus := pesInaktiv;
  FAktuellePersonNummer := 0;
end;

function TPersonenEntwurfViewModel.ErzeugeBestaetigungsAuftrag:
  TNeuePersonAuftrag;
var
  i: Integer;
  feld: TField;
begin
  if FStatus <> pesErfassung then
    raise Exception.Create('Es gibt keinen aktiven Personenentwurf.');

  FDataset.CheckBrowseMode;
  if (Trim(FDataset.FieldByName('Name').AsString) = '') and
     (Trim(FDataset.FieldByName('Vornamen').AsString) = '') then
    raise Exception.Create('Bitte mindestens Name oder Vornamen eingeben.');

  Result := TNeuePersonAuftrag.Create;
  try
    Result.AktuellePersonNummer := FAktuellePersonNummer;
    Result.AktuellerVaterNummer := FDataset.FieldByName('BezugspersonVater').AsInteger;
    Result.AktuelleMutterNummer := FDataset.FieldByName('BezugspersonMutter').AsInteger;
    Result.Beziehung := FBeziehung;
    for i := 0 to FDataset.FieldCount - 1 do
    begin
      feld := FDataset.Fields[i];
      Result.Werte.Values[feld.FieldName] := feld.AsString;
    end;
  except
    Result.Free;
    raise;
  end;
end;

procedure TPersonenEntwurfViewModel.BestaetigungAbgeschlossen;
begin
  VerwerfeEntwurf;
end;

class function TPersonenEntwurfViewModel.GeschlechtFuer(
  ABeziehung: TNeuePersonBeziehung): string;
begin
  case ABeziehung of
    npbVater, npbPartnerMann, npbBruder:
      Result := 'm';
    npbMutter, npbPartnerFrau, npbSchwester:
      Result := 'w';
    npbKind:
      Result := '';
  else
    Result := '';
  end;
end;

end.
