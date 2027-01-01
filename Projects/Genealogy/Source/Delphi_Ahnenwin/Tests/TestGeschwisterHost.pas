unit TestGeschwisterHost;

{ W3-Fortsetzung 2026-12-11 (Schritt 6): Host-Gate im AHNGoldenTests-Rumpf.

  TForm1 und DataModule2 stammen aus ihren echten DFMs auf einer frischen
  Temp-Kopie der M12-Fixture. Geprueft werden der DFM-Einbau des
  Geschwister-Frames, die sechs Host-Listen mit dem verbundenen
  ViewModel, der echte Tab-Eintritt sowie die Titel-/Zeilenkette und den
  direkten senderlosen Auswahlvertrag (Plan von W3-Schritt 6). Der Host wird nie als
  Besitzer des ViewModels behandelt: der Frame besitzt es. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids,
  AHNGeschwister;

type
  TGeschwisterHostTests = class(TTestCase)
  published
    procedure TestFrameIstImHostDfmEingebaut;
    procedure TestTabEintrittSetztTitel;
    procedure TestTabEintrittZeilen;
    procedure TestKetteVerdrahtet;
    procedure TestDoppelklickOeffnetPersonSenderlos;
    procedure TestGeschwisterAusFamilienDatenOhneDuplikate;
    procedure TestBruderUndSchwesterStartenFluechtigenEntwurf;
    procedure TestGeometrieLive;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, AHNGeschwisterVM,
  AHNGeschwisterSignale, AHNPersonenEntwurfVM;

procedure TGeschwisterHostTests.TestGeschwisterAusFamilienDatenOhneDuplikate;
const
  Basis = 1900001000;
var
  i, j, nummer, alt, hinzu, ehenHinzu: Integer;
  gefunden: array[1..5] of Integer;
  ehenNummern: array[1..3] of Integer;
  frame: TGeschwisterFrame;
begin
  frame := Form1.GeschwisterFrame;
  alt := DataModule2.tblPersonenNummer.AsInteger;
  hinzu := 0;
  ehenHinzu := 0;
  try
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    for i := 0 to 5 do
      Check(not DataModule2.tblPersonen7.FindKey([Basis + i]));
    for i := 0 to 5 do
    begin
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := Basis + i;
      DataModule2.tblPersonen7Name.AsString := 'Testgeschwister';
      DataModule2.tblPersonen7Geschlecht.AsString := 'M';
      if i < 3 then
        DataModule2.tblPersonen7Vater.AsInteger := Basis + 10
      else if i = 3 then
        DataModule2.tblPersonen7Vater.AsInteger := Basis + 12
      else
        DataModule2.tblPersonen7Vater.AsInteger := Basis + 99;
      if (i <> 2) and (i < 4) then
        DataModule2.tblPersonen7Mutter.AsInteger := Basis + 11
      else if i = 2 then
        DataModule2.tblPersonen7Mutter.AsInteger := Basis + 13
      else
        DataModule2.tblPersonen7Mutter.AsInteger := Basis + 16 + i;
      DataModule2.tblPersonen7.Post;
      Inc(hinzu);
    end;
    DataModule2.tblEhen4.Open;
    for i := 1 to 3 do
    begin
      DataModule2.tblEhen4.Append;
      DataModule2.tblEhen4Nummer.AsInteger := Basis + 10;
      if i < 3 then
        DataModule2.tblEhen4Epnum.AsInteger := Basis + 20
      else
        DataModule2.tblEhen4Epnum.AsInteger := Basis + 21;
      DataModule2.tblEhen4.Post;
      Inc(ehenHinzu);
      ehenNummern[ehenHinzu] := DataModule2.tblEhen4Numr.AsInteger;
    end;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Basis]));
    Form1.anzeigen;
    Form1.tabGeschwisterEnter(nil);
    FillChar(gefunden, SizeOf(gefunden), 0);
    for i := 0 to frame.grdGeschwister.RowCount - 1 do
    begin
      Check(frame.VM.Sprungnummer(i, nummer));
      Check(nummer <> Basis, 'die ausgewaehlte Person ist kein Geschwister');
      j := nummer - Basis;
      Check((j >= 1) and (j <= 5), 'unerwartetes Geschwister');
      if (j >= 1) and (j <= 5) then
      begin
        Inc(gefunden[j]);
        if j = 1 then
          CheckEquals('G', frame.grdGeschwister.Cells[4, i])
        else if j <= 3 then
          CheckEquals('H', frame.grdGeschwister.Cells[4, i]);
        if j >= 4 then
          CheckEquals('S', frame.grdGeschwister.Cells[4, i]);
      end;
    end;
    for i := 1 to 5 do CheckEquals(1, gefunden[i], 'jedes Geschwister genau einmal');
    Form1.tabGeschwisterEnter(nil);
    CheckEquals(5, frame.grdGeschwister.RowCount, 'Refresh erzeugt keine Duplikate');
  finally
    DataModule2.tblEhen4.IndexName := '';
    for i := 1 to ehenHinzu do
      if DataModule2.tblEhen4.FindKey([ehenNummern[i]]) then
        DataModule2.tblEhen4.Delete;
    DataModule2.tblPersonen7.IndexName := '';
    for i := 0 to hinzu - 1 do
      if DataModule2.tblPersonen7.FindKey([Basis + i]) then
        DataModule2.tblPersonen7.Delete;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([alt]);
    Form1.anzeigen;
  end;
