unit TestViewModel;

interface

uses
  TestFramework, SysUtils, AHNGlobals, AHNListenParameterVM, AHNFamiliengrafikVM, AHNVerwandtschaftsgrafikVM, AHNBrowserOsternVM;

type
  TViewModelTests = class(TTestCase)
  private
    FVM: TForm19ViewModel;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFilterText;
    procedure TestFormatierteNummer;
    procedure TestDatumsZeile;
    procedure TestNamensZeile;
    procedure TestNamensZeileVersalien;
    procedure TestListenArtAlphabetisch;
    procedure TestListenArtChronologisch;
  end;

  TForm11ViewModelTests = class(TTestCase)
  private
    FVM: TForm11ViewModel;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestJahrX;
    procedure TestPunktYOberhalb;
    procedure TestPunktYUnterhalb;
    procedure TestFilterText;
  end;

  TForm13ViewModelTests = class(TTestCase)
  published
    procedure TestPowerIndex;
    procedure TestFlatIndex;
    procedure TestVerdoppelIndex;
    procedure TestPropagationsIndex;
    procedure TestBekenntnisFormatUndSchriftmarker;
    procedure TestNameOhneBekenntnis;
  end;

  TForm10ViewModelTests = class(TTestCase)
  published
    procedure TestOsterDatumNachMarch;
    procedure TestErsterSonntagAbstand;
    procedure TestSonntagsNamen;
    procedure TestOster2026;
  end;

implementation

procedure TViewModelTests.SetUp;
begin
  FVM := TForm19ViewModel.Create(1950, 3, 'alphabetisch');
end;

procedure TViewModelTests.TearDown;
begin
  FVM.Free;
end;

procedure TViewModelTests.TestFilterText;
begin
  CheckEquals('gebjahr<=1950 and taufjahr<=1950', FVM.FilterText);
end;

procedure TViewModelTests.TestFormatierteNummer;
begin
  CheckEquals('000007', FVM.FormatierteNummer(7));
end;

procedure TViewModelTests.TestDatumsZeile;
begin
  CheckEquals('01.02.1990', FVM.DatumsZeile('01', '02', '1990'));
end;

procedure TViewModelTests.TestNamensZeile;
begin
  CheckEquals('Mustermann Max', FVM.NamensZeile('Mustermann', 'Max', '', False));
end;

