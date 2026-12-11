unit TestSucheHost;

{ W3-Fortsetzung: Host-Gate im AHNGoldenTests-Rumpf.

  TForm1 und DataModule2 stammen aus ihren echten DFMs auf einer frischen
  Temp-Kopie der M12-Fixture. Geprueft werden der DFM-Einbau des Such-Frames,
  die injizierte DataSource9, der adresskompatible DBGrid2-Alias, der echte
  Tab-Eintritt und die vollstaendige Ereigniskette (Schritt 3). Der Host
  wird dabei nie als Besitzer des ViewModels behandelt. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids, DBGrids,
  AHNSuche;

type
  TSucheHostTests = class(TTestCase)
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabEintrittIstVerdrahtet;
    procedure TestDoppelklickVerdrahtung;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, AHNSucheVM, AHNSucheSignale;

procedure TSucheHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TSucheFrame;
  zustand: TSucheZustandEreignis;
  aktion: TSucheAktionEreignis;
  textHandler: TSucheTextEreignis;
  quellenHandler: TSucheQuellenEreignis;
  titel: TSucheTitelEreignis;
  quelle: TSucheQuellenEreignis;
begin
  Check(Form1.FindComponent('SucheFrame') is TSucheFrame,
    'Hauptformular hostet TSucheFrame');
  frame := Form1.FindComponent('SucheFrame') as TSucheFrame;
  Check(Form1.DBGrid2 = frame.DBGrid2, 'DBGrid2-Alias zeigt auf das Frame-Grid');
  Check(frame.DBGrid2.DataSource = DataModule2.DataSource9,
    'DataSource9 wurde ueber die Kette injiziert');
  Check(Form1.TabSheet7.TabVisible = False, 'Tab bleibt unsichtbar');
  Check(Form1.TabSheet7.ShowHint, 'Hint-Anzeige des Tabs unveraendert');
  { Schritt 2/3: der Host besitzt seine Listen, das VM abonniert sie und
    der View abonniert die Aktionslisten des VMs. }
  Check(Assigned(Form1.SucheZustandEreignisse),
    'Host besitzt eine Abonnentenliste fuer Zustandsaenderungen');
  Check(Assigned(Form1.SucheTitelEreignisse),
    'Host besitzt eine Abonnentenliste fuer Titel-Rohdaten');
  Check(Assigned(Form1.SucheQuellenEreignisse),
    'Host besitzt eine Abonnentenliste fuer die Datenquelle');
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  if Assigned(frame.VM) then
  begin
    zustand := frame.VM.ZustandGeaendert;
    aktion := frame.ViewAktionAusfuehren;
    textHandler := frame.ViewTitelAusfuehren;
    quellenHandler := frame.ViewQuelleAusfuehren;
    titel := frame.VM.TitelEingetroffen;
    quelle := frame.VM.QuelleEingetroffen;
    Check(Form1.SucheZustandEreignisse.Enthaelt(
      TMethod(zustand).Code, TMethod(zustand).Data),
      'Das VM steht in der Host-Zustandsliste');
    Check(Form1.SucheTitelEreignisse.Enthaelt(
      TMethod(titel).Code, TMethod(titel).Data),
      'Das VM steht in der Host-Titelliste');
    Check(Form1.SucheQuellenEreignisse.Enthaelt(
      TMethod(quelle).Code, TMethod(quelle).Data),
      'Das VM steht in der Host-Quellenliste');
    Check(frame.VM.AktionEreignisse.Enthaelt(
      TMethod(aktion).Code, TMethod(aktion).Data),
      'Der View steht in der Fokus-Aktionsliste');
    Check(frame.VM.AktionTexte.Enthaelt(
      TMethod(textHandler).Code, TMethod(textHandler).Data),
      'Der View steht in der Titel-Aktionsliste');
    Check(frame.VM.AktionQuellen.Enthaelt(
      TMethod(quellenHandler).Code, TMethod(quellenHandler).Data),
      'Der View steht in der Quellen-Aktionsliste');
  end;
end;

procedure TSucheHostTests.TestTabEintrittIstVerdrahtet;
var
  erwartet: TNotifyEvent;
  tatsaechlich: TNotifyEvent;
begin
  { Der Original-Handler ruft DBGrid2.SetFocus auf; das ist auf einem
    unsichtbaren Tab im Golden-Rumpf nicht ausfuehrbar. Geprueft wird daher
    die echte DFM-Verdrahtung und der unveraenderte Indexname. }
  erwartet := Form1.TabSheet7Enter;
  tatsaechlich := Form1.TabSheet7.OnEnter;
  Check(TMethod(tatsaechlich).Code = TMethod(erwartet).Code,
    'TabSheet7Enter ist der echte OnEnter-Handler');
  Check(TMethod(tatsaechlich).Data = Form1,
    'OnEnter gehoert zur Form1-Instanz');
  CheckEquals(SUCHE_INDEX_NAME, 'namgeb', 'Neutrale Indexkonstante unveraendert');
  CheckEquals('namgeb', TSucheViewModel.IndexName, 'Indexname unveraendert');
end;

procedure TSucheHostTests.TestDoppelklickVerdrahtung;
var
  frame: TSucheFrame;
  vmKlick: TSucheDoppelklickEreignis;
  hostKlick: TSucheDoppelklickEreignis;
begin
  frame := Form1.FindComponent('SucheFrame') as TSucheFrame;
  Check(Assigned(frame), 'Such-Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  vmKlick := frame.VM.DoppelklickEingetroffen;
  hostKlick := Form1.DBGrid2DblClick;
  Check(frame.DoppelklickEreignisse.Enthaelt(
    TMethod(vmKlick).Code, TMethod(vmKlick).Data),
    'Das VM abonniert die Klickliste des Views');
  Check(frame.VM.AktionDoppelklicks.Enthaelt(
    TMethod(hostKlick).Code, TMethod(hostKlick).Data),
    'Der Host abonniert die Klick-Aktionsliste des VMs');
  Check(Form1.DBGrid2 = frame.DBGrid2, 'Der Host-Alias bleibt erhalten');
end;

initialization
  RegisterTest(TSucheHostTests.Suite);
end.
