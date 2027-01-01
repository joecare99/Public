unit TestVirtuelleFelder;

interface

uses TestFramework;

type
  TVirtuelleFelderTests = class(TTestCase)
  published
    procedure TestGeschuetzteZeilenNurAmKommentarAnfang;
    procedure TestKommentartextAendernErhaeltVirtuelleZeilen;
    procedure TestKommentarzeilenMitAusrufezeichenBleibenSichtbar;
    procedure TestUIDBleibtStabilUndWirdErgaenzt;
    procedure TestCHANWirdErsetztUndBewahrtAndereZeilen;
    procedure TestTitelBearbeitungBewahrtUnterfelder;
    procedure TestAngefuegteMetadatenBleibenGetrennt;
    procedure TestNeutralisierungBewahrtDatenUndZeilenenden;
    procedure TestCHANErkenntNurVorhandeneZeitwerte;
    procedure TestSichtbarerKommentarFiltertNurDenKopf;
    procedure TestAusgabePersonenfelderMitOptionen;
    procedure TestFamiliennameAlsNamexAnteil;
    procedure TestNamexEditorenSynchronisierenVirtuelleWerte;
  end;

implementation

uses SysUtils, Classes, DB, DBClient, Forms, Controls, Graphics,
  AHNVirtuelleFelder, AHNFamilienname, AHNVirtuelleEditoren;

procedure TVirtuelleFelderTests.TestFamiliennameAlsNamexAnteil;
var
  Teile: TNamexTeile;
  Namex: string;
begin
  ZerlegeNamex('AKA1; AKA2 verh. FAM1; FAM2', Teile);
  CheckEquals('AKA1, AKA2', Teile.Alias);
  CheckEquals('FAM1, FAM2', Teile.Familienname);
  CheckEquals(Ord(nfaVerheiratet), Ord(Teile.Art));

  Namex := SetzeNamexAlias('AKA1; AKA2 verh. FAM1; FAM2', 'AKA3; AKA4');
  CheckEquals('AKA3, AKA4 verh. FAM1, FAM2', Namex);
  CheckEquals('AKA1, AKA2 marr. Neue Familie',
    SetzeNamexFamilienname('AKA1; AKA2 marr. Alte Familie', 'Neue Familie'));
  CheckEquals('verh. Muster', SetzeNamexFamilienname('', 'Muster'));
  ZerlegeNamex('verh. Muster', Teile);
  CheckEquals('', Teile.Alias);
  CheckEquals('Muster', Teile.Familienname);

  ZerlegeNamex('AKA (Mayer)', Teile);
  CheckEquals('AKA', Teile.Alias);
  CheckEquals('Mayer', Teile.Familienname);
  CheckEquals('AKA (Meyer)',
    SetzeNamexFamilienname('AKA (Mayer)', 'Meyer'));
  CheckEquals('AKA', SetzeNamexFamilienname('AKA (Mayer)', ''));

  Namex := SetzeNamexFamilienname(StringOfChar('A', 55), 'Müller, Meyer');
  Namex := KuerzeNamex(Namex, 60);
  Check(Length(Namex) <= 60, 'Namex bleibt innerhalb der Feldgroesse');
  ZerlegeNamex(Namex, Teile);
  CheckEquals('Müller, Meyer', Teile.Familienname,
    'Familiennamen haben beim Kuerzen Vorrang');
end;

procedure TVirtuelleFelderTests.TestNamexEditorenSynchronisierenVirtuelleWerte;
var
  Formular: TForm;
  Daten: TClientDataSet;
  Quelle: TDataSource;
  AliasEdit: TPersonenAKAEdit;
  FamiliennameEdit: TPersonenFamiliennameEdit;