end;

procedure TGeschwisterHostTests.TestFrameIstImHostDfmEingebaut;
var
  frame: TGeschwisterFrame;
  vmTitel: TGeschwisterTitelEreignis;
  vmLeeren: TGeschwisterLeerenEreignis;
  vmZeilen: TGeschwisterZeilenEreignis;
  vmSkalieren: TGeschwisterSkalierenEreignis;
  vmZeilenhoehe: TGeschwisterZeilenhoeheEreignis;
  vmSpaltenbreiten: TGeschwisterSpaltenbreitenEreignis;
  textHandler: TGeschwisterTextEreignis;
  zeilenHandler: TGeschwisterZeilenAktionEreignis;
  aktionen: IGeschwisterAktionen;
begin
  Check(Form1.FindComponent('GeschwisterFrame') is TGeschwisterFrame,
    'Hauptformular hostet TGeschwisterFrame');
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(frame.FindComponent('lblWert26') is TLabel,
    'Label26 ist ein Kind des Host-Frames (Frame-Kind)');
  Check(frame.FindComponent('grdGeschwister') is TStringGrid,
    'StringGrid4 ist ein Kind des Host-Frames (Frame-Grid)');
  { Schritt 6: FormCreate meldet gefuehlt ueber die Kette die Spaltenbreiten;
    die Sicht legt sie aus der Grid-Breite neu fest (Originalregel). Die
    abgelegten DFM-Werte 54/245/64/64/33 prueft der reine Frame-Test. }
  Check(frame.grdGeschwister.Width = 398, 'Grid-Breite aus dem Frame-DFM unveraendert');
  Check(frame.grdGeschwister.ColWidths[0] =
    Round(frame.grdGeschwister.Width * 1.3 / 10), 'Spalte 0 folgt der FormCreate-Ableitung');
  Check(frame.grdGeschwister.ColWidths[1] =
    Round(frame.grdGeschwister.Width * 4.5 / 10), 'Spalte 1 folgt der FormCreate-Ableitung');
  Check(frame.grdGeschwister.ColWidths[2] =
    Round(frame.grdGeschwister.Width * 1.2 / 10), 'Spalte 2 folgt der FormCreate-Ableitung');
  Check(frame.grdGeschwister.ColWidths[3] =
    Round(frame.grdGeschwister.Width * 1.2 / 10), 'Spalte 3 folgt der FormCreate-Ableitung');
  Check(frame.grdGeschwister.ColWidths[4] =
    Round(frame.grdGeschwister.Width * 1.5 / 10), 'Spalte 4 folgt der FormCreate-Ableitung');
  { Schritt 6: der Host besitzt seine sechs Listen. }
  Check(Assigned(Form1.GeschwisterTitelEreignisse),
    'Host besitzt die Titelliste des Geschwister-Tabs');
  Check(Assigned(Form1.GeschwisterLeerenEreignisse),
    'Host besitzt die Leerenliste des Geschwister-Tabs');
  Check(Assigned(Form1.GeschwisterZeilenEreignisse),
    'Host besitzt die Zeilenliste des Geschwister-Tabs');
  Check(Assigned(Form1.GeschwisterSkalierenEreignisse),
    'Host besitzt die Skalierliste des Geschwister-Tabs');
  Check(Assigned(Form1.GeschwisterZeilenhoeheEreignisse),
    'Host besitzt die Zeilenhoehliste des Geschwister-Tabs');
  Check(Assigned(Form1.GeschwisterSpaltenbreitenEreignisse),
    'Host besitzt die Spaltenbreitenliste des Geschwister-Tabs');
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  if Assigned(frame.VM) then
  begin
    vmTitel := frame.VM.TitelEingetroffen;
    vmLeeren := frame.VM.LeerenEingetroffen;
    vmZeilen := frame.VM.ZeilenEingetroffen;
    vmSkalieren := frame.VM.SkalierenEingetroffen;
    vmZeilenhoehe := frame.VM.ZeilenhoeheEingetroffen;
    vmSpaltenbreiten := frame.VM.SpaltenbreitenEingetroffen;
    textHandler := frame.ViewTitelAusfuehren;
    zeilenHandler := frame.ViewZeileAusfuehren;
    Check(Form1.GetInterface(IGeschwisterAktionen, aktionen),
      'Der Host implementiert den senderlosen Auswahlvertrag');
    Check(Assigned(aktionen), 'Host-Interface ist gesetzt');
    Check(Assigned(frame.GeschwisterAktionen),
      'Die Verdrahtung setzt das Interface direkt am Frame');
    Check(Form1.GeschwisterTitelEreignisse.Enthaelt(
      TMethod(vmTitel).Code, TMethod(vmTitel).Data),
      'Das VM steht in der Host-Titelliste');
    Check(Form1.GeschwisterLeerenEreignisse.Enthaelt(
      TMethod(vmLeeren).Code, TMethod(vmLeeren).Data),
      'Das VM steht in der Host-Leerenliste');
    Check(Form1.GeschwisterZeilenEreignisse.Enthaelt(
      TMethod(vmZeilen).Code, TMethod(vmZeilen).Data),
      'Das VM steht in der Host-Zeilenliste');
    Check(Form1.GeschwisterSkalierenEreignisse.Enthaelt(
      TMethod(vmSkalieren).Code, TMethod(vmSkalieren).Data),
      'Das VM steht in der Host-Skalierliste');
    Check(Form1.GeschwisterZeilenhoeheEreignisse.Enthaelt(
      TMethod(vmZeilenhoehe).Code, TMethod(vmZeilenhoehe).Data),
      'Das VM steht in der Host-Zeilenhoehliste');
    Check(Form1.GeschwisterSpaltenbreitenEreignisse.Enthaelt(
      TMethod(vmSpaltenbreiten).Code, TMethod(vmSpaltenbreiten).Data),
      'Das VM steht in der Host-Spaltenbreitenliste');
    Check(frame.VM.AktionTexte.Enthaelt(textHandler),
      'Der View steht in der Titel-Aktionsliste des VMs');
    Check(frame.VM.AktionZeilen.Enthaelt(zeilenHandler),
      'Der View steht in der Zeilen-Aktionsliste des VMs');
    Check(TMethod(vmTitel).Data = frame.VM,
      'Abonnent des Host-Listen gehoert zum ViewModel, nicht zum Host');
  end;
