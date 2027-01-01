unit TestPersonenEntwurf;

interface

uses
  SysUtils, TestFramework, DB, DBClient, AHNPersonenEntwurfVM, AHNWinModel,
  AHNPersonenDaten, AHNPersonenNummernVM, AHNPersonenNummern,
  AHNListenFortschrittVertrag;

implementation

type
  TIDNummernProbe = class
    ErsteID, ZweiteID, Ablauf: string;
    IDLesungen: Integer;
    function Lesen(AFeld: TIDNummernFeld): string;
  end;

  TPersonennummerProbe = class
    Ablauf: string;
    procedure Details(AHatVornamen: Boolean; ARegel: TPersonennummerVergaberegel);
    procedure Eintrag(AHatVornamen: Boolean; ARegel: TPersonennummerVergaberegel);
  end;

  TPersonenEntwurfAktionenProbe = class(TInterfacedObject,
    IPersonenEntwurfAktionen)
  public
    Bezug: TPersonenBezug;
    Bestataetigungen: Integer;
    BestataetigteNummer: Integer;
    CheckAuftrag: Boolean;
    AuftragName: string;
    function PersonenBezugErmitteln: TPersonenBezug;
    function PersonenEntwurfBestaetigen(
      AAuftrag: TNeuePersonAuftrag): Integer;
  end;

type
  TPersonenEntwurfTests = class(TTestCase)
  private
    FVM: TPersonenEntwurfViewModel;
    FAktionen: IPersonenEntwurfAktionen;
    FProbe: TPersonenEntwurfAktionenProbe;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestEntwurfIstEigenstaendigesMemoryDataset;
    procedure TestFreierEntwurfHatKeineFamilienbeziehung;
    procedure TestAlleBeziehungenSetzenGeschlecht;
    procedure TestKindBehaeltAktuellePersonAlsElternteil;
    procedure TestGeschwisterUebernimmtBeideEltern;
    procedure TestGeschlechtsneutraleFamilienentwuerfe;
    procedure TestAbbrechenVerwirftDenEntwurf;
    procedure TestBestaetigungErzeugtNurEinenAuftrag;
    procedure TestLeererEntwurfKannNichtBestaetigtWerden;
    procedure TestBestaetigungsauftragValidieren;
    procedure TestKindMitDiverserBezugsperson;
    procedure TestBeziehungsplanVaterUndMutter;
    procedure TestBeziehungsplanPartnerIstGegenseitig;
    procedure TestBeziehungsplanKindUndGeschwister;
    procedure TestExpliziteBestaetigungLaeuftUeberFachvertrag;
    procedure TestEntwurfLiefertTypisiertePersonendaten;
    procedure TestVornamenNormalisierungUndEntwurf;
    procedure TestPersonennummerVergaberegeln;
    procedure TestIDNummernRegelnLesenBedingt;
  end;

function TIDNummernProbe.Lesen(AFeld: TIDNummernFeld): string;
begin
  if AFeld = idfID then
  begin
    Ablauf := Ablauf + 'I';
    Inc(IDLesungen);
    if IDLesungen = 1 then Result := ErsteID else Result := ZweiteID;
  end
  else
  begin
    Ablauf := Ablauf + 'N';
    Result := '42';
  end;
end;

procedure TPersonenEntwurfTests.TestIDNummernRegelnLesenBedingt;
var
  Probe: TIDNummernProbe;
begin
  Probe := TIDNummernProbe.Create;
  try
    CheckEquals('', BerechneAktualisierteID(inaLoeschen, Probe.Lesen));
    CheckEquals('', Probe.Ablauf);
    CheckEquals('42', BerechneAktualisierteID(inaErsetzen, Probe.Lesen));
    CheckEquals('N', Probe.Ablauf);
    Probe.Ablauf := '';
    Probe.ErsteID := ' '#9;
    CheckEquals('42', BerechneAktualisierteID(inaErgaenzen, Probe.Lesen));
    CheckEquals('IN', Probe.Ablauf);
    Probe.Ablauf := '';
    Probe.IDLesungen := 0;
    Probe.ErsteID := 'ALT';
    Probe.ZweiteID := 'NEU ';
    CheckEquals('NEU  42', BerechneAktualisierteID(inaErgaenzen, Probe.Lesen));
    CheckEquals('IIN', Probe.Ablauf);
  finally
    Probe.Free;
  end;
