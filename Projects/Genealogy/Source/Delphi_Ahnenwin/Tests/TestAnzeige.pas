unit TestAnzeige;

{-------------------------------------------------------------------------------
  TestAnzeige - DUnit cases for the person display ViewModel (B4.2).

  The cases cover the pure preparations of TForm1.anzeigen: selection of the
  actions, the "T" marker for comments, the connection texts and markers of the
  family references, the parent lines and the age at the wedding from
  AHNHelpers. The cases run without forms and without the database, so no
  process argument, INI file, BDE or data directory is touched.
-------------------------------------------------------------------------------}

interface

uses
  TestFramework, SysUtils, AHNAnzeigeVM, AHNPersonenlisteVertrag;

type
  TAnzeigeViewModelTests = class(TTestCase)
  published
    procedure TestPersonAusgewaehltNull;
    procedure TestPersonAusgewaehltPositiv;
    procedure TestPersonAusgewaehltNegativ;
    procedure TestKommentarLeer;
    procedure TestKommentarNurLeerzeichen;
    procedure TestKommentarMitText;
    procedure TestVerbindungenNull;
    procedure TestVerbindungenEins;
    procedure TestVerbindungenDrei;
    procedure TestVerbindungsKennungStandard;
    procedure TestVerbindungsKennungEhes;
    procedure TestGeburtsMarkerGeburt;
    procedure TestGeburtsMarkerTaufe;
    procedure TestGeburtsMarkerLeer;
    procedure TestTodesMarkerSterbe;
    procedure TestTodesMarkerBeerdigung;
    procedure TestTodesMarkerLeer;
    procedure TestElternZeile;
    procedure TestElternZeileGrosseNummer;
    procedure TestPersonenAlterGenau;
    procedure TestPersonenAlterAusTaufe;
    procedure TestPersonenAlterLeer;
    procedure TestSprungdatenUmordnenUndLeeren;
  end;

implementation

procedure TAnzeigeViewModelTests.TestSprungdatenUmordnenUndLeeren;
var
  daten: TPersonenSprungdaten;
  nummer: Integer;
begin
  daten := TPersonenSprungdaten.Create;
  try
    daten.Setze(0, 12);
    daten.Setze(1, 0);
    daten.Setze(2, 34);
    Check(daten.Verschiebe(0, 2));
    Check(not daten.Nummer(0, nummer));
    Check(daten.Nummer(1, nummer));
    CheckEquals(34, nummer);
    Check(daten.Nummer(2, nummer));
    CheckEquals(12, nummer);
    Check(daten.Verschiebe(2, 0));
    Check(daten.Nummer(0, nummer));
    CheckEquals(12, nummer);
    Check(not daten.Verschiebe(-1, 0));
    Check(not daten.Nummer(3, nummer));
    daten.Leeren;
    Check(not daten.Nummer(0, nummer));
  finally
    daten.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPersonAusgewaehltNull;
begin
  CheckFalse(TAnzeigeViewModel.IstPersonAusgewaehlt(0),
    'Nummer 0 ist keine Auswahl');
end;

procedure TAnzeigeViewModelTests.TestPersonAusgewaehltPositiv;
begin
  Check(TAnzeigeViewModel.IstPersonAusgewaehlt(8), 'Nummer 8 ist Auswahl');
end;

procedure TAnzeigeViewModelTests.TestPersonAusgewaehltNegativ;
begin
  CheckFalse(TAnzeigeViewModel.IstPersonAusgewaehlt(-1),
    'negative Nummern sind keine Auswahl');
end;

procedure TAnzeigeViewModelTests.TestKommentarLeer;
begin
  CheckEquals('', TAnzeigeViewModel.KommentarMarker(''), 'kein Marker');
end;

procedure TAnzeigeViewModelTests.TestKommentarNurLeerzeichen;
begin
  CheckEquals('', TAnzeigeViewModel.KommentarMarker('   '),
    'Leerzeichen ist kein Kommentar');
end;

