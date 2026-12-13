unit TestZahl25;

{ Regressionstest fuer die 25-Stellen-Zahlenformatierung des Hauptformulars
  (sub_005D39D8). Der fachliche Kern wird vor der Auslagerung an
  AHNHelpers.Zahl25 festgehalten: FloatToStr des Rohwerts, links mit Leer-
  zeichen auf 25 Zeichen aufgefuellt (laengere Strings werden von links
  abgeschnitten, RightStr). Der Dezimaltrenner wird im Test ausdruecklich
  auf ',' gestellt, damit die Erwartungen unabhaengig von der Systemlocale
  gelten. }

interface

uses
  TestFramework, SysUtils, AHNHelpers;

type
  TZahl25Tests = class(TTestCase)
  private
    FAlterDecimalSeparator: Char;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestGanzeZahl;
    procedure TestNull;
    procedure TestDezimal;
    procedure TestNegativ;
    procedure TestMehrstelligeDezimal;
  end;

implementation

procedure TZahl25Tests.SetUp;
begin
  inherited SetUp;
  FAlterDecimalSeparator := DecimalSeparator;
  DecimalSeparator := ',';
end;

procedure TZahl25Tests.TearDown;
begin
  DecimalSeparator := FAlterDecimalSeparator;
  inherited TearDown;
end;

procedure TZahl25Tests.TestGanzeZahl;
begin
  CheckEquals(StringOfChar(' ', 23) + '42', AHNHelpers.Zahl25(42));
end;

procedure TZahl25Tests.TestNull;
begin
  CheckEquals(StringOfChar(' ', 24) + '0', AHNHelpers.Zahl25(0));
end;

procedure TZahl25Tests.TestDezimal;
begin
  CheckEquals(StringOfChar(' ', 22) + '1,5', AHNHelpers.Zahl25(1.5));
end;

procedure TZahl25Tests.TestNegativ;
begin
  CheckEquals(StringOfChar(' ', 20) + '-2,25', AHNHelpers.Zahl25(-2.25));
end;

procedure TZahl25Tests.TestMehrstelligeDezimal;
begin
  CheckEquals(StringOfChar(' ', 18) + '123,456', AHNHelpers.Zahl25(123.456));
end;

initialization
  RegisterTest(TZahl25Tests.Suite);
end.