end;

procedure TPersonennummerProbe.Details(AHatVornamen: Boolean;
  ARegel: TPersonennummerVergaberegel);
begin
  if AHatVornamen then Ablauf := Ablauf + 'D1' else Ablauf := Ablauf + 'D0';
  if ARegel(False, 0) <> pnvKeine then Ablauf := Ablauf + '!';
end;

procedure TPersonennummerProbe.Eintrag(AHatVornamen: Boolean;
  ARegel: TPersonennummerVergaberegel);
begin
  if AHatVornamen then Ablauf := Ablauf + 'E1' else Ablauf := Ablauf + 'E0';
  if ARegel(False, 0) <> pnvNeu then Ablauf := Ablauf + '!';
end;

procedure TPersonenEntwurfTests.TestPersonennummerVergaberegeln;
begin
  Check(DetailsNummernvergabe(False, 0) = pnvKeine);
  Check(DetailsNummernvergabe(True, 0) = pnvNeu);
  Check(DetailsNummernvergabe(True, -1) = pnvNeu);
  Check(DetailsNummernvergabe(True, 7) = pnvReserve);
  Check(EintragNummernvergabe(False, 0) = pnvNeu);
  Check(EintragNummernvergabe(True, 0) = pnvKeine);
  Check(EintragNummernvergabe(True, -1) = pnvKeine);
  Check(EintragNummernvergabe(True, 7) = pnvReserve);
end;

procedure TPersonenEntwurfTests.TestVornamenNormalisierungUndEntwurf;
var
  Probe: TPersonennummerProbe;
  Nummern: TPersonenNummernViewModel;
