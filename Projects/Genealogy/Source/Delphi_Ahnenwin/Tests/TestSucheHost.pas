unit TestSucheHost;

interface

uses
  TestFramework, SysUtils, Classes, Forms, ComCtrls, AHNSuche, AHNSucheAktionen;

type
  TSucheHostTests = class(TTestCase)
  published
    procedure TestFrameDfmUndLokaleDatenbindung;
    procedure TestTabEintrittIstVerdrahtet;
    procedure TestTitelformenAmHostFrame;
    procedure TestFachlicheAktionIstImplementiert;
  end;

implementation

uses
  DB, AHNDatenmodul, AHNHauptfenster, AHNSucheVM;

procedure TSucheHostTests.TestFrameDfmUndLokaleDatenbindung;
var
  frame: TSucheFrame;
begin
  Check(Form1.FindComponent('SucheFrame') is TSucheFrame);
  frame := Form1.SucheFrame;
  Check(Form1.SucheFrame.grdSuchtreffer = frame.grdSuchtreffer,
    'Offset-Alias bleibt auf dem fachlich benannten Grid');
  Check(frame.dscSuche.DataSet = DataModule2.tblPersonen6,
    'Lokale Quelle teilt das existierende Table9');
  Check(frame.grdSuchtreffer.DataSource = frame.dscSuche);
  Check(frame.grdSuchtreffer.DataSource <> DataModule2.dscPersonen6,
    'Grid nutzt die lokale Quelle statt der globalen Quelle');
  Check(Form1.tabWert7.TabVisible = False);
  Check(Form1.tabWert7.ShowHint);
  { Tab-Eintritt oeffnet und indiziert den BDE-Cursor; der echte Fokus wird
    bewusst nur im interaktiven Lauf auf einem sichtbaren Tab gesetzt. }
end;

procedure TSucheHostTests.TestTabEintrittIstVerdrahtet;
var
  erwartet: TNotifyEvent;
  tatsaechlich: TNotifyEvent;
begin
  erwartet := Form1.tabWert7Enter;
  tatsaechlich := Form1.tabWert7.OnEnter;
  Check(TMethod(tatsaechlich).Code = TMethod(erwartet).Code);
  Check(TMethod(tatsaechlich).Data = Form1);
  CheckEquals(SUCHE_INDEX_NAME, TSucheViewModel.IndexName);
end;

procedure TSucheHostTests.TestTitelformenAmHostFrame;
begin
  Form1.SetzeSuchTitel(staVerwandt, 'CARE', 'Joe', '', '', False);
  CheckEquals('Ist CARE Joe blutsverwandt mit:',
    Form1.SucheFrame.lblSuchTitel.Caption);
  Form1.SetzeSuchTitel(staVerbindung, 'CARE', 'Joe', '', '', False);
  CheckEquals('Verbindung von CARE Joe', Form1.SucheFrame.lblSuchTitel.Caption);
  Form1.SetzeSuchTitel(staKind, 'CARE', 'Joe', 'MAYER', 'Susanne', True);
  CheckEquals('Kind von CARE Joe u. MAYER Susanne',
    Form1.SucheFrame.lblSuchTitel.Caption);
  Form1.SetzeSuchTitel(staVater, 'CARE', 'Joe', '', '', False);
  CheckEquals('Vater von CARE Joe', Form1.SucheFrame.lblSuchTitel.Caption);
  Form1.SetzeSuchTitel(staMutter, 'CARE', 'Joe', '', '', False);
  CheckEquals('Mutter von CARE Joe', Form1.SucheFrame.lblSuchTitel.Caption);
end;

procedure TSucheHostTests.TestFachlicheAktionIstImplementiert;
var
  aktionen: ISucheAktionen;
begin
  Check(Form1.GetInterface(ISucheAktionen, aktionen),
    'Host implementiert den fachlichen Suchvertrag');
  Check(Assigned(Form1.SucheFrame), 'Der Such-Frame ist gehostet');
end;

initialization
  RegisterTest(TSucheHostTests.Suite);
end.
