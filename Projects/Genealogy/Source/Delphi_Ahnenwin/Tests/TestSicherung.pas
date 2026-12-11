unit TestSicherung;

{ W2 DUnit-Gates fuer die schmale Sicherungsschnittstelle. Reine Unit-Tests
  ohne BDE, ohne Formular und ohne modalen Dialog. Der echte BDE-/Golden-
  Fall liegt in AHNGoldenTests.dpr und wird ebenfalls ueber tests.cmd
  ausgefuehrt. }

interface

uses
  SysUtils, TestFramework, AHNSicherung;

type
  TSicherungTests = class(TTestCase)
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestMockZeichnetZielAuf;
    procedure TestMockErgebnis;
    procedure TestInjektion;
  end;

implementation

procedure TSicherungTests.SetUp;
begin
  inherited SetUp;
  SetSicherung(nil);
end;

procedure TSicherungTests.TearDown;
begin
  SetSicherung(nil);
  inherited TearDown;
end;

procedure TSicherungTests.TestMockZeichnetZielAuf;
var
  mock: TStriktSicherungMock;
begin
  mock := TStriktSicherungMock.Create(True);
  try
    CheckTrue(mock.Datensichern('C:\Ziel\golden.hej'));
    CheckEquals(1, mock.Ziele.Count);
    CheckEquals('C:\Ziel\golden.hej', mock.Ziele[0]);
    CheckTrue(mock.Datensichern('C:\Ziel\zweite.hej'));
    CheckEquals(2, mock.Ziele.Count);
    CheckEquals('C:\Ziel\zweite.hej', mock.Ziele[1]);
  finally
    mock.Free;
  end;
end;

procedure TSicherungTests.TestMockErgebnis;
var
  mock: TStriktSicherungMock;
begin
  mock := TStriktSicherungMock.Create(False);
  try
    CheckFalse(mock.Datensichern('C:\Ziel\golden.hej'));
    CheckEquals(1, mock.Ziele.Count, 'auch bei Fehler protokolliert');
  finally
    mock.Free;
  end;
end;

procedure TSicherungTests.TestInjektion;
var
  mock: TStriktSicherungMock;
begin
  mock := TStriktSicherungMock.Create(True);
  try
    SetSicherung(mock);
    Check(Sicherung = IAHNSicherung(mock), 'injizierter Dienst wird geliefert');
    CheckTrue(Sicherung.Datensichern('C:\Ziel\golden.hej'));
    CheckEquals('C:\Ziel\golden.hej', mock.Ziele[0]);
  finally
    { SetSicherung(nil) gibt die Interface-Referenz frei und damit das
      Objekt; ein zusaetzliches mock.Free waere eine Doppelfreigabe. }
    SetSicherung(nil);
  end;
end;

initialization
  RegisterTest(TSicherungTests.Suite);
end.