procedure TAnzeigeViewModelTests.TestKommentarMitText;
begin
  CheckEquals('T', TAnzeigeViewModel.KommentarMarker('adoptierte Kinder'),
    'Kommentar wird mit T markiert');
end;

procedure TAnzeigeViewModelTests.TestVerbindungenNull;
begin
  CheckEquals('Keine Verbindung',
    TAnzeigeViewModel.VerbindungenText(0));
end;

procedure TAnzeigeViewModelTests.TestVerbindungenEins;
begin
  CheckEquals('1 Verbindung',
    TAnzeigeViewModel.VerbindungenText(1));
end;

procedure TAnzeigeViewModelTests.TestVerbindungenDrei;
begin
  CheckEquals('3 Verbindungen',
    TAnzeigeViewModel.VerbindungenText(3));
end;

procedure TAnzeigeViewModelTests.TestVerbindungsKennungStandard;
begin
  CheckEquals('o-o', TAnzeigeViewModel.VerbindungsKennung('lebzeitl. Gemeinschaft'));
end;

procedure TAnzeigeViewModelTests.TestVerbindungsKennungEhes;
begin
  CheckEquals('oo', TAnzeigeViewModel.VerbindungsKennung('Ehes. 1890'));
end;

procedure TAnzeigeViewModelTests.TestGeburtsMarkerGeburt;
begin
  CheckEquals('* 1884',
    TAnzeigeViewModel.GeburtsMarker('1884', ''));
end;

procedure TAnzeigeViewModelTests.TestGeburtsMarkerTaufe;
begin
  CheckEquals('~ 1879',
    TAnzeigeViewModel.GeburtsMarker('', '1879'));
end;

procedure TAnzeigeViewModelTests.TestGeburtsMarkerLeer;
begin
  CheckEquals('', TAnzeigeViewModel.GeburtsMarker('', ''));
end;

procedure TAnzeigeViewModelTests.TestTodesMarkerSterbe;
begin
  CheckEquals('1963+ ',
    TAnzeigeViewModel.TodesMarker('02', '02', '1963', '', '', ''));
end;

procedure TAnzeigeViewModelTests.TestTodesMarkerBeerdigung;
begin
  CheckEquals('# 1963',
    TAnzeigeViewModel.TodesMarker('', '', '', '02', '02', '1963'));
end;

procedure TAnzeigeViewModelTests.TestTodesMarkerLeer;
begin
  CheckEquals('',
    TAnzeigeViewModel.TodesMarker('', '', '', '', '', ''));
end;

procedure TAnzeigeViewModelTests.TestElternZeile;
begin
  CheckEquals('     7 Mustermann Hans',
    TAnzeigeViewModel.ElternZeile(7, 'Mustermann', 'Hans'));
end;

procedure TAnzeigeViewModelTests.TestElternZeileGrosseNummer;
begin
  CheckEquals('1234567 Mustermann Hans',
    TAnzeigeViewModel.ElternZeile(1234567, 'Mustermann', 'Hans'),
    'Nummern ueber fuenf Stellen bleiben unverkuerzt');
end;

procedure TAnzeigeViewModelTests.TestPersonenAlterGenau;
begin
  CheckEquals('13 T1 M 98 J ',
    TAnzeigeViewModel.PersonenAlter(
    '21', '01', '1971', '2069', '03', '03', '', '', ''));
end;

procedure TAnzeigeViewModelTests.TestPersonenAlterAusTaufe;
begin
  { Ohne Geburtsjahr greift die Taufe; dann nur Jahre. }
  CheckEquals('60 J ',
    TAnzeigeViewModel.PersonenAlter(
    '', '', '', '1950', '01', '01', '1890', '01', '01'));
end;

procedure TAnzeigeViewModelTests.TestPersonenAlterLeer;
begin
  CheckEquals('',
    TAnzeigeViewModel.PersonenAlter(
    '', '', '', '', '', '', '', '', ''));
end;

initialization
  RegisterTest(TAnzeigeViewModelTests.Suite);
end.