procedure TViewModelTests.TestNamensZeileVersalien;
begin
  CheckEquals('M' + #$C4 + 'LLER Hans',
    FVM.NamensZeile('m' + #$E4 + 'ller', 'Hans', '', True));
end;

procedure TViewModelTests.TestListenArtAlphabetisch;
begin
  Check(FVM.IstAlphabetisch, 'alphabetisch erwartet');
end;

procedure TViewModelTests.TestListenArtChronologisch;
var
  vm: TForm19ViewModel;
begin
  vm := TForm19ViewModel.Create(1950, 3, 'chronologisch');
  try
    Check(False = vm.IstAlphabetisch, 'chronologisch ist nicht alphabetisch');
  finally
    vm.Free;
  end;
end;

procedure TForm11ViewModelTests.SetUp;
begin
  FVM := TForm11ViewModel.Create(1950);
end;

procedure TForm11ViewModelTests.TearDown;
begin
  FVM.Free;
end;

procedure TForm11ViewModelTests.TestJahrX;
begin
  CheckEquals(14, TForm11ViewModel.JahrX(1990, 1990, 0, 1.0));
  CheckEquals(19, TForm11ViewModel.JahrX(1995, 1990, 0, 1.0));
end;

procedure TForm11ViewModelTests.TestPunktYOberhalb;
begin
  CheckEquals(95, TForm11ViewModel.PunktY(100, 5, True, 1.0));
end;

procedure TForm11ViewModelTests.TestPunktYUnterhalb;
begin
  CheckEquals(105, TForm11ViewModel.PunktY(100, 5, False, 1.0));
end;

procedure TForm11ViewModelTests.TestFilterText;
begin
  CheckEquals('gebjahr<=1950 and taufjahr<=1950', FVM.FilterText);
end;

procedure TForm13ViewModelTests.TestPowerIndex;
begin
  CheckEquals(1, TForm13ViewModel.PowerIndex(1));
  CheckEquals(2, TForm13ViewModel.PowerIndex(2));
  CheckEquals(8, TForm13ViewModel.PowerIndex(4));
end;

procedure TForm13ViewModelTests.TestFlatIndex;
begin
  CheckEquals(103, TForm13ViewModel.FlatIndex(1, 1));
end;

procedure TForm13ViewModelTests.TestVerdoppelIndex;
begin
  CheckEquals(133, TForm13ViewModel.VerdoppelIndex(1, 1));
end;

procedure TForm13ViewModelTests.TestPropagationsIndex;
begin
  CheckEquals(67, TForm13ViewModel.PropagationsIndex(1, 1));
end;

procedure TForm13ViewModelTests.TestBekenntnisFormatUndSchriftmarker;
var
  text: AnsiString;
begin
  text := TForm13ViewModel.NameMitBekenntnis('CARE', 'Lutheran', 'Jack');
  CheckEquals('CARE ' + #1 + '(Lutheran)' + #2 + ' Jack', text,
    'Bekenntnis hat Abstand/Klammern und eigene Font-Marker');
  CheckEquals('CARE (Lutheran) Jack',
    TForm13ViewModel.SichtbarerNameText(text),
    'Steuerzeichen sind nicht sichtbar');
end;

procedure TForm13ViewModelTests.TestNameOhneBekenntnis;
begin
  CheckEquals('CARE Jack',
    TForm13ViewModel.NameMitBekenntnis('CARE', '', 'Jack'));
  CheckEquals('CARE Jack',
    TForm13ViewModel.SichtbarerNameText('CARE Jack'));
end;

procedure TForm10ViewModelTests.TestOsterDatumNachMarch;
begin
  Check(TForm10ViewModel.OsterDatum(1990) > EncodeDate(1990, 3, 21),
    'Ostern liegt nach dem 21. März');
  Check(TForm10ViewModel.OsterDatum(1990) < EncodeDate(1990, 5, 1),
    'Ostern liegt vor Mai');
end;

procedure TForm10ViewModelTests.TestErsterSonntagAbstand;
begin
  CheckEquals(63.0, TForm10ViewModel.OsterDatum(1990) -
    TForm10ViewModel.ErsterSonntag(1990), 0.000001);
end;

procedure TForm10ViewModelTests.TestSonntagsNamen;
begin
  CheckEquals('Septuagesima', TForm10ViewModel.SonntagsName(1));
  CheckEquals('Ostern', TForm10ViewModel.SonntagsName(10));
  CheckEquals('Pfingsten', TForm10ViewModel.SonntagsName(17));
  CheckEquals('Trinitatis', TForm10ViewModel.SonntagsName(18));
  CheckEquals('', TForm10ViewModel.SonntagsName(19));
end;

procedure TForm10ViewModelTests.TestOster2026;
begin
  CheckEquals(EncodeDate(2026, 2, 1), TForm10ViewModel.ErsterSonntag(2026), 0.000001);
  CheckEquals(EncodeDate(2026, 4, 5), TForm10ViewModel.OsterDatum(2026), 0.000001);
  CheckEquals(EncodeDate(2026, 5, 31),
    TForm10ViewModel.ErsterSonntag(2026) + 17 * 7.0, 0.000001);
end;

initialization
  RegisterTest(TViewModelTests.Suite);
  RegisterTest(TForm11ViewModelTests.Suite);
  RegisterTest(TForm13ViewModelTests.Suite);
  RegisterTest(TForm10ViewModelTests.Suite);
end.
