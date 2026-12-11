unit TestAdresseHost;

{ W3-Fortsetzung: Host-Gate im AHNGoldenTests-Rumpf.

  TForm1 und DataModule2 stammen aus ihren echten DFMs auf einer frischen
  Temp-Kopie der M12-Fixture. Geprueft werden der DFM-Einbau des
  Adress-Frames, die vom Host injizierte Datenbindung, die adresskompatiblen
  Aliase, der echte Tab-Eintritt und die vollstaendige Ereigniskette
  (Schritt 4). Der Host wird dabei nie als Besitzer des ViewModels behandelt. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls, DBCtrls,
  AHNAdresse;

type
  TAdresseHostTests = class(TTestCase)
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabEintrittSetztTitel;
    procedure TestAdressWrapperIstVerdrahtet;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, AHNAdresseVM, AHNAdresseSignale;

procedure TAdresseHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TAdresseFrame;
  titel: TAdresseTitelEreignis;
  textHandler: TAdresseTextEreignis;
  vmTitel: TAdresseTitelEreignis;
begin
  Check(Form1.FindComponent('AdresseFrame') is TAdresseFrame,
    'Hauptformular hostet TAdresseFrame');
  frame := Form1.FindComponent('AdresseFrame') as TAdresseFrame;
  Check(Form1.DBEdit1 = frame.DBEdit1, 'DBEdit1-Alias zeigt auf das Frame-Edit');
  Check(Form1.ComboBox26 = frame.ComboBox26,
    'ComboBox26-Alias zeigt auf die Frame-Kombo');
  Check(frame.DBEdit64.DataSource = DataModule2.DataSource1,
    'Host hat DataSource1 injiziert');
  Check(frame.DBEdit64.DataField = 'Adr1', 'Adr1 injiziert');
  Check(frame.DBEdit65.DataField = 'Adr2', 'Adr2 injiziert');
  Check(frame.DBEdit66.DataField = 'PLZ', 'PLZ injiziert');
  Check(frame.DBEdit68.DataField = 'Adrzus', 'Adrzus injiziert');
  Check(frame.DBEdit1.DataField = 'Tel', 'Tel injiziert');
  Check(frame.DBEdit11.DataField = 'Ema', 'Ema injiziert');
  Check(frame.DBEdit15.DataField = 'Ur', 'Ur injiziert');
  { Schritt 4: der Host besitzt nur seine Titel-Liste; das VM abonniert sie
    und der View abonniert die Aktionsliste des VMs. }
  Check(Assigned(Form1.AdresseTitelEreignisse),
    'Host besitzt eine Abonnentenliste fuer Titel-Rohdaten');
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  if Assigned(frame.VM) then
  begin
    titel := frame.VM.TitelEingetroffen;
    vmTitel := titel;
    textHandler := frame.ViewTitelAusfuehren;
    Check(Form1.AdresseTitelEreignisse.Enthaelt(
      TMethod(titel).Code, TMethod(titel).Data),
      'Das VM steht in der Host-Titelliste');
    Check(frame.VM.AktionTexte.Enthaelt(
      TMethod(textHandler).Code, TMethod(textHandler).Data),
      'Der View steht in der Titel-Aktionsliste');
    Check(TMethod(vmTitel).Code <> nil, 'Abonnenten nutzen echte TMethod-Zeiger');
  end;
end;

procedure TAdresseHostTests.TestTabEintrittSetztTitel;
var
  frame: TAdresseFrame;
  erwartet: string;
begin
  frame := Form1.FindComponent('AdresseFrame') as TAdresseFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Form1.TabSheet8Enter(nil);
  erwartet := TAdresseViewModel.Titel(DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString);
  CheckEquals(erwartet, frame.Label78.Caption,
    'Titel ueber die Kette aus den echten Daten und der Originalregel');
end;

procedure TAdresseHostTests.TestAdressWrapperIstVerdrahtet;
var
  frame: TAdresseFrame;
  erwartet: TAdresseOrtExitEreignis;
begin
  frame := Form1.FindComponent('AdresseFrame') as TAdresseFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  if not Assigned(frame.VM) then
    Exit;
  erwartet := Form1.ComboBox4Exit;
  { Der Host registriert seinen BDE-Handler auf der Aktionsliste des VMs;
    der direkte Callback auf dem Frame gibt es nicht mehr. }
  Check(frame.VM.AktionOrtExits.Enthaelt(TMethod(erwartet).Code,
    TMethod(erwartet).Data), 'ComboBox4Exit ist der Host-Abonnent');
  Check(TMethod(erwartet).Data = Form1,
    'Der Handler gehoert zur Form1-Instanz');
end;

initialization
  RegisterTest(TAdresseHostTests.Suite);
end.