begin
  Probe := TPersonennummerProbe.Create;
  Nummern := TPersonenNummernViewModel.Create(Probe.Details, Probe.Eintrag);
  try
    Nummern.DetailsVornamenVerlassen(' Anna ', True);
    CheckEquals('', Probe.Ablauf);
    Nummern.DetailsVornamenVerlassen('  ', False);
    Nummern.DetailsVornamenVerlassen(' Anna ', False);
    Nummern.EintragVornamenVerlassen(' '#9);
    Nummern.EintragVornamenVerlassen(' Anna ');
    CheckEquals('D0D1E0E1', Probe.Ablauf);
  finally
    Nummern.Free;
    Probe.Free;
  end;
end;

procedure TPersonenEntwurfTests.TestEntwurfLiefertTypisiertePersonendaten;
var
  Auftrag: TNeuePersonAuftrag;
  Daten: TPersonenEntwurfDaten;
begin
  Auftrag := TNeuePersonAuftrag.Create;
  try
    Auftrag.Werte.Values['Vater'] := '42';
    Auftrag.Werte.Values['Mutter'] := 'ungueltig';
    Auftrag.Werte.Values['Name'] := ' Muster ';
    Auftrag.Werte.Values['Gebjahr'] := '1900';
    Auftrag.Werte.Values['Quelleg'] := 'Quelle=1';
    Auftrag.Werte.Values['Kommentar'] := 'Erste'#13#10'Zweite';
    Daten := Auftrag.PersonenDaten;
    CheckEquals(42, Daten.Vater);
    CheckEquals(0, Daten.Mutter);
    CheckEquals(' Muster ', Daten.Name);
    CheckEquals('', Daten.Vornamen);
    CheckEquals('1900', Daten.Gebjahr);
    CheckEquals('Quelle=1', Daten.Quelleg);
    CheckEquals('Erste'#13#10'Zweite', Daten.Kommentar);
  finally
    Auftrag.Free;
  end;
end;

function TPersonenEntwurfAktionenProbe.PersonenBezugErmitteln: TPersonenBezug;
begin
  Result := Bezug;
end;

function TPersonenEntwurfAktionenProbe.PersonenEntwurfBestaetigen(
  AAuftrag: TNeuePersonAuftrag): Integer;
begin
  Inc(Bestataetigungen);
  CheckAuftrag := AAuftrag <> nil;
  if AAuftrag <> nil then
    AuftragName := AAuftrag.Feldwert('Name');
  Result := 77;
  BestataetigteNummer := Result;
end;

procedure TPersonenEntwurfTests.SetUp;
begin
  inherited SetUp;
  FVM := TPersonenEntwurfViewModel.Create(nil);
  FProbe := TPersonenEntwurfAktionenProbe.Create;
  FAktionen := FProbe;
end;

procedure TPersonenEntwurfTests.TearDown;
begin
  FVM.Free;
  FVM := nil;
  FAktionen := nil;
  FProbe := nil;
  inherited TearDown;
end;

procedure TPersonenEntwurfTests.TestBestaetigungsauftragValidieren;
var
  Auftrag: TNeuePersonAuftrag;
  Fehler: string;

  procedure Pruefe(AWert: TNeuePersonAuftrag; const AErwartet: string);
  begin
    Fehler := '';
    try
      TNeuePersonAuftrag.PruefeBestaetigung(AWert);
    except
      on E: Exception do Fehler := E.Message;
    end;
    CheckEquals(AErwartet, Fehler);
  end;
begin
  Pruefe(nil, 'Kein Personenentwurf zur Bestaetigung vorhanden.');
  Auftrag := TNeuePersonAuftrag.Create;
  try
    Pruefe(Auftrag, 'Die Bezugsperson des Entwurfs ist nicht mehr gueltig.');
    Auftrag.AktuellePersonNummer := 1;
    Auftrag.Werte.Values['Name'] := ' ';
    Pruefe(Auftrag, 'Bitte mindestens Name oder Vornamen eingeben.');
    Auftrag.Werte.Values['Vornamen'] := 'Anna';
    Pruefe(Auftrag, '');
    Auftrag.Werte.Values['Vornamen'] := '';
    Auftrag.Werte.Values['Name'] := 'Muster';
    Pruefe(Auftrag, '');
  finally
    Auftrag.Free;
  end;
end;

procedure TPersonenEntwurfTests.TestEntwurfIstEigenstaendigesMemoryDataset;
begin
  Check(FVM.Dataset is TClientDataSet);
  Check(FVM.Dataset.Active);
  Check(FVM.Dataset.FindField('Name') <> nil);
  Check(FVM.Dataset.FindField('Vater') <> nil);
  Check(FVM.Dataset.FindField('Mutter') <> nil);
  CheckEquals(0, FVM.Dataset.RecordCount);
  CheckEquals(Ord(pesInaktiv), Ord(FVM.Status));
end;

procedure TPersonenEntwurfTests.TestFreierEntwurfHatKeineFamilienbeziehung;
var
  Auftrag: TNeuePersonAuftrag;
  Plan: TPersonenAenderungen;
begin
  FVM.BeginneEntwurf(0, npbAllgemein, '', 0, 0);
  try
    CheckEquals(0, FVM.AktuellePersonNummer);
    CheckEquals(0, FVM.Dataset.FieldByName('Vater').AsInteger);
    CheckEquals(0, FVM.Dataset.FieldByName('Mutter').AsInteger);
    CheckEquals('', FVM.Dataset.FieldByName('Geschlecht').AsString);
    FVM.Dataset.FieldByName('Name').AsString := 'Zeuge';
    Auftrag := FVM.ErzeugeBestaetigungsAuftrag;
    try
      CheckEquals(0, Auftrag.AktuellePersonNummer);
      Plan := Auftrag.ErzeugeBeziehungsPlan(99);
      CheckEquals(0, Length(Plan));
    finally
      Auftrag.Free;
    end;
  finally
    FVM.VerwerfeEntwurf;
  end;
end;

procedure TPersonenEntwurfTests.TestAlleBeziehungenSetzenGeschlecht;
begin
  CheckEquals('m', TPersonenEntwurfViewModel.GeschlechtFuer(npbVater));
  CheckEquals('w', TPersonenEntwurfViewModel.GeschlechtFuer(npbMutter));
  CheckEquals('m', TPersonenEntwurfViewModel.GeschlechtFuer(npbPartnerMann));
  CheckEquals('w', TPersonenEntwurfViewModel.GeschlechtFuer(npbPartnerFrau));
  CheckEquals('', TPersonenEntwurfViewModel.GeschlechtFuer(npbKind));
  CheckEquals('m', TPersonenEntwurfViewModel.GeschlechtFuer(npbBruder));
  CheckEquals('w', TPersonenEntwurfViewModel.GeschlechtFuer(npbSchwester));
end;

procedure TPersonenEntwurfTests.TestKindBehaeltAktuellePersonAlsElternteil;
begin
  FVM.BeginneEntwurf(42, npbKind, 'W', 10, 11);
  CheckEquals(0, FVM.Dataset.FieldByName('Vater').AsInteger);
  CheckEquals(42, FVM.Dataset.FieldByName('Mutter').AsInteger);
  CheckEquals('', FVM.Dataset.FieldByName('Geschlecht').AsString,
    'Das Geschlecht des Kindes ist eine eigene Eingabe');
end;

procedure TPersonenEntwurfTests.TestGeschlechtsneutraleFamilienentwuerfe;
var
  Auftrag: TNeuePersonAuftrag;
  Plan: TPersonenAenderungen;
begin
  FVM.BeginneEntwurf(42, npbGeschwister, 'd', 10, 11);
  CheckEquals('', FVM.Dataset.FieldByName('Geschlecht').AsString);
  CheckEquals(10, FVM.Dataset.FieldByName('Vater').AsInteger);
  CheckEquals(11, FVM.Dataset.FieldByName('Mutter').AsInteger);
  FVM.Dataset.FieldByName('Name').AsString := 'Test';
  Auftrag := FVM.ErzeugeBestaetigungsAuftrag;
  try
    Plan := Auftrag.ErzeugeBeziehungsPlan(77);
    CheckEquals(2, Length(Plan));
  finally
    Auftrag.Free;
  end;
  FVM.BeginneEntwurf(42, npbPartner, 'd', 10, 11);
  CheckEquals('', FVM.Dataset.FieldByName('Geschlecht').AsString);
  FVM.Dataset.FieldByName('Name').AsString := 'Test';
  Auftrag := FVM.ErzeugeBestaetigungsAuftrag;
  try
    Plan := Auftrag.ErzeugeBeziehungsPlan(78);
    CheckEquals(2, Length(Plan));
    CheckEquals(42, Plan[0].PersonNummer);
    CheckEquals(78, Plan[1].PersonNummer);
  finally
    Auftrag.Free;
  end;
end;

procedure TPersonenEntwurfTests.TestGeschwisterUebernimmtBeideEltern;
begin
  FVM.BeginneEntwurf(42, npbBruder, 'm', 10, 11);
  CheckEquals(10, FVM.Dataset.FieldByName('Vater').AsInteger);
  CheckEquals(11, FVM.Dataset.FieldByName('Mutter').AsInteger);
  CheckEquals('m', FVM.Dataset.FieldByName('Geschlecht').AsString);
end;

procedure TPersonenEntwurfTests.TestAbbrechenVerwirftDenEntwurf;
begin
  FVM.BeginneEntwurf(42, npbVater, 'w', 10, 11);
  FVM.Dataset.FieldByName('Name').AsString := 'Beispiel';
  FVM.VerwerfeEntwurf;
  CheckEquals(0, FVM.Dataset.RecordCount);
  CheckEquals(Ord(pesInaktiv), Ord(FVM.Status));
  CheckEquals(0, FVM.AktuellePersonNummer);
end;

procedure TPersonenEntwurfTests.TestBestaetigungErzeugtNurEinenAuftrag;
var
  auftrag: TNeuePersonAuftrag;
begin
  FVM.BeginneEntwurf(42, npbPartnerFrau, 'm', 10, 11);
  FVM.Dataset.FieldByName('Name').AsString := 'Muster';
  FVM.Dataset.FieldByName('Vornamen').AsString := 'Ada';
  FVM.Dataset.FieldByName('Beruf').AsString := 'Lehrerin';
  auftrag := FVM.ErzeugeBestaetigungsAuftrag;
  try
    CheckEquals(42, auftrag.AktuellePersonNummer);
    CheckEquals(Ord(npbPartnerFrau), Ord(auftrag.Beziehung));
    CheckEquals('Muster', auftrag.Feldwert('Name'));
    CheckEquals('Ada', auftrag.Feldwert('Vornamen'));
    CheckEquals('w', auftrag.Feldwert('Geschlecht'));
    CheckEquals('Lehrerin', auftrag.Feldwert('Beruf'));
    CheckEquals(1, FVM.Dataset.RecordCount,
      'Das Erzeugen des Auftrags persistiert den Entwurf nicht');
    CheckEquals(Ord(pesErfassung), Ord(FVM.Status),
      'Erst der spaetere Host-Commit schliesst den Entwurf');
  finally
    auftrag.Free;
  end;
end;

procedure TPersonenEntwurfTests.TestLeererEntwurfKannNichtBestaetigtWerden;
var
  auftrag: TNeuePersonAuftrag;
begin
  FVM.BeginneEntwurf(42, npbSchwester, 'w', 10, 11);
  auftrag := nil;
  try
    auftrag := FVM.ErzeugeBestaetigungsAuftrag;
    Fail('Leerer Namensentwurf wurde unerwartet bestaetigt');
  except
    on E: Exception do
      Check(Pos('Name', E.Message) > 0);
  end;
  auftrag.Free;
  CheckEquals(1, FVM.Dataset.RecordCount,
    'Der nicht bestaetigte Entwurf bleibt bis zur expliziten Abbruchaktion erhalten');
  CheckEquals(Ord(pesErfassung), Ord(FVM.Status));
end;

procedure TPersonenEntwurfTests.TestKindMitDiverserBezugsperson;
var
  Auftrag: TNeuePersonAuftrag;
  Plan: TPersonenAenderungen;
begin
    FVM.BeginneEntwurf(42, npbKind, 'd', 0, 0);
    CheckEquals(42, FVM.Dataset.FieldByName('Mutter').AsInteger);
    CheckEquals(0, FVM.Dataset.FieldByName('Vater').AsInteger);
    FVM.Dataset.FieldByName('Name').AsString := 'Test';
    Auftrag := FVM.ErzeugeBestaetigungsAuftrag;
    try
      Plan := Auftrag.ErzeugeBeziehungsPlan(77);
      CheckEquals(1, Length(Plan));
      CheckEquals(Ord(pefMutter), Ord(Plan[0].Elternfeld));
      CheckEquals(42, Plan[0].Wert);
    finally
      Auftrag.Free;
      try
        FVM.BeginneEntwurf(43, npbKind, '', 0, 0);
        Fail('Kindentwurf fuer unbekanntes Geschlecht wurde akzeptiert');
      except
        on E: Exception do Check(Pos('Geschlecht', E.Message) > 0);
      end;
  end;
end;

procedure TPersonenEntwurfTests.TestBeziehungsplanVaterUndMutter;
var
  auftrag: TNeuePersonAuftrag;
  plan: TPersonenAenderungen;
begin
  FVM.BeginneEntwurf(42, npbVater, 'w', 10, 11);
  FVM.Dataset.FieldByName('Name').AsString := 'Vater';
  auftrag := FVM.ErzeugeBestaetigungsAuftrag;
  try
    plan := auftrag.ErzeugeBeziehungsPlan(77);
    CheckEquals(1, Length(plan));
    CheckEquals(Ord(paaElternverweis), Ord(plan[0].Art));
    CheckEquals(42, plan[0].PersonNummer);
    CheckEquals(Ord(pefVater), Ord(plan[0].Elternfeld));
    CheckEquals(77, plan[0].Wert);
  finally
    auftrag.Free;
  end;

  FVM.BeginneEntwurf(42, npbMutter, 'm', 10, 11);
  FVM.Dataset.FieldByName('Name').AsString := 'Mutter';
  auftrag := FVM.ErzeugeBestaetigungsAuftrag;
  try
    plan := auftrag.ErzeugeBeziehungsPlan(78);
    CheckEquals(Ord(pefMutter), Ord(plan[0].Elternfeld));
    CheckEquals(78, plan[0].Wert);
  finally
    auftrag.Free;
  end;
end;

procedure TPersonenEntwurfTests.TestBeziehungsplanPartnerIstGegenseitig;
var
  auftrag: TNeuePersonAuftrag;
  plan: TPersonenAenderungen;
begin
  FVM.BeginneEntwurf(42, npbPartnerFrau, 'm', 10, 11);
  FVM.Dataset.FieldByName('Vornamen').AsString := 'Partner';
  auftrag := FVM.ErzeugeBestaetigungsAuftrag;
  try
    plan := auftrag.ErzeugeBeziehungsPlan(77);
    CheckEquals(2, Length(plan));
    CheckEquals(Ord(paaPartnerverbindung), Ord(plan[0].Art));
    CheckEquals(42, plan[0].PersonNummer);
    CheckEquals(77, plan[0].PartnerNummer);
    CheckEquals(77, plan[1].PersonNummer);
    CheckEquals(42, plan[1].PartnerNummer);
  finally
    auftrag.Free;
  end;
end;

procedure TPersonenEntwurfTests.TestBeziehungsplanKindUndGeschwister;
var
  auftrag: TNeuePersonAuftrag;
  plan: TPersonenAenderungen;
begin
  FVM.BeginneEntwurf(42, npbKind, 'M', 10, 11);
  FVM.Dataset.FieldByName('Name').AsString := 'Kind';
  auftrag := FVM.ErzeugeBestaetigungsAuftrag;
  try
    plan := auftrag.ErzeugeBeziehungsPlan(77);
    CheckEquals(1, Length(plan));
    CheckEquals(77, plan[0].PersonNummer);
    CheckEquals(Ord(pefVater), Ord(plan[0].Elternfeld));
    CheckEquals(42, plan[0].Wert);
  finally
    auftrag.Free;
  end;

  FVM.BeginneEntwurf(42, npbSchwester, 'W', 10, 11);
  FVM.Dataset.FieldByName('Name').AsString := 'Schwester';
  auftrag := FVM.ErzeugeBestaetigungsAuftrag;
  try
    plan := auftrag.ErzeugeBeziehungsPlan(78);
    CheckEquals(2, Length(plan));
    CheckEquals(Ord(pefVater), Ord(plan[0].Elternfeld));
    CheckEquals(10, plan[0].Wert);
    CheckEquals(Ord(pefMutter), Ord(plan[1].Elternfeld));
    CheckEquals(11, plan[1].Wert);
  finally
    auftrag.Free;
  end;
end;

procedure TPersonenEntwurfTests.TestExpliziteBestaetigungLaeuftUeberFachvertrag;
begin
  FProbe.Bezug.Nummer := 42;
  FProbe.Bezug.Geschlecht := 'M';
  FProbe.Bezug.VaterNummer := 10;
  FProbe.Bezug.MutterNummer := 11;
  FVM.SetzeAktionen(FAktionen);
  Check(FVM.BeginneEntwurfAusAktuellemBezug(npbVater));
  FVM.Dataset.FieldByName('Name').AsString := 'Probe';
  CheckEquals(77, FVM.Bestaetigen);
  CheckEquals(1, FProbe.Bestataetigungen);
  Check(FProbe.CheckAuftrag);
  CheckEquals('Probe', FProbe.AuftragName);
  CheckEquals(77, FProbe.BestataetigteNummer);
  CheckEquals(0, FVM.Dataset.RecordCount,
    'Nach erfolgreichem Host-Commit ist der fluechtige Entwurf geschlossen');
  CheckEquals(Ord(pesInaktiv), Ord(FVM.Status));
end;

initialization
  RegisterTest(TPersonenEntwurfTests.Suite);

end.
