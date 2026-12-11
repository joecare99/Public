unit TestAdresseHost;

{ W3-Fortsetzung: Host-Gate im AHNGoldenTests-Rumpf.

  TForm1 und DataModule2 stammen aus ihren echten DFMs auf einer frischen
  Temp-Kopie der M12-Fixture. Geprueft werden der DFM-Einbau des
  Adress-Frames, die vom Host injizierte Datenbindung, die adresskompatiblen
  Aliase, der echte Tab-Eintritt und die Wrapper-Verdrahtung des Ort-Exits. }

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
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, AHNAdresseVM;

procedure TAdresseHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TAdresseFrame;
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
  Check(Assigned(frame.OnOrtExit), 'Host-BDE-Pfad ist verdrahtet');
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
    'Titel aus den echten Daten und der Originalregel');
end;

procedure TAdresseHostTests.TestAdressWrapperIstVerdrahtet;
var
  erwartet: TNotifyEvent;
  tatsaechlich: TNotifyEvent;
begin
  erwartet := Form1.ComboBox4Exit;
  tatsaechlich := Form1.AdresseFrame.OnOrtExit;
  Check(TMethod(tatsaechlich).Code = TMethod(erwartet).Code,
    'ComboBox4Exit ist der Host-Callback');
  Check(TMethod(tatsaechlich).Data = Form1,
    'Der Callback gehoert zur Form1-Instanz');
end;

initialization
  RegisterTest(TAdresseHostTests.Suite);
end.