end;

procedure TGeschwisterHostTests.TestTabEintrittSetztTitel;
var
  frame: TGeschwisterFrame;
  erwartet: AnsiString;
begin
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Form1.tabGeschwisterEnter(nil);
  erwartet := TGeschwisterViewModel.Titel(DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString, DataModule2.tblPersonenGebtag.AsString,
    DataModule2.tblPersonenGebmonat.AsString, DataModule2.tblPersonenGebjahr.AsString,
    DataModule2.tblPersonenTauftag.AsString, DataModule2.tblPersonenTaufmonat.AsString,
    DataModule2.tblPersonenTaufjahr.AsString);
  CheckEquals(erwartet, frame.lblWert26.Caption,
    'Titel ueber die Kette aus den echten Daten und der Originalregel');
  CheckEquals(Round((Form1.tabGeschwister.Width - frame.lblWert26.Width) / 2.0),
    frame.lblWert26.Left,
    'Zentrierung mit der echten TabSheet5-Breite unveraendert');
end;

procedure TGeschwisterHostTests.TestTabEintrittZeilen;
var
  frame: TGeschwisterFrame;
begin
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Form1.tabGeschwisterEnter(nil);
  Check(Copy(frame.lblWert26.Caption, 1, 17) = 'Geschwister von: ',
    'Titel hat den unveraenderten Kopf aus den echten Daten');
  Check(frame.ZeilenAnzahl >= 1,
    'Die Kette bleibt auf mindestens eine Sicht-Zeile stabil');
