unit TestGedcomModell;

interface

uses TestFramework;

type
  TGedcomModellTests = class(TTestCase)
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestPersonFamilieUndEreigniskontext;
    procedure TestLeiblicheUndAdoptiveFamilienBleibenGetrennt;
    procedure TestPersonenFaktenMitUnterstruktur;
    procedure TestNotizenMitKontextUndReferenzen;
    procedure TestAliasQuellenUndOrtsdaten;
    procedure TestOriginalOrtsformatUndFPOST;
    procedure TestOrtsnameMitKommaAusLoc;
    procedure TestFamilienWohnortUndAdresse;
    procedure TestRufnameSpitznameUndTodesursache;
    procedure TestVornamenMitKomma;
    procedure TestTagKontexteUndNamensfakten;
    procedure TestTypisierteNamensvarianten;
  private
    FDatei: string;
    procedure Schreibe(const AText: string);
  end;

  TGedcomMusterModellTests = class(TTestCase)
  published
    procedure TestMusterDateiBleibtHierarchisch;
  end;

implementation

uses Windows, SysUtils, Classes, Contnrs, AHNGedcomBaum, AHNGedcomModell;

procedure TGedcomModellTests.SetUp;
var
  Temp: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  GetTempPath(Length(Temp), Temp);
  FDatei := IncludeTrailingPathDelimiter(Temp) +
    Format('ahn_gedcom_modell_%d.ged', [GetCurrentProcessId]);
end;

procedure TGedcomModellTests.TearDown;
begin
  if FileExists(FDatei) then DeleteFile(PChar(FDatei));
  inherited TearDown;
end;

procedure TGedcomModellTests.Schreibe(const AText: string);
var
  S: TStringList;
begin
  S := TStringList.Create;
  try
    S.Text := AText;
    S.SaveToFile(FDatei);
  finally
    S.Free;
  end;
end;

procedure TGedcomModellTests.TestPersonFamilieUndEreigniskontext;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
  F: TGedcomFamilie;
  E1, E2: TGedcomEreignis;
