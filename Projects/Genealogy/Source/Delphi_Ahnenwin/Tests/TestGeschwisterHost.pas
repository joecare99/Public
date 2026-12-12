unit TestGeschwisterHost;

{ W3-Fortsetzung 2026-12-11 (Schritt 6): Host-Gate im AHNGoldenTests-Rumpf.

  TForm1 und DataModule2 stammen aus ihren echten DFMs auf einer frischen
  Temp-Kopie der M12-Fixture. Geprueft werden der DFM-Einbau des
  Geschwister-Frames, die sechs Host-Listen mit dem verbundenen
  ViewModel, der echte Tab-Eintritt sowie die vollstaendige Ereigniskette
  Titel/Zeilen/Doppelklick (Plan von W3-Schritt 6). Der Host wird nie als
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
    procedure TestGeometrieLive;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, AHNGeschwisterVM,
  AHNGeschwisterSignale;

procedure TGeschwisterHostTests.TestFrameIstImHostDfmEingebaut;
var
  frame: TGeschwisterFrame;
  vmTitel: TGeschwisterTitelEreignis;
  vmLeeren: TGeschwisterLeerenEreignis;
  vmZeilen: TGeschwisterZeilenEreignis;
  vmSkalieren: TGeschwisterSkalierenEreignis;
  vmZeilenhoehe: TGeschwisterZeilenhoeheEreignis;
  vmSpaltenbreiten: TGeschwisterSpaltenbreitenEreignis;
  vmDoppelklick: TGeschwisterDoppelklickEreignis;
  textHandler: TGeschwisterTextEreignis;
  zeilenHandler: TGeschwisterZeilenAktionEreignis;
begin
  Check(Form1.FindComponent('GeschwisterFrame') is TGeschwisterFrame,
    'Hauptformular hostet TGeschwisterFrame');
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(frame.FindComponent('Label26') is TLabel,
    'Label26 ist ein Kind des Host-Frames (Frame-Kind)');
  Check(frame.FindComponent('StringGrid4') is TStringGrid,
    'StringGrid4 ist ein Kind des Host-Frames (Frame-Grid)');
  { Schritt 6: FormCreate meldet gefuehlt ueber die Kette die Spaltenbreiten;
    die Sicht legt sie aus der Grid-Breite neu fest (Originalregel). Die
    abgelegten DFM-Werte 54/245/64/64/33 prueft der reine Frame-Test. }
  Check(frame.StringGrid4.Width = 398, 'Grid-Breite aus dem Frame-DFM unveraendert');
  Check(frame.StringGrid4.ColWidths[0] =
    Round(frame.StringGrid4.Width * 1.3 / 10), 'Spalte 0 folgt der FormCreate-Ableitung');
  Check(frame.StringGrid4.ColWidths[1] =
    Round(frame.StringGrid4.Width * 4.5 / 10), 'Spalte 1 folgt der FormCreate-Ableitung');
  Check(frame.StringGrid4.ColWidths[2] =
    Round(frame.StringGrid4.Width * 1.2 / 10), 'Spalte 2 folgt der FormCreate-Ableitung');
  Check(frame.StringGrid4.ColWidths[3] =
    Round(frame.StringGrid4.Width * 1.2 / 10), 'Spalte 3 folgt der FormCreate-Ableitung');
  Check(frame.StringGrid4.ColWidths[4] =
    Round(frame.StringGrid4.Width * 1.5 / 10), 'Spalte 4 folgt der FormCreate-Ableitung');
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
    vmDoppelklick := frame.VM.DoppelklickEingetroffen;
    textHandler := frame.ViewTitelAusfuehren;
    zeilenHandler := frame.ViewZeileAusfuehren;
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
    Check(frame.DoppelklickEreignisse.Enthaelt(vmDoppelklick),
      'Das VM abonniert die Doppelklickliste des Frames');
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
  Form1.TabSheet5Enter(nil);
  erwartet := TGeschwisterViewModel.Titel(DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString, DataModule2.Table1Gebtag.AsString,
    DataModule2.Table1Gebmonat.AsString, DataModule2.Table1Gebjahr.AsString,
    DataModule2.Table1Tauftag.AsString, DataModule2.Table1Taufmonat.AsString,
    DataModule2.Table1Taufjahr.AsString);
  CheckEquals(erwartet, frame.Label26.Caption,
    'Titel ueber die Kette aus den echten Daten und der Originalregel');
  CheckEquals(Round((Form1.TabSheet5.Width - frame.Label26.Width) / 2.0),
    frame.Label26.Left,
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
  Form1.TabSheet5Enter(nil);
  Check(Copy(frame.Label26.Caption, 1, 17) = 'Geschwister von: ',
    'Titel hat den unveraenderten Kopf aus den echten Daten');
  Check(frame.ZeilenAnzahl >= 1,
    'Die Kette bleibt auf mindestens eine Sicht-Zeile stabil');
end;

procedure TGeschwisterHostTests.TestKetteVerdrahtet;
var
  frame: TGeschwisterFrame;
  vmTitel: TGeschwisterTitelEreignis;
  vmDoppelklick: TGeschwisterDoppelklickEreignis;
  textHandler: TGeschwisterTextEreignis;
  zeilenHandler: TGeschwisterZeilenAktionEreignis;
  hostOeffnen: TGeschwisterPersonOeffnenEreignis;
begin
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  if not Assigned(frame.VM) then
    Exit;
  vmTitel := frame.VM.TitelEingetroffen;
  vmDoppelklick := frame.VM.DoppelklickEingetroffen;
  textHandler := frame.ViewTitelAusfuehren;
  zeilenHandler := frame.ViewZeileAusfuehren;
  hostOeffnen := Form1.GeschwisterPersonOeffnen;
  Check(Form1.GeschwisterTitelEreignisse.Enthaelt(
    TMethod(vmTitel).Code, TMethod(vmTitel).Data),
    'Titelkette: ViewModel abonniert die Host-Liste');
  Check(frame.DoppelklickEreignisse.Enthaelt(vmDoppelklick),
    'Doppelkette: ViewModel abonniert die Liste des Views');
  Check(frame.VM.AktionTexte.Enthaelt(textHandler),
    'View ausgefuehrt: Titel-Aktion steht auf der Aktionsliste');
  Check(frame.VM.AktionZeilen.Enthaelt(zeilenHandler),
    'View ausgefuehrt: Zeilen-Aktion steht auf der Aktionsliste');
  Check(frame.VM.AktionPersonOeffnen.Enthaelt(hostOeffnen),
    'Gegenrichtung: der Host ist auf der PersonOeffnen-Aktionsliste');
  Check(TMethod(hostOeffnen).Data = Form1,
    'Der Host-Handler gehoert zur Form1-Instanz');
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
  Check(frame.StringGrid4.DefaultRowHeight = 16,
    'Die Zeilenhoehe des Gitters folgt der Host-Meldung live');
end;

initialization
  RegisterTest(TGeschwisterHostTests.Suite);
end.