begin
  Application.Initialize;
  Formular := TForm.Create(nil);
  try
    Daten := TClientDataSet.Create(Formular);
    Daten.FieldDefs.Add('Namex', ftString, 60);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('Namex').AsString := 'AKA1; AKA2 marr. FAM1; FAM2';
    Daten.Post;
    Quelle := TDataSource.Create(Formular);
    Quelle.DataSet := Daten;
    AliasEdit := TPersonenAKAEdit.Create(Formular);
    AliasEdit.Parent := Formular;
    AliasEdit.DataField := 'Namex';
    AliasEdit.DataSource := Quelle;
    FamiliennameEdit := TPersonenFamiliennameEdit.Create(Formular);
    FamiliennameEdit.Parent := Formular;
    FamiliennameEdit.DataField := 'Namex';
    FamiliennameEdit.DataSource := Quelle;
    Formular.Show;
    Application.ProcessMessages;
    CheckEquals('AKA1, AKA2', AliasEdit.Text);
    CheckEquals('FAM1, FAM2', FamiliennameEdit.Text);

    Daten.Edit;
    FamiliennameEdit.SetFocus;
    FamiliennameEdit.Text := 'Mueller, Schork';
    Daten.Post;
    CheckEquals('AKA1, AKA2 marr. Mueller, Schork',
      Daten.FieldByName('Namex').AsString);
    CheckEquals('AKA1, AKA2', AliasEdit.Text);

    Daten.Edit;
    AliasEdit.SetFocus;
    AliasEdit.Text := 'Neuer AKA 1; Neuer AKA 2';
    Daten.Post;
    CheckEquals('Neuer AKA 1, Neuer AKA 2 marr. Mueller, Schork',
      Daten.FieldByName('Namex').AsString);
    CheckEquals('Mueller, Schork', FamiliennameEdit.Text);

    Daten.Edit;
    FamiliennameEdit.SetFocus;
    FamiliennameEdit.Text := StringOfChar('X', 70);
    Check(FamiliennameEdit.ShowHint, 'Ueberlaenge wird angezeigt');
    Check(FamiliennameEdit.Color <> clWindow,
      'Ueberlaenge wird vor dem Speichern rot markiert');
    Daten.Post;
    CheckEquals(60, Length(Daten.FieldByName('Namex').AsString));
    CheckEquals(54, Length(FamiliennameEdit.Text));
  finally
    Formular.Free;
  end;
end;

procedure TVirtuelleFelderTests.TestGeschuetzteZeilenNurAmKommentarAnfang;
var
  Virtuell, Sichtbar: string;