end;

procedure TGeschwisterHostTests.TestKetteVerdrahtet;
var
  frame: TGeschwisterFrame;
  vmTitel: TGeschwisterTitelEreignis;
  textHandler: TGeschwisterTextEreignis;
  zeilenHandler: TGeschwisterZeilenAktionEreignis;
  aktionen: IGeschwisterAktionen;
begin
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  if not Assigned(frame.VM) then
    Exit;
  vmTitel := frame.VM.TitelEingetroffen;
  textHandler := frame.ViewTitelAusfuehren;
  zeilenHandler := frame.ViewZeileAusfuehren;
  Check(Form1.GetInterface(IGeschwisterAktionen, aktionen),
    'Host implementiert IGeschwisterAktionen');
  Check(Form1.GeschwisterTitelEreignisse.Enthaelt(
    TMethod(vmTitel).Code, TMethod(vmTitel).Data),
    'Titelkette: ViewModel abonniert die Host-Liste');
  Check(frame.VM.AktionTexte.Enthaelt(textHandler),
    'View ausgefuehrt: Titel-Aktion steht auf der Aktionsliste');
  Check(frame.VM.AktionZeilen.Enthaelt(zeilenHandler),
    'View ausgefuehrt: Zeilen-Aktion steht auf der Aktionsliste');
  Check(Assigned(aktionen) and Assigned(frame.GeschwisterAktionen),
    'Die Gegenrichtung verwendet direkt das Host-Interface');
end;

procedure TGeschwisterHostTests.TestDoppelklickOeffnetPersonSenderlos;
var
  frame: TGeschwisterFrame;
  nummer: Integer;