begin
  Schreibe(
    '0 @I1@ INDI'#13#10 +
    '1 NAME Max /Muster/'#13#10 +
    '2 GIVN Max'#13#10 +
    '2 SURN Muster'#13#10 +
    '1 SEX M'#13#10 +
    '1 BIRT'#13#10 +
    '2 DATE 1 JAN 1900'#13#10 +
    '2 PLAC Berlin, Brandenburg, Deutschland'#13#10 +
    '0 @I2@ INDI'#13#10 +
    '1 NAME Anna /Muster/'#13#10 +
    '1 SEX F'#13#10 +
    '0 @F1@ FAM'#13#10 +
    '1 CHIL @I1@'#13#10 +
    '1 MARR'#13#10 +
    '2 DATE 12 SEP 1968'#13#10 +
    '2 TYPE CIVIL'#13#10 +
    '1 MARR'#13#10 +
    '2 DATE 14 SEP 1968'#13#10 +
    '2 TYPE RELI'#13#10 +
    '1 HUSB @I1@'#13#10 +
    '1 WIFE @I2@'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    Check(P <> nil);
    CheckEquals('Max', P.Vornamen);
    CheckEquals('Muster', P.Name);
    CheckEquals('1 JAN 1900', TGedcomEreignis(P.Ereignisse[0]).Datum);
    F := M.Familie('@F1@');
    Check(F <> nil);
    CheckEquals('@I1@', F.Mann);
    CheckEquals('@I2@', F.Frau);
    CheckEquals(1, F.Kinder.Count);
    CheckEquals(2, F.Ereignisse.Count);
    E1 := TGedcomEreignis(F.Ereignisse[0]);
    E2 := TGedcomEreignis(F.Ereignisse[1]);
    CheckEquals('CIVIL', E1.Typ);
    CheckEquals('12 SEP 1968', E1.Datum);
    CheckEquals('RELI', E2.Typ);
    CheckEquals('14 SEP 1968', E2.Datum);
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestVornamenMitKomma;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
begin
  Schreibe('0 @I1@ INDI'#13#10 +
    '1 NAME Max, Franz /Muster/'#13#10 +
    '2 GIVN Max,Franz'#13#10 +
    '2 SURN Muster'#13#10 +
    '0 @I2@ INDI'#13#10 +
    '1 NAME Anna, Maria /Muster/'#13#10 +
    '0 @I3@ INDI'#13#10 +
    '1 NAME Otto /Muster/'#13#10 +
    '2 GIVN Otto,  Emil,,'#13#10 +
    '2 SURN Muster'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    CheckEquals('Max Franz', P.Vornamen);
    CheckEquals('Muster', P.Name);
    P := M.Person('@I2@');
    CheckEquals('Anna Maria', P.Vornamen);
    CheckEquals('Muster', P.Name);
    P := M.Person('@I3@');
    CheckEquals('Otto Emil', P.Vornamen);
    CheckEquals('Muster', P.Name);
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestTypisierteNamensvarianten;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
begin
  Schreibe('0 @I1@ INDI'#13#10 +
    '1 NAME Friedrich /Mueller/'#13#10 +
    '2 TYPE married'#13#10 +
    '1 NAME Friedrich /Mayer/'#13#10 +
    '2 TYPE maiden'#13#10 +
    '0 @I2@ INDI'#13#10 +
    '1 NAME Anna /Schork/'#13#10 +
    '2 TYPE married'#13#10'0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    CheckEquals('Friedrich', P.Vornamen);
    CheckEquals('Mayer', P.Name);
    CheckEquals(1, P.Familiennamen.Count);
    CheckEquals('Mueller', P.Familiennamen[0]);
    P := M.Person('@I2@');
    CheckEquals('Anna', P.Vornamen);
    CheckEquals('', P.Name);
    CheckEquals(1, P.Familiennamen.Count);
    CheckEquals('Schork', P.Familiennamen[0]);
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestTagKontexteUndNamensfakten;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
  F: TGedcomFakt;
begin
  Check(IstEreignis('BIRT'));
  Check(not IstEreignis('birt'));
  CheckEquals('TAUFE', EreignisZielfeld('bapm'));
  CheckEquals('BESTATTUNG', EreignisZielfeld('crem'));
  CheckEquals('TAG:_UNBEKANNT', EreignisZielfeld('_unbekannt'));
  Schreibe('0 @I1@ INDI'#13#10 +
    '1 NAME Anna /Test/'#13#10 +
    '2 NPFX Dr.'#13#10 +
    '3 NOTE Zusatz'#13#10 +
    '1 BIRT'#13#10 +
    '2 PLAC Berlin'#13#10 +
    '3 NOTE Ortsnotiz'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    CheckEquals(1, P.Fakten.Count);
    F := TGedcomFakt(P.Fakten[0]);
    CheckEquals('NAME/NPFX', F.Tag);
    CheckEquals('Dr.', F.Wert);
    CheckEquals(#13#10'  NAME: Anna /Test/'#13#10'  NOTE: Zusatz',
      F.Unterstruktur);
    CheckEquals(2, P.Notizen.Count);
    CheckEquals('NAME/NPFX', TGedcomNotiz(P.Notizen[0]).Kontext);
    CheckEquals('BIRT/PLAC', TGedcomNotiz(P.Notizen[1]).Kontext);
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestOriginalOrtsformatUndFPOST;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
  E: TGedcomEreignis;
begin
  Schreibe(
    '0 HEAD'#13#10'1 PLAC'#13#10'2 FORM place, county, state, country'#13#10 +
    '0 @I1@ INDI'#13#10'1 NAME Max /Muster/'#13#10 +
    '1 BIRT'#13#10'2 PLAC Brosowo,Kulm,Danzig-Westpreussen,Deutsches Reich'#13#10 +
    '3 _LOC @P3@'#13#10 +
    '0 @P3@ _LOC'#13#10'1 NAME Brosowo'#13#10'1 _FPOST PL-86-200'#13#10 +
    '1 _FCNTY Kulm'#13#10'1 _FSTAE Danzig-Westpreussen'#13#10 +
    '1 _FCTRY Deutsches Reich'#13#10'1 _GOV BROOWOJO93FH'#13#10 +
    '1 MAP'#13#10'2 LONG E18.420000'#13#10'2 LATI N53.320000'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    E := TGedcomEreignis(P.Ereignisse[0]);
    CheckEquals('Brosowo', E.Ortsdaten.Name);
    CheckEquals('Kulm', E.Ortsdaten.Kreis);
    CheckEquals('Danzig-Westpreussen', E.Ortsdaten.Bundesland);
    CheckEquals('Deutsches Reich', E.Ortsdaten.Staat);
    CheckEquals('PL-86-200', E.Ortsdaten.PLZ);
    CheckEquals('BROOWOJO93FH', E.Ortsdaten.Gov);
    CheckEquals('N53.320000', E.Ortsdaten.Breite);
    CheckEquals('E18.420000', E.Ortsdaten.Laenge);
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestOrtsnameMitKommaAusLoc;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
  E: TGedcomEreignis;
begin
  Schreibe(
    '0 HEAD'#13#10'1 PLAC'#13#10'2 FORM place, county, state, country'#13#10 +
    '0 @I1@ INDI'#13#10'1 NAME Max /Muster/'#13#10 +
    '1 BIRT'#13#10'2 PLAC Bargen, Asbach'#13#10 +
    '3 _LOC @P1@'#13#10 +
    '0 @P1@ _LOC'#13#10'1 NAME Bargen, Asbach'#13#10 +
    '1 _FCNTY Kreis'#13#10'1 _FSTAE Land'#13#10'1 _FCTRY DE'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    E := TGedcomEreignis(P.Ereignisse[0]);
    CheckEquals('Bargen, Asbach', E.Ortsdaten.Name,
      'Komma im Ortsnamen bleibt aus dem _LOC-Namen erhalten');
    CheckEquals('Kreis', E.Ortsdaten.Kreis);
    CheckEquals('Land', E.Ortsdaten.Bundesland);
    CheckEquals('DE', E.Ortsdaten.Staat);
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestFamilienWohnortUndAdresse;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  F: TGedcomFamilie;
  E: TGedcomEreignis;
begin
  Schreibe('0 @F1@ FAM'#13#10 +
    '1 RESI'#13#10'2 DATE FROM 1990 TO 2000'#13#10 +
    '2 ADDR Musterweg 1'#13#10'3 CONT Hinterhaus'#13#10 +
    '3 ADR1 Musterweg 1'#13#10'3 ADR2 Haus'#13#10 +
    '4 CONC  2'#13#10'4 CONT Etage'#13#10'3 POST 12345'#13#10 +
    '3 CITY Berlin'#13#10'3 STAE Berlin'#13#10'3 CTRY Deutschland'#13#10 +
    '1 ADDR Zweitweg 2'#13#10'2 CITY Bonn'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    F := M.Familie('@F1@');
    CheckEquals(1, F.Ereignisse.Count);
    E := TGedcomEreignis(F.Ereignisse[0]);
    CheckEquals('FROM 1990 TO 2000', E.Datum);
    CheckEquals('Musterweg 1, Hinterhaus, Haus 2, Etage, 12345 Berlin, Berlin, Deutschland',
      E.Adresse);
    CheckEquals(1, F.Fakten.Count);
    CheckEquals('ADDR', TGedcomFakt(F.Fakten[0]).Tag);
    CheckEquals('Zweitweg 2, Bonn', TGedcomFakt(F.Fakten[0]).Wert);
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestRufnameSpitznameUndTodesursache;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
  E: TGedcomEreignis;
begin
  Schreibe('0 @I1@ INDI'#13#10 +
    '1 _RUFNAME Direkt'#13#10 +
    '1 NAME Maximilian /Test/'#13#10 +
    '2 _RUFNAME Max'#13#10'2 NICK Maxi'#13#10 +
    '1 NAME Max /Test/'#13#10 +
    '2 _RUFNAME Anderer'#13#10'2 NICK M'#13#10 +
    '1 DEAT'#13#10'2 CAUS Lungen'#13#10'3 CONC entzuendung'#13#10 +
    '3 CONT nach Krankheit'#13#10 +
    '1 IMMI'#13#10'2 CAUS Arbeit'#13#10'0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    CheckEquals(3, P.Rufnamen.Count);
    CheckEquals('Max', TGedcomFakt(P.Rufnamen[0]).Wert);
    CheckEquals('Direkt', TGedcomFakt(P.Rufnamen[1]).Wert);
    CheckEquals('Anderer', TGedcomFakt(P.Rufnamen[2]).Wert);
    CheckEquals(2, P.Spitznamen.Count);
    CheckEquals('Maxi', TGedcomFakt(P.Spitznamen[0]).Wert);
    E := TGedcomEreignis(P.Ereignisse[0]);
    CheckEquals(1, E.Todesursachen.Count);
    CheckEquals('Lungenentzuendung'#13#10'nach Krankheit',
      TGedcomFakt(E.Todesursachen[0]).Wert);
    CheckEquals(10, TGedcomFakt(E.Todesursachen[0]).Knoten.Zeilennummer);
    E := TGedcomEreignis(P.Ereignisse[1]);
    CheckEquals(0, E.Todesursachen.Count, 'CAUS ausserhalb DEAT ist keine Todesursache');
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestAliasQuellenUndOrtsdaten;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
  E: TGedcomEreignis;
  Q: TGedcomQuelle;
  Ortsname: TGedcomOrtsname;
begin
  Schreibe(
    '0 HEAD'#13#10'1 PLAC'#13#10'2 FORM Ort, Kreis, Bundesland, Staat'#13#10 +
    '0 @I1@ INDI'#13#10'1 NAME Max /Muster/'#13#10 +
    '1 NAME Maximilian /Muster/'#13#10'1 ALIA @I2@'#13#10 +
    '1 ALIA @FEHLT@'#13#10'1 AKA Max M.'#13#10 +
    '1 BIRT'#13#10'2 PLAC Testdorf, Testkreis, Testland, Staat'#13#10 +
    '3 _LOC @P1@'#13#10'2 SOUR @S1@'#13#10'3 PAGE Blatt 3'#13#10 +
    '3 PAGE Blatt 4'#13#10 +
    '2 SOUR @FEHLTS@'#13#10'3 PAGE 99'#13#10 +
    '0 @I2@ INDI'#13#10'1 NAME Anderer /Name/'#13#10 +
    '0 @S1@ SOUR'#13#10'1 TITL Kirchenbuch'#13#10'2 CONC  Band 1'#13#10 +
    '0 @P1@ _LOC'#13#10'1 NAME Testdorf'#13#10'2 LANG German'#13#10 +
    '1 NAME Test Village'#13#10'2 LANG English'#13#10'1 TYPE 39 Ort'#13#10 +
    '1 _POST 12345'#13#10'1 _GOV TEST123'#13#10'1 MAP'#13#10'2 LATI N53.32'#13#10 +
    '2 LONG E18.42'#13#10'1 _LOC @P2@'#13#10 +
    '0 @P2@ _LOC'#13#10'1 NAME Testkreis'#13#10'2 LANG German'#13#10 +
    '1 NAME Sample County'#13#10'2 LANG English'#13#10'1 TYPE 36 Landkreis'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    CheckEquals(3, P.AlternativeNamen.Count);
    CheckEquals('Maximilian Muster', P.AlternativeNamen[0]);
    CheckEquals('Anderer Name', P.AlternativeNamen[1]);
    CheckEquals('Max M.', P.AlternativeNamen[2]);
    CheckEquals('ALIA @FEHLT@', P.OffeneAlias[0]);
    CheckEquals(2, P.Quellen.Count);
    Q := TGedcomQuelle(P.Quellen[0]);
    Check(Q.Aufgeloest);
    Check(Q.Ereignis = TGedcomEreignis(P.Ereignisse[0]));
    CheckEquals('BIRT', Q.Kontext);
    CheckEquals('Kirchenbuch Band 1', Q.Titel);
    CheckEquals('Blatt 3'#13#10'Blatt 4', Q.Seite);
    Q := TGedcomQuelle(P.Quellen[1]);
    Check(not Q.Aufgeloest);
    CheckEquals('99', Q.Seite);
    E := TGedcomEreignis(P.Ereignisse[0]);
    CheckEquals('Testdorf', E.Ortsdaten.Name);
    CheckEquals('Testkreis', E.Ortsdaten.Kreis);
    CheckEquals('Testland', E.Ortsdaten.Bundesland);
    CheckEquals('Staat', E.Ortsdaten.Staat);
    CheckEquals('12345', E.Ortsdaten.PLZ);
    CheckEquals('TEST123', E.Ortsdaten.Gov);
    CheckEquals('N53.32', E.Ortsdaten.Breite);
    CheckEquals('E18.42', E.Ortsdaten.Laenge);
    CheckEquals(4, E.Ortsdaten.Ortsnamen.Count);
    Ortsname := TGedcomOrtsname(E.Ortsdaten.Ortsnamen[1]);
    CheckEquals('Test Village', Ortsname.Wert);
    CheckEquals('English', Ortsname.Sprache);
    CheckEquals('39 Ort', Ortsname.Typ);
    Ortsname := TGedcomOrtsname(E.Ortsdaten.Ortsnamen[3]);
    CheckEquals('Sample County', Ortsname.Wert);
    CheckEquals('English', Ortsname.Sprache);
    CheckEquals('36 Landkreis', Ortsname.Typ);
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestLeiblicheUndAdoptiveFamilienBleibenGetrennt;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
  A, B: TGedcomFamilienbezug;
begin
  Schreibe(
    '0 @I6@ INDI'#13#10 +
    '1 FAMC @F6@'#13#10 +
    '2 PEDI birth'#13#10 +
    '1 FAMC @F7@'#13#10 +
    '2 PEDI adopted'#13#10 +
    '0 @F6@ FAM'#13#10 +
    '1 CHIL @I6@'#13#10 +
    '0 @F7@ FAM'#13#10 +
    '1 CHIL @I6@'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I6@');
    CheckEquals(2, P.KinderFamilien.Count);
    A := TGedcomFamilienbezug(P.KinderFamilien[0]);
    B := TGedcomFamilienbezug(P.KinderFamilien[1]);
    CheckEquals('@F6@', A.Kennung);
    CheckEquals('birth', A.Beziehung);
    CheckEquals('@F7@', B.Kennung);
    CheckEquals('adopted', B.Beziehung);
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestPersonenFaktenMitUnterstruktur;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
  F: TGedcomFakt;
begin
  Schreibe(
    '0 @I1@ INDI'#13#10 +
    '1 NAME Test /Person/'#13#10 +
    '2 TITL kein Personentitel'#13#10 +
    '1 _UID abc'#13#10 +
    '1 CHAN'#13#10 +
    '2 DATE 23 JUN 2012'#13#10 +
    '3 TIME 19:30:10'#13#10 +
    '1 TITL Freiherr'#13#10 +
    '2 DATE 1995'#13#10 +
    '1 PROP Schloss'#13#10 +
    '2 CONC berg'#13#10 +
    '2 CONT bei Bonn'#13#10 +
    '2 DATE 1900'#13#10 +
    '0 @S1@ SOUR'#13#10 +
    '1 TITL kein Personentitel'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    CheckEquals(4, P.Fakten.Count);
    F := TGedcomFakt(P.Fakten[1]);
    CheckEquals('CHAN', string(F.Tag));
    CheckEquals('23 JUN 2012', string(F.AenderungsDatum));
    CheckEquals('19:30:10', string(F.AenderungsZeit));
    CheckEquals(#13#10'  DATE: 23 JUN 2012'#13#10'    TIME: 19:30:10',
      string(F.Unterstruktur));
    F := TGedcomFakt(P.Fakten[2]);
    CheckEquals('Freiherr', string(F.Wert));
    CheckEquals(#13#10'  DATE: 1995', string(F.Unterstruktur));
    F := TGedcomFakt(P.Fakten[3]);
    CheckEquals('Schlossberg'#13#10'bei Bonn', string(F.Wert));
    CheckEquals(#13#10'  DATE: 1900', string(F.Unterstruktur));
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomModellTests.TestNotizenMitKontextUndReferenzen;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  P: TGedcomPerson;
  N: TGedcomNotiz;
begin
  Schreibe(
    '0 @I1@ INDI'#13#10 +
    '1 NAME Test /Person/'#13#10'2 NOTE Namensnotiz'#13#10 +
    '1 OCCU Schreiner'#13#10'2 NOTE Berufsnotiz'#13#10 +
    '1 NOTE Erste'#13#10'2 CONC  Zeile'#13#10'2 CONT  Zweite'#13#10 +
    '1 NOTE @N1@'#13#10 +
    '1 NOTE @FEHLT@'#13#10 +
    '0 @N1@ NOTE Geteilt'#13#10'1 CONC er Text'#13#10'1 CONT Weiter'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    M := TGedcomModell.Create(D);
    P := M.Person('@I1@');
    CheckEquals('Schreiner', string(TGedcomEreignis(P.Ereignisse[0]).Beschreibung));
    CheckEquals(1, TGedcomEreignis(P.Ereignisse[0]).Notizen.Count);
    CheckEquals('Berufsnotiz',
      string(TGedcomNotiz(TGedcomEreignis(P.Ereignisse[0]).Notizen[0]).Text));
    CheckEquals(5, P.Notizen.Count);
    N := TGedcomNotiz(P.Notizen[0]);
    CheckEquals('NAME', string(N.Kontext));
    CheckEquals('Namensnotiz', string(N.Text));
    N := TGedcomNotiz(P.Notizen[1]);
    CheckEquals('OCCU', string(N.Kontext));
    N := TGedcomNotiz(P.Notizen[2]);
    CheckEquals('', string(N.Kontext));
    CheckEquals('Erste Zeile'#13#10' Zweite', string(N.Text));
    N := TGedcomNotiz(P.Notizen[3]);
    CheckEquals('Geteilter Text'#13#10'Weiter', string(N.Text));
    Check(not N.ReferenzFehlt);
    N := TGedcomNotiz(P.Notizen[4]);
    Check(N.ReferenzFehlt);
    CheckEquals('', string(N.Text));
  finally
    M.Free;
    D.Free;
  end;
end;

procedure TGedcomMusterModellTests.TestMusterDateiBleibtHierarchisch;
var
  D: TGedcomDokument;
  M: TGedcomModell;
  I6: TGedcomPerson;
  F1: TGedcomFamilie;
begin
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(GetEnvironmentVariable('AHN_GEDCOM_MUSTER'));
    M := TGedcomModell.Create(D);
    CheckEquals(37, M.Personen.Count);
    CheckEquals(18, M.Familien.Count);
    I6 := M.Person('@I6@');
    Check(I6 <> nil);
    CheckEquals(3, I6.KinderFamilien.Count);
    CheckEquals('birth',
      TGedcomFamilienbezug(I6.KinderFamilien[0]).Beziehung);
    CheckEquals('adopted',
      TGedcomFamilienbezug(I6.KinderFamilien[1]).Beziehung);
    F1 := M.Familie('@F1@');
    Check(F1 <> nil);
    CheckEquals(3, F1.Ereignisse.Count, 'F1 Verlobung und Trauungen');
    CheckEquals('CIVIL',
      TGedcomEreignis(F1.Ereignisse[1]).Typ);
    CheckEquals('RELI',
      TGedcomEreignis(F1.Ereignisse[2]).Typ);
  finally
    M.Free;
    D.Free;
  end;
end;

initialization
  RegisterTest(TGedcomModellTests.Suite);
  if GetEnvironmentVariable('AHN_GEDCOM_MUSTER') <> '' then
    RegisterTest(TGedcomMusterModellTests.Suite);

end.