begin
  TrenneKommentar('!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10 +
    'Eigener Kommentar'#13#10'!Diese spaetere Zeile ist sichtbar',
    Virtuell, Sichtbar);
  CheckEquals('!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10, Virtuell);
  CheckEquals('Eigener Kommentar'#13#10'!Diese spaetere Zeile ist sichtbar',
    Sichtbar);
end;

procedure TVirtuelleFelderTests.TestKommentartextAendernErhaeltVirtuelleZeilen;
begin
  CheckEquals('!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10 +
    'Neuer Kommentar', KommentarMitText(
    '!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10'Alter Kommentar',
    'Neuer Kommentar'#13#10));
end;

procedure TVirtuelleFelderTests.TestKommentarzeilenMitAusrufezeichenBleibenSichtbar;
var
  S, Virtuell, Sichtbar: string;
begin
  S := KommentarMitText('!GEDCOM UID: abc'#13#10'Alt',
    '!Kommentar'#13#10'\!Literaler Backslash');
  TrenneKommentar(S, Virtuell, Sichtbar);
  CheckEquals('!GEDCOM UID: abc'#13#10, Virtuell);
  CheckEquals('!Kommentar'#13#10'\!Literaler Backslash', Sichtbar);
end;

procedure TVirtuelleFelderTests.TestUIDBleibtStabilUndWirdErgaenzt;
var
  A, B: string;
begin
  CheckEquals('abc', PersonenUID('!GEDCOM _UID: abc'#13#10'Kommentar'));
  CheckEquals('xyz', PersonenUID('!GEDCOM UID:'#13#10'!GEDCOM _UID: xyz'));
  CheckEquals('', PersonenUID('Kommentar'#13#10'!GEDCOM UID: fremd'));
  A := PersonenUIDErgaenzen('Kommentar');
  Check(HatPersonenUID(A));
  B := PersonenUIDErgaenzen(A);
  CheckEquals(A, B, 'Eine vorhandene UID darf nicht ersetzt werden');
end;

procedure TVirtuelleFelderTests.TestCHANWirdErsetztUndBewahrtAndereZeilen;
var
  S: string;
begin
  S := PersonenCHANSetzen('!GEDCOM UID: abc'#13#10 +
    '!GEDCOM CHAN:'#13#10'!  DATE: 01 JAN 1900'#13#10 +
    '!GEDCOM TITL: Sir'#13#10'Kommentar', EncodeDate(2020, 2, 3));
  Check(HatPersonenCHAN(S));
  Check(Pos('01 JAN 1900', S) = 0);
  Check(Pos('!GEDCOM UID: abc', S) > 0);
  Check(Pos('!GEDCOM TITL: Sir', S) > 0);
  Check(Pos('Kommentar', S) > 0);
end;

procedure TVirtuelleFelderTests.TestTitelBearbeitungBewahrtUnterfelder;
var
  S: string;
begin
  S := TitelImKommentarSetzen(
    '!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10 +
    '!  DATE: 1900'#13#10'!GEDCOM TITL: Baron'#13#10'Notiz',
    'Dr.\; med.; Lord');
  CheckEquals('Dr.\; med.; Lord', TitelFuerBearbeitung(S));
  Check(Pos('!Titel: Dr.; med.', S) > 0);
  Check(Pos('!  DATE: 1900', S) > 0);
  Check(Pos('!GEDCOM UID: abc', S) > 0);
  Check(Pos('Notiz', S) > 0);
end;

procedure TVirtuelleFelderTests.TestNeutralisierungBewahrtDatenUndZeilenenden;
var
  Alt, Neu: string;
begin
  Alt := '!GEDCOM _UID: abc'#10'!GEDCOM TITL: Dr.'#13#10 +
    '!  DATE: 1998'#10'!GEDCOM TITL: Baron'#13 +
    '!GEDCOM CHAN:'#10'!  DATE: 23 JUN 2012'#13#10 +
    '!    TIME: 19:30:10'#10'!  NOTE: Zusatz'#13#10 +
    '\!Sichtbar'#13#10'Ende'#13#10;
  Neu := '!UID: abc'#10'!Titel: Dr.'#13#10 +
    '!  DATE: 1998'#10'!Titel: Baron'#13 +
    '!Letzte Aenderung: 23 JUN 2012 19:30:10'#10 +
    '!  DATE: 23 JUN 2012'#13#10'!    TIME: 19:30:10'#10 +
    '!  NOTE: Zusatz'#13#10'\!Sichtbar'#13#10'Ende'#13#10;
  CheckEquals(Neu, NormalisiereVirtuelleFelder(Alt));
  CheckEquals(Neu, NormalisiereVirtuelleFelder(Neu));
  CheckEquals('abc', PersonenUID(Neu));
  CheckEquals('Dr.; Baron', TitelFuerBearbeitung(Neu));
  CheckEquals('Nur Text'#13#10, NormalisiereVirtuelleFelder('Nur Text'#13#10));
end;

procedure TVirtuelleFelderTests.TestCHANErkenntNurVorhandeneZeitwerte;
var
  S: string;
begin
  Check(not HatPersonenCHAN('!GEDCOM CHAN:'#13#10'!  DATE:'#13#10 +
    '!    TIME: '#13#10'Text'));
  Check(HatPersonenCHAN('!GEDCOM CHAN:'#13#10'!  DATE: 2000'));
  Check(HatPersonenCHAN('!GEDCOM CHAN:'#13#10'!  DATE:'#13#10 +
    '!    TIME: 08:04:03'));
  S := PersonenCHANSetzen('!UID: abc'#13#10 +
    '!Letzte Aenderung: alt'#13#10'!  DATE: alt'#13#10 +
    '!    TIME: alt'#13#10'!  NOTE: Zusatz'#13#10 +
    '!Titel: Sir'#13#10'!Letzte Aenderung: doppelt'#13#10 +
    '!  DATE: doppelt'#13#10'!UID: xyz'#13#10'\!Text'#13#10,
    EncodeDate(2020, 2, 3));
  Check(Pos('!Letzte Aenderung: 2020-02-03 00:00:00', S) > 0);
  Check(Pos('doppelt', S) = 0);
  Check(Pos('!  NOTE: Zusatz', S) > 0);
  Check(Pos('!Titel: Sir', S) > 0);
  Check(Pos('!UID: xyz', S) > 0);
  CheckEquals('!Text'#13#10, SichtbarerKommentar(S));
end;

procedure TVirtuelleFelderTests.TestSichtbarerKommentarFiltertNurDenKopf;
begin
  CheckEquals('', SichtbarerKommentar('!UID: abc'#13#10'!Titel: Dr.'));
  CheckEquals('!Sichtbar'#13#10'!auch sichtbar'#13#10,
    SichtbarerKommentar('!UID: abc'#13#10'\!Sichtbar'#13#10 +
      '!auch sichtbar'#13#10));
  CheckEquals('\!Text', SichtbarerKommentar('\\!Text'));
end;

procedure TVirtuelleFelderTests.TestAusgabePersonenfelderMitOptionen;
const
  Daten = '!GEDCOM TITL: Dr.'#13#10'!Titel: Lord'#13#10 +
    '!GEDCOM _UID: uid-123'#13#10'!GEDCOM CHAN:'#13#10 +
    '!  DATE: 23 JUN 2012'#13#10'!    TIME: 19:30:10'#13#10 +
    '!GEDCOM SOURCE: geheim'#13#10'\!Sichtbar';
begin
  CheckEquals('Titel: Dr.; Lord', PersonenfelderFuerAusgabe(Daten, False, False));
  CheckEquals('Titel: Dr.; Lord'#13#10'UID: uid-123',
    PersonenfelderFuerAusgabe(Daten, True, False));
  CheckEquals('Titel: Dr.; Lord'#13#10'Letzte ' + #196 +
    'nderung: 23 JUN 2012 19:30:10',
    PersonenfelderFuerAusgabe(Daten, False, True));
  CheckEquals('UID: uid-123'#13#10'Letzte ' + #196 + 'nderung: 08:04:03',
    PersonenfelderFuerAusgabe('!UID: uid-123'#13#10 +
      '!Letzte Aenderung: 08:04:03', True, True));
  CheckEquals('', PersonenfelderFuerAusgabe('!Titel:'#13#10 +
    '!GEDCOM CHAN:'#13#10'!  DATE:'#13#10'!  NOTE: geheim', True, True));
end;

procedure TVirtuelleFelderTests.TestAngefuegteMetadatenBleibenGetrennt;
var
  S: string;
begin
  S := KommentarVirtuellErgaenzen('', 'GEDCOM TITL: Dr.');
  S := KommentarVirtuellErgaenzen(S, 'GEDCOM _UID: abc');
  S := KommentarVirtuellErgaenzen(S, 'GEDCOM TITL: Sir');
  CheckEquals('Dr.; Sir', TitelFuerBearbeitung(S));
  Check(HatPersonenUID(S));
  CheckEquals('!GEDCOM TITL: Dr.'#13#10'!GEDCOM _UID: abc'#13#10 +
    '!GEDCOM TITL: Sir', S);
end;

initialization
  RegisterTest(TVirtuelleFelderTests.Suite);
end.