begin
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;

  { Der aktuelle Datensatz wird nur erneut gefunden/angezeigt; es wird kein
    BDE-Datensatz geaendert. Damit prueft der Golden-Test den echten
    Interface-Pfad bis zum Host-Handler. }
  nummer := DataModule2.tblPersonenNummer.AsInteger;
  frame.VM.LeerenEingetroffen(nil);
  frame.VM.ZeilenEingetroffen(nil, 1, nummer, '', '', '', '', '', '', '', '',
    '', '', '', 'S', 0, 0, 0, 'S');
  frame.grdGeschwister.Cells[0, 0] := 'abweichende Anzeige';
  frame.GeschwisterDoppelklick(nil);

  CheckEquals(nummer, DataModule2.tblPersonenNummer.AsInteger,
    'Die Nummer aus dem ViewModel wird am BDE-Datensatz gefunden');
  Check(Form1.pagWert1.ActivePage = Form1.tabBearbeiten,
    'Die senderlose Hostaktion wechselt wie bisher zur Personenanzeige');

  { Der alte, senderbehaftete Handler bleibt fuer bestehende Aufrufer als
    Kompatibilitaetspfad erhalten. }
  Form1.GeschwisterPersonOeffnen(nil, nummer);
  CheckEquals(nummer, DataModule2.tblPersonenNummer.AsInteger,
    'Der bisherige Host-Handler bleibt aufrufbar');
end;

procedure TGeschwisterHostTests.TestBruderUndSchwesterStartenFluechtigenEntwurf;
var
  frame: TGeschwisterFrame;
  bezugNummer: Integer;
  alterVater, alteMutter: Integer;
begin
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(Assigned(frame), 'Geschwisterframe vorhanden');
  if not Assigned(frame) then Exit;

  bezugNummer := DataModule2.tblPersonenNummer.AsInteger;
  alterVater := DataModule2.tblPersonenVater.AsInteger;
  alteMutter := DataModule2.tblPersonenMutter.AsInteger;
  if (alterVater <= 0) and (alteMutter <= 0) then
  begin
    { Die Fixture-Person ohne Eltern bleibt unangetastet: der Host muss
      Geschwisterentwuerfe ohne gemeinsame Eltern ablehnen. }
    Form1.BruderEntwurfBeginnen;
    Check(not Form1.DetailsFrame.PersonenEntwurfAktiv,
      'Ohne bekannten Elternteil wird kein Bruderentwurf begonnen');
    Form1.SchwesterEntwurfBeginnen;
    Check(not Form1.DetailsFrame.PersonenEntwurfAktiv,
      'Ohne bekannten Elternteil wird kein Schwesterentwurf begonnen');
    Exit;
  end;

  Form1.DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbBruder);
  CheckEquals(alterVater,
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Vater').AsInteger);
  CheckEquals(alteMutter,
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Mutter').AsInteger);
  Form1.DetailsFrame.VerwerfePersonenEntwurf;

  frame.BruderHinzufuegenClick(nil);
  Check(Form1.DetailsFrame.PersonenEntwurfAktiv,
    'Kontextmenue beginnt den Bruderentwurf');
  Check(Ord(npbBruder) = Ord(Form1.DetailsFrame.PersonenEntwurfBeziehung),
    'Beziehungstyp des Entwurfs ist Bruder');
  Check(DataModule2.tblPersonen.FindKey([bezugNummer]),
    'Der Bruderentwurf hat keinen Datensatz in Table1 eingefuegt');
  Form1.DetailsFrame.VerwerfePersonenEntwurf;

  frame.SchwesterHinzufuegenClick(nil);
  Check(Form1.DetailsFrame.PersonenEntwurfAktiv,
    'Kontextmenue beginnt den Schwesterentwurf');
  Check(Ord(npbSchwester) = Ord(Form1.DetailsFrame.PersonenEntwurfBeziehung),
    'Beziehungstyp des Entwurfs ist Schwester');
  Check(DataModule2.tblPersonen.FindKey([bezugNummer]),
    'Die aktuelle Person bleibt im vorhandenen Table1');
  Form1.DetailsFrame.VerwerfePersonenEntwurf;
end;

procedure TGeschwisterHostTests.TestGeometrieLive;
var
  frame: TGeschwisterFrame;
begin
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Form1.GeschwisterZeilenhoeheEreignisse.Melden(nil, 16);
  Check(frame.grdGeschwister.DefaultRowHeight = 16,
    'Die Zeilenhoehe des Gitters folgt der Host-Meldung live');
end;

initialization
  RegisterTest(TGeschwisterHostTests.Suite);
end.
