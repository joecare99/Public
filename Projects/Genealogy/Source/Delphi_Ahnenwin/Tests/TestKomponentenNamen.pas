unit TestKomponentenNamen;

{ O3: benannte DUnit-Gates fuer die Komponenten-Umbenennung der
  Listenformulare TForm14, TForm28, TForm36, TForm39 und TForm29 sowie
  der drei Umbenennen-Dialoge TForm34, TForm37 und TForm40 sowie der
  kleinen Dialoge TForm4, TForm26, TForm20, TForm21, TForm38 und TForm3.

  Der Test streamt das echte DFM, prueft die neuen sprechenden Namen und
  ihre Klassen, verlangt das Fehlen der alten Namen und sichert, dass die
  Eventhandler weiterhin verdrahtet sind. Komponentenbezogene Eventnamen
  folgen jetzt dem Elementnamen (z.B. lstOrteClick), formularbezogene
  (FormActivate, FormCreate, FormShow, FormClose, FormKeyDown) bleiben.
  Offset-/Adresskommentare und Captions bleiben unveraendert; dies ist eine
  mechanische Umbenennung ohne Logikaenderung.

  Bei Form29/Quellenliste ist zu beachten: 'Fertig' ist ein TSpeedButton
  und die Rollen von Button1/Button2 sind gegenueber den anderen Listen
  vertauscht (Button2='Suchen', Button1='Speichern'). Benannt wird strikt
  nach dem DFM-Caption. }

interface

uses
  TestFramework, Classes, Forms, AHNOrtsliste, AHNNamensliste,
  AHNBerufsliste, AHNHofnamenliste, AHNQuellenliste,
  AHNNamenUmbenennen, AHNBerufUmbenennen, AHNHofnamenUmbenennen,
  AHNKindEinfuegen, AHNGedcomSchreiben, AHNFokoErstellen,
  AHNFokoBearbeiten, AHNFokoAbkuerzungen, AHNImportExport,
  AHNGlobaleSuche, AHNTextHint, AHNGedcomParameter, AHNTinyTafelParameter;

type
  TKomponentenNamenTests = class(TTestCase)
  private
    FForm: TForm14;
    function Komponent(const AName: string): TComponent;
    function KomponentVon(AForm: TCustomForm; const AName: string): TComponent;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestForm14SprechendeNamen;
    procedure TestForm14AlteNamenWeg;
    procedure TestForm14HistorischeBindungenBleiben;
    procedure TestForm28ListenNamen;
    procedure TestForm36ListenNamen;
    procedure TestForm39ListenNamen;
    procedure TestForm29ListenNamen;
    procedure TestForm34UmbenennenNamen;
    procedure TestForm37UmbenennenNamen;
    procedure TestForm40UmbenennenNamen;
    procedure TestForm4KindEinfuegenNamen;
    procedure TestForm26GedcomSchreibenNamen;
    procedure TestForm20FokoErstellenNamen;
    procedure TestForm21FokoBearbeitenNamen;
    procedure TestForm38FokoAbkuerzungenNamen;
    procedure TestForm3ImportExportNamen;
    procedure TestGlobaleSucheTextHints;
    procedure TestGedcomAdresseTextHints;
    procedure TestTinyTafelTextHints;
    procedure TestEventnamenFolgenElementnamen;
    procedure TestKeineKryptischenKomponentennamen;
    procedure TestFachlicheTabellennamen;
    procedure TestKeineLegacyAliase;
  end;

implementation

uses
  SysUtils, StdCtrls, ExtCtrls, Buttons, Menus, DB, DBTables, DBGrids, Dialogs, DBCtrls;

function TKomponentenNamenTests.Komponent(const AName: string): TComponent;
begin
  Result := KomponentVon(FForm, AName);
end;

function TKomponentenNamenTests.KomponentVon(AForm: TCustomForm;
  const AName: string): TComponent;
begin
  Result := AForm.FindComponent(AName);
end;

procedure TKomponentenNamenTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FForm := TForm14.Create(nil);
end;

procedure TKomponentenNamenTests.TearDown;
begin
  FForm.Free;
  FForm := nil;
  inherited TearDown;
end;

procedure TKomponentenNamenTests.TestForm14SprechendeNamen;
begin
  CheckEquals('Orts-Verwaltung', FForm.Caption, 'echtes Form14-DFM gestreamt');
  CheckEquals(6, FForm.ComponentCount, 'sechs umbenannte Komponenten');
  Check(Komponent('bbtFertig') is TBitBtn, 'bbtFertig ist TBitBtn');
  Check(Komponent('shpTrennlinie') is TShape, 'shpTrennlinie ist TShape');
  Check(Komponent('btnSuchen') is TButton, 'btnSuchen ist TButton');
  Check(Komponent('chkGenau') is TCheckBox, 'chkGenau ist TCheckBox');
  Check(Komponent('lstOrte') is TListBox, 'lstOrte ist TListBox');
  Check(Komponent('btnSpeichern') is TButton, 'btnSpeichern ist TButton');
  CheckEquals('Fertig', TBitBtn(Komponent('bbtFertig')).Caption,
    'Caption von bbtFertig unveraendert');
  CheckEquals('Suchen', TButton(Komponent('btnSuchen')).Caption,
    'Caption von btnSuchen unveraendert');
  CheckEquals('genau', TCheckBox(Komponent('chkGenau')).Caption,
    'Caption von chkGenau unveraendert');
  CheckEquals('Speichern', TButton(Komponent('btnSpeichern')).Caption,
    'Caption von btnSpeichern unveraendert');
  CheckEquals('lstOrte', FForm.ActiveControl.Name,
    'ActiveControl folgt der Umbenennung');
end;

procedure TKomponentenNamenTests.TestForm14AlteNamenWeg;
const
  alte: array[0..5] of string =
    ('BitBtn1', 'Shape1', 'Button1', 'CheckBox1', 'ListBox1', 'Button2');
var
  i: Integer;
begin
  for i := 0 to High(alte) do
    Check(Komponent(alte[i]) = nil, 'alter Name entfernt: ' + alte[i]);
end;

procedure TKomponentenNamenTests.TestForm14HistorischeBindungenBleiben;
var
  liste: TListBox;
begin
  liste := TListBox(Komponent('lstOrte'));
  Check(Assigned(liste.OnClick), 'lstOrte.OnClick weiterhin verdrahtet');
  Check(Assigned(liste.OnDblClick), 'lstOrte.OnDblClick weiterhin verdrahtet');
  Check(Assigned(liste.OnKeyPress), 'lstOrte.OnKeyPress weiterhin verdrahtet');
  Check(Assigned(TButton(Komponent('btnSuchen')).OnClick),
    'btnSuchen.OnClick weiterhin verdrahtet');
  Check(Assigned(TButton(Komponent('btnSpeichern')).OnClick),
    'btnSpeichern.OnClick weiterhin verdrahtet');
  Check(Assigned(TBitBtn(Komponent('bbtFertig')).OnClick),
    'bbtFertig.OnClick weiterhin verdrahtet');
  CheckEquals('Details: Doppelclick auf Ortsname', liste.Hint,
    'Hint der Ortsliste unveraendert');
end;

procedure TKomponentenNamenTests.TestForm28ListenNamen;
const
  alte: array[0..5] of string =
    ('BitBtn1', 'Shape1', 'Button1', 'CheckBox1', 'ListBox1', 'Button2');
var
  f: TForm28;
  i: Integer;
  liste: TListBox;
begin
  f := TForm28.Create(nil);
  try
    CheckEquals('Namens-Verwaltung', f.Caption, 'Form28-DFM gestreamt');
    CheckEquals(6, f.ComponentCount, 'sechs Komponenten benannt');
    Check(KomponentVon(f, 'bbtFertig') is TBitBtn, 'bbtFertig ist TBitBtn');
    Check(KomponentVon(f, 'shpTrennlinie') is TShape, 'shpTrennlinie ist TShape');
    Check(KomponentVon(f, 'btnSuchen') is TButton, 'btnSuchen ist TButton');
    Check(KomponentVon(f, 'chkGenau') is TCheckBox, 'chkGenau ist TCheckBox');
    Check(KomponentVon(f, 'lstNamen') is TListBox, 'lstNamen ist TListBox');
    Check(KomponentVon(f, 'btnSpeichern') is TButton, 'btnSpeichern ist TButton');
    CheckEquals('Fertig', TBitBtn(KomponentVon(f, 'bbtFertig')).Caption,
      'Caption Fertig unveraendert');
    CheckEquals('Suchen', TButton(KomponentVon(f, 'btnSuchen')).Caption,
      'Caption Suchen unveraendert');
    CheckEquals('genau', TCheckBox(KomponentVon(f, 'chkGenau')).Caption,
      'Caption genau unveraendert');
    CheckEquals('Speichern', TButton(KomponentVon(f, 'btnSpeichern')).Caption,
      'Caption Speichern unveraendert');
    CheckEquals('lstNamen', f.ActiveControl.Name, 'ActiveControl benannt');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    liste := TListBox(KomponentVon(f, 'lstNamen'));
    Check(Assigned(liste.OnClick), 'lstNamen.OnClick verdrahtet');
    Check(Assigned(liste.OnDblClick), 'lstNamen.OnDblClick verdrahtet');
    Check(Assigned(liste.OnKeyPress), 'lstNamen.OnKeyPress verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnSuchen')).OnClick),
      'btnSuchen.OnClick verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnSpeichern')).OnClick),
      'btnSpeichern.OnClick verdrahtet');
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtFertig')).OnClick),
      'bbtFertig.OnClick verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm36ListenNamen;
const
  alte: array[0..5] of string =
    ('Shape1', 'BitBtn1', 'Button1', 'CheckBox1', 'ListBox1', 'Button2');
var
  f: TForm36;
  i: Integer;
  liste: TListBox;
begin
  f := TForm36.Create(nil);
  try
    CheckEquals('Berufe-Verwaltung', f.Caption, 'Form36-DFM gestreamt');
    CheckEquals(6, f.ComponentCount, 'sechs Komponenten benannt');
    Check(KomponentVon(f, 'shpTrennlinie') is TShape, 'shpTrennlinie ist TShape');
    Check(KomponentVon(f, 'bbtFertig') is TBitBtn, 'bbtFertig ist TBitBtn');
    Check(KomponentVon(f, 'btnSuchen') is TButton, 'btnSuchen ist TButton');
    Check(KomponentVon(f, 'chkGenau') is TCheckBox, 'chkGenau ist TCheckBox');
    Check(KomponentVon(f, 'lstBerufe') is TListBox, 'lstBerufe ist TListBox');
    Check(KomponentVon(f, 'btnSpeichern') is TButton, 'btnSpeichern ist TButton');
    CheckEquals('Fertig', TBitBtn(KomponentVon(f, 'bbtFertig')).Caption,
      'Caption Fertig unveraendert');
    CheckEquals('Suchen', TButton(KomponentVon(f, 'btnSuchen')).Caption,
      'Caption Suchen unveraendert');
    CheckEquals('genau', TCheckBox(KomponentVon(f, 'chkGenau')).Caption,
      'Caption genau unveraendert');
    CheckEquals('Speichern', TButton(KomponentVon(f, 'btnSpeichern')).Caption,
      'Caption Speichern unveraendert');
    CheckEquals('lstBerufe', f.ActiveControl.Name, 'ActiveControl benannt');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    liste := TListBox(KomponentVon(f, 'lstBerufe'));
    Check(Assigned(liste.OnClick), 'lstBerufe.OnClick verdrahtet');
    Check(Assigned(liste.OnDblClick), 'lstBerufe.OnDblClick verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnSuchen')).OnClick),
      'btnSuchen.OnClick verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnSpeichern')).OnClick),
      'btnSpeichern.OnClick verdrahtet');
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtFertig')).OnClick),
      'bbtFertig.OnClick verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm39ListenNamen;
const
  alte: array[0..5] of string =
    ('Button1', 'CheckBox1', 'BitBtn1', 'Shape1', 'ListBox1', 'Button2');
var
  f: TForm39;
  i: Integer;
  liste: TListBox;
begin
  f := TForm39.Create(nil);
  try
    CheckEquals('Hofnamen-Verwaltung', f.Caption, 'Form39-DFM gestreamt');
    CheckEquals(6, f.ComponentCount, 'sechs Komponenten benannt');
    Check(KomponentVon(f, 'btnSuchen') is TButton, 'btnSuchen ist TButton');
    Check(KomponentVon(f, 'chkGenau') is TCheckBox, 'chkGenau ist TCheckBox');
    Check(KomponentVon(f, 'bbtFertig') is TBitBtn, 'bbtFertig ist TBitBtn');
    Check(KomponentVon(f, 'shpTrennlinie') is TShape, 'shpTrennlinie ist TShape');
    Check(KomponentVon(f, 'lstHofnamen') is TListBox, 'lstHofnamen ist TListBox');
    Check(KomponentVon(f, 'btnSpeichern') is TButton, 'btnSpeichern ist TButton');
    CheckEquals('Suchen', TButton(KomponentVon(f, 'btnSuchen')).Caption,
      'Caption Suchen unveraendert');
    CheckEquals('genau', TCheckBox(KomponentVon(f, 'chkGenau')).Caption,
      'Caption genau unveraendert');
    CheckEquals('Fertig', TBitBtn(KomponentVon(f, 'bbtFertig')).Caption,
      'Caption Fertig unveraendert');
    CheckEquals('Speichern', TButton(KomponentVon(f, 'btnSpeichern')).Caption,
      'Caption Speichern unveraendert');
    CheckEquals('lstHofnamen', f.ActiveControl.Name, 'ActiveControl benannt');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    liste := TListBox(KomponentVon(f, 'lstHofnamen'));
    Check(Assigned(liste.OnClick), 'lstHofnamen.OnClick verdrahtet');
    Check(Assigned(liste.OnDblClick), 'lstHofnamen.OnDblClick verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnSuchen')).OnClick),
      'btnSuchen.OnClick verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnSpeichern')).OnClick),
      'btnSpeichern.OnClick verdrahtet');
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtFertig')).OnClick),
      'bbtFertig.OnClick verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm29ListenNamen;
const
  alte: array[0..5] of string =
    ('Button2', 'CheckBox1', 'ListBox1', 'Shape1', 'SpeedButton1', 'Button1');
var
  f: TForm29;
  i: Integer;
  liste: TListBox;
begin
  f := TForm29.Create(nil);
  try
    CheckEquals('Quellen-Verwaltung', f.Caption, 'Form29-DFM gestreamt');
    CheckEquals(6, f.ComponentCount, 'sechs Komponenten benannt');
    Check(KomponentVon(f, 'shpTrennlinie') is TShape, 'shpTrennlinie ist TShape');
    Check(KomponentVon(f, 'sbtFertig') is TSpeedButton,
      'sbtFertig ist TSpeedButton');
    Check(KomponentVon(f, 'btnSuchen') is TButton, 'btnSuchen ist TButton');
    Check(KomponentVon(f, 'chkGenau') is TCheckBox, 'chkGenau ist TCheckBox');
    Check(KomponentVon(f, 'lstQuellen') is TListBox, 'lstQuellen ist TListBox');
    Check(KomponentVon(f, 'btnSpeichern') is TButton, 'btnSpeichern ist TButton');
    CheckEquals('Fertig', TSpeedButton(KomponentVon(f, 'sbtFertig')).Caption,
      'Caption Fertig unveraendert');
    CheckEquals('Suchen', TButton(KomponentVon(f, 'btnSuchen')).Caption,
      'Caption Suchen unveraendert (alt Button2)');
    CheckEquals('genau', TCheckBox(KomponentVon(f, 'chkGenau')).Caption,
      'Caption genau unveraendert');
    CheckEquals('Speichern', TButton(KomponentVon(f, 'btnSpeichern')).Caption,
      'Caption Speichern unveraendert (alt Button1)');
    CheckEquals('lstQuellen', f.ActiveControl.Name, 'ActiveControl benannt');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    liste := TListBox(KomponentVon(f, 'lstQuellen'));
    CheckEquals('Details: Doppelclick auf Quellenname', liste.Hint,
      'Hint der Quellenliste unveraendert');
    Check(Assigned(liste.OnClick), 'lstQuellen.OnClick verdrahtet');
    Check(Assigned(liste.OnDblClick), 'lstQuellen.OnDblClick verdrahtet');
    Check(Assigned(TSpeedButton(KomponentVon(f, 'sbtFertig')).OnClick),
      'sbtFertig.OnClick verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnSuchen')).OnClick),
      'btnSuchen.OnClick verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnSpeichern')).OnClick),
      'btnSpeichern.OnClick verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm34UmbenennenNamen;
const
  alte: array[0..7] of string =
    ('Label1', 'Shape1', 'Shape2', 'Label2', 'Edit1', 'BitBtn1', 'BitBtn2', 'Label3');
var
  f: TForm34;
  i: Integer;
begin
  f := TForm34.Create(nil);
  try
    CheckEquals('Namens-Verwaltung', f.Caption, 'Form34-DFM gestreamt');
    CheckEquals(8, f.ComponentCount, 'acht Komponenten benannt');
    Check(KomponentVon(f, 'lblNeuerName') is TLabel, 'lblNeuerName ist TLabel');
    Check(KomponentVon(f, 'shpTrennlinieOben') is TShape,
      'shpTrennlinieOben ist TShape');
    Check(KomponentVon(f, 'shpTrennlinieUnten') is TShape,
      'shpTrennlinieUnten ist TShape');
    Check(KomponentVon(f, 'lblHinweis') is TLabel, 'lblHinweis ist TLabel');
    Check(KomponentVon(f, 'lblAktuellerName') is TLabel,
      'lblAktuellerName ist TLabel');
    Check(KomponentVon(f, 'edtNeuerName') is TEdit, 'edtNeuerName ist TEdit');
    Check(KomponentVon(f, 'bbtAbbruch') is TBitBtn, 'bbtAbbruch ist TBitBtn');
    Check(KomponentVon(f, 'bbtFertig') is TBitBtn, 'bbtFertig ist TBitBtn');
    CheckEquals('Neuer Name:', TLabel(KomponentVon(f, 'lblNeuerName')).Caption,
      'Caption des Eingabelabels unveraendert');
    CheckEquals('', TLabel(KomponentVon(f, 'lblAktuellerName')).Caption,
      'Caption von lblAktuellerName unveraendert');
    Check(Pos('Alle gleichlautenden',
      TLabel(KomponentVon(f, 'lblHinweis')).Caption) > 0,
      'Hinweistext unveraendert');
    CheckEquals('Abbruch', TBitBtn(KomponentVon(f, 'bbtAbbruch')).Caption,
      'Caption Abbruch unveraendert');
    CheckEquals('Fertig', TBitBtn(KomponentVon(f, 'bbtFertig')).Caption,
      'Caption Fertig unveraendert');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtAbbruch')).OnClick),
      'bbtAbbruch.OnClick weiterhin verdrahtet');
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtFertig')).OnClick),
      'bbtFertig.OnClick weiterhin verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm37UmbenennenNamen;
const
  alte: array[0..7] of string =
    ('Label1', 'Shape1', 'Shape2', 'Label2', 'Edit1', 'BitBtn1', 'BitBtn2', 'Label3');
var
  f: TForm37;
  i: Integer;
begin
  f := TForm37.Create(nil);
  try
    CheckEquals('Berufe-Verwaltung', f.Caption, 'Form37-DFM gestreamt');
    CheckEquals(8, f.ComponentCount, 'acht Komponenten benannt');
    Check(KomponentVon(f, 'lblNeuerBeruf') is TLabel, 'lblNeuerBeruf ist TLabel');
    Check(KomponentVon(f, 'shpTrennlinieOben') is TShape,
      'shpTrennlinieOben ist TShape');
    Check(KomponentVon(f, 'shpTrennlinieUnten') is TShape,
      'shpTrennlinieUnten ist TShape');
    Check(KomponentVon(f, 'lblHinweis') is TLabel, 'lblHinweis ist TLabel');
    Check(KomponentVon(f, 'lblAktuellerBeruf') is TLabel,
      'lblAktuellerBeruf ist TLabel');
    Check(KomponentVon(f, 'edtNeuerBeruf') is TEdit, 'edtNeuerBeruf ist TEdit');
    Check(KomponentVon(f, 'bbtAbbruch') is TBitBtn, 'bbtAbbruch ist TBitBtn');
    Check(KomponentVon(f, 'bbtFertig') is TBitBtn, 'bbtFertig ist TBitBtn');
    CheckEquals('Neuer Beruf:', TLabel(KomponentVon(f, 'lblNeuerBeruf')).Caption,
      'Caption des Eingabelabels unveraendert');
    CheckEquals('Label3', TLabel(KomponentVon(f, 'lblAktuellerBeruf')).Caption,
      'Caption von lblAktuellerBeruf unveraendert');
    Check(Pos('Alle gleichlautenden',
      TLabel(KomponentVon(f, 'lblHinweis')).Caption) > 0,
      'Hinweistext unveraendert');
    CheckEquals('Abbruch', TBitBtn(KomponentVon(f, 'bbtAbbruch')).Caption,
      'Caption Abbruch unveraendert');
    CheckEquals('Fertig', TBitBtn(KomponentVon(f, 'bbtFertig')).Caption,
      'Caption Fertig unveraendert');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtAbbruch')).OnClick),
      'bbtAbbruch.OnClick weiterhin verdrahtet');
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtFertig')).OnClick),
      'bbtFertig.OnClick weiterhin verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm40UmbenennenNamen;
const
  alte: array[0..7] of string =
    ('Label1', 'Shape1', 'Shape2', 'Label2', 'Edit1', 'BitBtn1', 'BitBtn2', 'Label3');
var
  f: TForm40;
  i: Integer;
begin
  f := TForm40.Create(nil);
  try
    CheckEquals('Hofnamen-Verwaltung', f.Caption, 'Form40-DFM gestreamt');
    CheckEquals(8, f.ComponentCount, 'acht Komponenten benannt');
    Check(KomponentVon(f, 'lblNeuerHofname') is TLabel,
      'lblNeuerHofname ist TLabel');
    Check(KomponentVon(f, 'shpTrennlinieOben') is TShape,
      'shpTrennlinieOben ist TShape');
    Check(KomponentVon(f, 'shpTrennlinieUnten') is TShape,
      'shpTrennlinieUnten ist TShape');
    Check(KomponentVon(f, 'lblHinweis') is TLabel, 'lblHinweis ist TLabel');
    Check(KomponentVon(f, 'lblAktuellerHofname') is TLabel,
      'lblAktuellerHofname ist TLabel');
    Check(KomponentVon(f, 'edtNeuerHofname') is TEdit,
      'edtNeuerHofname ist TEdit');
    Check(KomponentVon(f, 'bbtAbbruch') is TBitBtn, 'bbtAbbruch ist TBitBtn');
    Check(KomponentVon(f, 'bbtFertig') is TBitBtn, 'bbtFertig ist TBitBtn');
    CheckEquals('Neuer Hofname:',
      TLabel(KomponentVon(f, 'lblNeuerHofname')).Caption,
      'Caption des Eingabelabels unveraendert');
    CheckEquals('Label3', TLabel(KomponentVon(f, 'lblAktuellerHofname')).Caption,
      'Caption von lblAktuellerHofname unveraendert');
    Check(Pos('Alle gleichlautenden',
      TLabel(KomponentVon(f, 'lblHinweis')).Caption) > 0,
      'Hinweistext unveraendert');
    CheckEquals('Abbruch', TBitBtn(KomponentVon(f, 'bbtAbbruch')).Caption,
      'Caption Abbruch unveraendert');
    CheckEquals('Fertig', TBitBtn(KomponentVon(f, 'bbtFertig')).Caption,
      'Caption Fertig unveraendert');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtAbbruch')).OnClick),
      'bbtAbbruch.OnClick weiterhin verdrahtet');
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtFertig')).OnClick),
      'bbtFertig.OnClick weiterhin verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm4KindEinfuegenNamen;
const
  alte: array[0..3] of string = ('Panel1', 'RadioButton1', 'RadioButton2', 'RadioButton3');
var
  f: TForm4;
  i: Integer;
begin
  f := TForm4.Create(nil);
  try
    CheckEquals(4, f.ComponentCount, 'vier Komponenten benannt');
    Check(KomponentVon(f, 'panAuswahl') is TPanel, 'panAuswahl ist TPanel');
    Check(KomponentVon(f, 'radNeu') is TRadioButton, 'radNeu ist TRadioButton');
    Check(KomponentVon(f, 'radAuswahl') is TRadioButton, 'radAuswahl ist TRadioButton');
    Check(KomponentVon(f, 'radZurueck') is TRadioButton, 'radZurueck ist TRadioButton');
    CheckEquals('  Neu', TRadioButton(KomponentVon(f, 'radNeu')).Caption,
      'Caption Neu unveraendert');
    CheckEquals('  Auswahl', TRadioButton(KomponentVon(f, 'radAuswahl')).Caption,
      'Caption Auswahl unveraendert');
    Check(Pos('zur', TRadioButton(KomponentVon(f, 'radZurueck')).Caption) > 0,
      'Caption zurueck unveraendert');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    Check(Assigned(TRadioButton(KomponentVon(f, 'radNeu')).OnClick),
      'radNeu.OnClick verdrahtet');
    Check(Assigned(TRadioButton(KomponentVon(f, 'radAuswahl')).OnClick),
      'radAuswahl.OnClick verdrahtet');
    Check(Assigned(TRadioButton(KomponentVon(f, 'radZurueck')).OnClick),
      'radZurueck.OnClick verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm26GedcomSchreibenNamen;
const
  alte: array[0..4] of string =
    ('GroupBox1', 'RadioButton1', 'RadioButton2', 'RadioButton3', 'SpeedButton1');
var
  f: TForm26;
  i: Integer;
begin
  f := TForm26.Create(nil);
  try
    CheckEquals('Gedcom schreiben', f.Caption, 'Form26-DFM gestreamt');
    CheckEquals(5, f.ComponentCount, 'fuenf Komponenten benannt');
    Check(KomponentVon(f, 'grpUmfang') is TGroupBox, 'grpUmfang ist TGroupBox');
    Check(KomponentVon(f, 'radVorfahren') is TRadioButton,
      'radVorfahren ist TRadioButton');
    Check(KomponentVon(f, 'radNachfahren') is TRadioButton,
      'radNachfahren ist TRadioButton');
    Check(KomponentVon(f, 'radAllePersonen') is TRadioButton,
      'radAllePersonen ist TRadioButton');
    Check(KomponentVon(f, 'sbtNichtsDergleichen') is TSpeedButton,
      'sbtNichtsDergleichen ist TSpeedButton');
    CheckEquals('Vorfahren', TRadioButton(KomponentVon(f, 'radVorfahren')).Caption,
      'Caption Vorfahren unveraendert');
    CheckEquals('Nachfahren', TRadioButton(KomponentVon(f, 'radNachfahren')).Caption,
      'Caption Nachfahren unveraendert');
    CheckEquals('alle Personen',
      TRadioButton(KomponentVon(f, 'radAllePersonen')).Caption,
      'Caption alle Personen unveraendert');
    CheckEquals('nichts dergleichen',
      TSpeedButton(KomponentVon(f, 'sbtNichtsDergleichen')).Caption,
      'Caption nichts dergleichen unveraendert');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    Check(Assigned(TRadioButton(KomponentVon(f, 'radVorfahren')).OnClick),
      'radVorfahren.OnClick verdrahtet');
    Check(Assigned(TRadioButton(KomponentVon(f, 'radNachfahren')).OnClick),
      'radNachfahren.OnClick verdrahtet');
    Check(Assigned(TRadioButton(KomponentVon(f, 'radAllePersonen')).OnClick),
      'radAllePersonen.OnClick verdrahtet');
    Check(Assigned(TSpeedButton(KomponentVon(f, 'sbtNichtsDergleichen')).OnClick),
      'sbtNichtsDergleichen.OnClick verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm20FokoErstellenNamen;
const
  alte: array[0..6] of string =
    ('Panel1', 'Label1', 'Label2', 'dblookupcombobox1', 'Edit1', 'BitBtn1', 'BitBtn2');
var
  f: TForm20;
  i: Integer;
begin
  f := TForm20.Create(nil);
  try
    CheckEquals('FOKO-Datei erstellen', f.Caption, 'Form20-DFM gestreamt');
    CheckEquals(7, f.ComponentCount, 'sieben Komponenten benannt');
    Check(KomponentVon(f, 'panDaten') is TPanel, 'panDaten ist TPanel');
    Check(KomponentVon(f, 'lblVerein') is TLabel, 'lblVerein ist TLabel');
    Check(KomponentVon(f, 'lblMitgliedsnummer') is TLabel,
      'lblMitgliedsnummer ist TLabel');
    Check(KomponentVon(f, 'lkcVerein') is TDBLookupComboBox,
      'lkcVerein ist TDBLookupComboBox');
    Check(KomponentVon(f, 'edtMitgliedsnummer') is TEdit,
      'edtMitgliedsnummer ist TEdit');
    Check(KomponentVon(f, 'bbtFertig') is TBitBtn, 'bbtFertig ist TBitBtn');
    Check(KomponentVon(f, 'bbtAbbruch') is TBitBtn, 'bbtAbbruch ist TBitBtn');
    CheckEquals('Fertig', TBitBtn(KomponentVon(f, 'bbtFertig')).Caption,
      'Caption Fertig unveraendert');
    CheckEquals('Abbruch', TBitBtn(KomponentVon(f, 'bbtAbbruch')).Caption,
      'Caption Abbruch unveraendert');
    CheckEquals('Ihre genealogische Vereinigung :',
      TLabel(KomponentVon(f, 'lblVerein')).Caption, 'Caption Verein unveraendert');
    CheckEquals('Ihre Mitgliedsnummer :',
      TLabel(KomponentVon(f, 'lblMitgliedsnummer')).Caption,
      'Caption Mitgliedsnummer unveraendert');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtFertig')).OnClick),
      'bbtFertig.OnClick verdrahtet');
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtAbbruch')).OnClick),
      'bbtAbbruch.OnClick verdrahtet');
    Check(Assigned(TDBLookupComboBox(KomponentVon(f, 'lkcVerein')).OnClick),
      'lkcVerein.OnClick verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm21FokoBearbeitenNamen;
const
  alte: array[0..7] of string =
    ('Label1', 'SpeedButton1', 'SpeedButton2', 'DBGrid1', 'Button2',
     'PopupMenu1', 'Zeilelschen1', 'SaveDialog1');
var
  f: TForm21;
  i: Integer;
  grid: TDBGrid;
begin
  f := TForm21.Create(nil);
  try
    Check(Pos('FOKO-Datei editieren', f.Caption) > 0, 'Form21-DFM gestreamt');
    CheckEquals(8, f.ComponentCount, 'acht Komponenten benannt');
    Check(KomponentVon(f, 'lblSortierhinweis') is TLabel,
      'lblSortierhinweis ist TLabel');
    Check(KomponentVon(f, 'sbtFertig') is TSpeedButton,
      'sbtFertig ist TSpeedButton');
    Check(KomponentVon(f, 'sbtDrucken') is TSpeedButton,
      'sbtDrucken ist TSpeedButton');
    Check(KomponentVon(f, 'dbgFoko') is TDBGrid, 'dbgFoko ist TDBGrid');
    Check(KomponentVon(f, 'btnTextdateiSpeichern') is TButton,
      'btnTextdateiSpeichern ist TButton');
    Check(KomponentVon(f, 'mnuZeile') is TPopupMenu, 'mnuZeile ist TPopupMenu');
    Check(KomponentVon(f, 'mnuZeileLoeschen') is TMenuItem,
      'mnuZeileLoeschen ist TMenuItem');
    Check(KomponentVon(f, 'dlgTextdatei') is TSaveDialog,
      'dlgTextdatei ist TSaveDialog');
    CheckEquals('Fertig', TSpeedButton(KomponentVon(f, 'sbtFertig')).Caption,
      'Caption Fertig unveraendert');
    CheckEquals('Drucken', TSpeedButton(KomponentVon(f, 'sbtDrucken')).Hint,
      'Hint Drucken unveraendert');
    CheckEquals('Textdatei speichern',
      TButton(KomponentVon(f, 'btnTextdateiSpeichern')).Caption,
      'Caption Textdatei speichern unveraendert');
    grid := TDBGrid(KomponentVon(f, 'dbgFoko'));
    Check(grid.PopupMenu = KomponentVon(f, 'mnuZeile'),
      'PopupMenu-Bindung der Tabelle folgt der Umbenennung');
    Check(TLabel(KomponentVon(f, 'lblSortierhinweis')).PopupMenu =
      KomponentVon(f, 'mnuZeile'), 'PopupMenu-Bindung des Labels folgt');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    Check(Assigned(grid.OnTitleClick), 'dbgFoko.OnTitleClick verdrahtet');
    Check(Assigned(TSpeedButton(KomponentVon(f, 'sbtFertig')).OnClick),
      'sbtFertig.OnClick verdrahtet');
    Check(Assigned(TSpeedButton(KomponentVon(f, 'sbtDrucken')).OnClick),
      'sbtDrucken.OnClick verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnTextdateiSpeichern')).OnClick),
      'btnTextdateiSpeichern.OnClick verdrahtet');
    Check(Assigned(TMenuItem(KomponentVon(f, 'mnuZeileLoeschen')).OnClick),
      'mnuZeileLoeschen.OnClick verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm38FokoAbkuerzungenNamen;
var
  f: TForm38;
begin
  f := TForm38.Create(nil);
  try
    CheckEquals(1, f.ComponentCount, 'eine Komponente benannt');
    Check(KomponentVon(f, 'memAbkuerzungen') is TMemo,
      'memAbkuerzungen ist TMemo');
    Check(KomponentVon(f, 'Memo1') = nil, 'alter Name Memo1 entfernt');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestForm3ImportExportNamen;
const
  alte: array[0..9] of string =
    ('Label1', 'Label3', 'Label2', 'Edit1', 'BitBtn2', 'Edit2', 'Button1',
     'Query1', 'OpenDialog1', 'SaveDialog1');
var
  f: TForm3;
  i: Integer;
  edit: TEdit;
begin
  f := TForm3.Create(nil);
  try
    CheckEquals('Auswahl', f.Caption, 'Form3-DFM gestreamt');
    CheckEquals(10, f.ComponentCount, 'zehn Komponenten benannt');
    Check(KomponentVon(f, 'lblNameOder') is TLabel, 'lblNameOder ist TLabel');
    Check(KomponentVon(f, 'lblDatensatzNr') is TLabel,
      'lblDatensatzNr ist TLabel');
    Check(KomponentVon(f, 'lblVornamen') is TLabel, 'lblVornamen ist TLabel');
    Check(KomponentVon(f, 'edtNameOderNummer') is TTextHintEdit,
      'edtNameOderNummer ist TTextHintEdit');
    Check(KomponentVon(f, 'edtVornamen') is TTextHintEdit,
      'edtVornamen ist TTextHintEdit');
    Check(KomponentVon(f, 'bbtSchonGefunden') is TBitBtn,
      'bbtSchonGefunden ist TBitBtn');
    Check(KomponentVon(f, 'btnSuchen') is TButton, 'btnSuchen ist TButton');
    Check(KomponentVon(f, 'qryAuswahl') is TQuery, 'qryAuswahl ist TQuery');
    Check(KomponentVon(f, 'dlgOeffnen') is TOpenDialog,
      'dlgOeffnen ist TOpenDialog');
    Check(KomponentVon(f, 'dlgSpeichern') is TSaveDialog,
      'dlgSpeichern ist TSaveDialog');
    CheckEquals('Name  oder', TLabel(KomponentVon(f, 'lblNameOder')).Caption,
      'Caption Name oder unveraendert');
    CheckEquals('Datensatz-Nr.', TLabel(KomponentVon(f, 'lblDatensatzNr')).Caption,
      'Caption Datensatz-Nr. unveraendert');
    CheckEquals('Vornamen', TLabel(KomponentVon(f, 'lblVornamen')).Caption,
      'Caption Vornamen unveraendert');
    CheckEquals('Name oder Nummer eingeben', f.edtNameOderNummer.TextHint);
    CheckEquals('', f.edtNameOderNummer.Text,
      'Name-Hinweis ist kein Formularwert');
    CheckEquals('Vorname (optional)', f.edtVornamen.TextHint);
    CheckEquals('', f.edtVornamen.Text,
      'Vorname-Hinweis ist kein Formularwert');
    CheckEquals('schon gefunden',
      TBitBtn(KomponentVon(f, 'bbtSchonGefunden')).Caption,
      'Caption schon gefunden unveraendert');
    CheckEquals('suchen', TButton(KomponentVon(f, 'btnSuchen')).Caption,
      'Caption suchen unveraendert');
    for i := 0 to High(alte) do
      Check(KomponentVon(f, alte[i]) = nil, 'alter Name weg: ' + alte[i]);
    edit := TEdit(KomponentVon(f, 'edtNameOderNummer'));
    Check(Assigned(edit.OnExit), 'edtNameOderNummer.OnExit verdrahtet');
    Check(Assigned(edit.OnKeyDown), 'edtNameOderNummer.OnKeyDown verdrahtet');
    Check(Assigned(edit.OnKeyPress), 'edtNameOderNummer.OnKeyPress verdrahtet');
    Check(Assigned(TEdit(KomponentVon(f, 'edtVornamen')).OnKeyPress),
      'edtVornamen.OnKeyPress verdrahtet');
    Check(Assigned(TBitBtn(KomponentVon(f, 'bbtSchonGefunden')).OnClick),
      'bbtSchonGefunden.OnClick verdrahtet');
    Check(Assigned(TButton(KomponentVon(f, 'btnSuchen')).OnClick),
      'btnSuchen.OnClick verdrahtet');
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestGedcomAdresseTextHints;
var
  Dialog: TOKBottomDlg1;
  I: Integer;
  Edit: TTextHintEdit;
begin
  Dialog := TOKBottomDlg1.Create(nil);
  try
    for I := 0 to Dialog.ComponentCount - 1 do
      if Dialog.Components[I] is TEdit then
      begin
        Check(Dialog.Components[I] is TTextHintEdit, Dialog.Components[I].Name);
        Edit := TTextHintEdit(Dialog.Components[I]);
        Check(Edit.TextHint <> '', Edit.Name + ': Platzhalter fehlt');
        CheckEquals('', Edit.Text, Edit.Name + ': Platzhalter ist kein Feldwert');
      end;
    CheckEquals('Vor- und Nachname', Dialog.edtName.TextHint);
    CheckEquals('Stra' + #223 + 'e und Hausnummer', Dialog.edtVorname.TextHint);
    CheckEquals('name@beispiel.de', Dialog.edtWert6.TextHint);
  finally
    Dialog.Free;
  end;
end;

procedure TKomponentenNamenTests.TestTinyTafelTextHints;
var
  Dialog: TOKBottomDlg;
  I: Integer;
  Edit: TTextHintEdit;
begin
  Dialog := TOKBottomDlg.Create(nil);
  try
    for I := 0 to Dialog.ComponentCount - 1 do
      if Dialog.Components[I] is TEdit then
      begin
        Check(Dialog.Components[I] is TTextHintEdit, Dialog.Components[I].Name);
        Edit := TTextHintEdit(Dialog.Components[I]);
        Check(Edit.TextHint <> '', Edit.Name + ': Platzhalter fehlt');
        CheckEquals('', Edit.Text, Edit.Name + ': Platzhalter ist kein Feldwert');
      end;
    CheckEquals('Anschrift eingeben', Dialog.edtVorname.TextHint);
    CheckEquals('name@beispiel.de', Dialog.edtWert8.TextHint);
  finally
    Dialog.Free;
  end;
end;

procedure TKomponentenNamenTests.TestGlobaleSucheTextHints;
const
  Namen: array[0..9] of string =
    ('edtName', 'edtVorname', 'edtWert3', 'edtWert4', 'edtWert5',
     'edtWert6', 'edtWert7', 'edtWert8', 'edtWert9', 'edtWert23');
  Hinweise: array[0..9] of string =
    ('Suchwert eingeben', 'Suchwert eingeben', 'Suchwert eingeben',
     'Suchwert eingeben', 'Suchwert eingeben', 'Suchwert eingeben',
     'Suchwert eingeben', 'Suchwert eingeben', 'Suchwert eingeben',
     'Ort eingeben');
var
  f: TForm18;
  i: Integer;
  edit: TTextHintEdit;
begin
  f := TForm18.Create(nil);
  try
    for i := Low(Namen) to High(Namen) do
    begin
      Check(f.FindComponent(Namen[i]) is TTextHintEdit,
        Namen[i] + ' verwendet TTextHintEdit');
      edit := TTextHintEdit(f.FindComponent(Namen[i]));
      CheckEquals(Hinweise[i], edit.TextHint, Namen[i] + ' TextHint');
      CheckEquals('', edit.Text, Namen[i] + ' TextHint bleibt kein Suchwert');
    end;
  finally
    f.Free;
  end;
end;

procedure TKomponentenNamenTests.TestEventnamenFolgenElementnamen;
const
  dateien: array[0..17] of string = (
    'ImportExport.dfm', 'KindEinfuegen.dfm', 'BrowserOstern.dfm',
    'Familiengrafik.dfm', 'Verwandtschaftsgrafik.dfm', 'Ortsliste.dfm',
    'ListenParameter.dfm', 'FokoErstellen.dfm', 'FokoBearbeiten.dfm',
    'GedcomSchreiben.dfm', 'Namensliste.dfm', 'Quellenliste.dfm',
    'NamenUmbenennen.dfm', 'Berufsliste.dfm', 'BerufUmbenennen.dfm',
    'FokoAbkuerzungen.dfm', 'Hofnamenliste.dfm', 'HofnamenUmbenennen.dfm');
var
  d: TStringList;
  i, j, p, indent: Integer;
  s, t, comp, ev, handler: string;
begin
  for i := 0 to High(dateien) do
  begin
    d := TStringList.Create;
    try
      d.LoadFromFile(ExtractFilePath(ParamStr(0)) + '..\Forms\' + dateien[i]);
      comp := '';
      for j := 0 to d.Count - 1 do
      begin
        s := d[j];
        t := Trim(s);
        if Copy(t, 1, 7) = 'object ' then
        begin
          p := Pos(':', t);
          if p > 7 then
            comp := Copy(t, 8, p - 8);
        end;
        indent := Length(s) - Length(TrimLeft(s));
        if (indent >= 4) and (Copy(t, 1, 2) = 'On') then
        begin
          p := Pos(' = ', t);
          if (p > 3) and (comp <> '') then
          begin
            ev := Copy(t, 3, p - 3);
            handler := Trim(Copy(t, p + 3, MaxInt));
            CheckEquals(comp + ev, handler,
              Format('%s Zeile %d: %s', [dateien[i], j + 1, t]));
          end;
        end;
      end;
    finally
      d.Free;
    end;
  end;
end;

function IstKryptischerName(const AName: string): Boolean;
const
  alten: array[0..43] of string = (
    'Label', 'Edit', 'Memo', 'Button', 'BitBtn', 'SpeedButton', 'CheckBox',
    'RadioButton', 'ComboBox', 'Panel', 'Shape', 'StringGrid', 'ListBox',
    'Image', 'Menu', 'PopupMenu', 'Table', 'Query', 'DataSource',
    'ClientDataSet', 'Timer', 'SaveDialog', 'OpenDialog', 'PrintDialog',
    'ProgressBar', 'UpDown', 'ScrollBar', 'PaintBox', 'WebBrowser',
    'TabSheet', 'PageControl', 'RadioGroup', 'Bevel', 'MainMenu', 'MenuItem',
    'DBEdit', 'DBComboBox', 'DBLookupComboBox', 'DBGrid', 'DBText', 'DBMemo',
    'DBNavigator', 'DBCheckBox', 'DBRadioGroup');
var
  i, p: Integer;
  rest: string;
begin
  Result := False;
  for i := 0 to High(alten) do
    if Copy(AName, 1, Length(alten[i])) = alten[i] then
    begin
      rest := Copy(AName, Length(alten[i]) + 1, MaxInt);
      if (rest <> '') and TryStrToInt(rest, p) then
      begin
        Result := True;
        Exit;
      end;
    end;
end;

procedure TKomponentenNamenTests.TestKeineKryptischenKomponentennamen;
const
  fremd: array[0..9] of string = (
    'QRAboutBox.dfm', 'QRCompEd.dfm', 'QRExprEditorForm.dfm',
    'QRExpressionBuilder.dfm', 'QREnvironmentEditor.dfm',
    'QRLabelEditorForm.dfm', 'QRStandardPreview.dfm',
    'WPPDFPropertyForm.dfm', 'LoginDialog.dfm', 'PasswordDialog.dfm');
var
  pfad: string;
  sr: TSearchRec;
  d: TStringList;
  i, j, p: Integer;
  s, name: string;
  istFremd: Boolean;
begin
  pfad := ExtractFilePath(ParamStr(0)) + '..\Forms\';
  if FindFirst(pfad + '*.dfm', faAnyFile, sr) <> 0 then
    Exit;
  try
    repeat
      istFremd := False;
      for i := 0 to High(fremd) do
        if SameText(sr.Name, fremd[i]) then
          istFremd := True;
      if istFremd then
        Continue;
      d := TStringList.Create;
      try
        d.LoadFromFile(pfad + sr.Name);
        for j := 0 to d.Count - 1 do
        begin
          s := Trim(d[j]);
          if Copy(s, 1, 7) <> 'object ' then
            Continue;
          p := Pos(':', s);
          if p <= 7 then
            Continue;
          name := Trim(Copy(s, 8, p - 8));
          Check(False = IstKryptischerName(name),
            Format('%s Zeile %d: kryptischer Name %s',
              [sr.Name, j + 1, name]));
        end;
      finally
        d.Free;
      end;
    until FindNext(sr) <> 0;
  finally
    FindClose(sr);
  end;
end;

procedure TKomponentenNamenTests.TestFachlicheTabellennamen;
const
  erwartet: array[0..11] of string = (
    'tblPersonen', 'tblEhen', 'tblOrte', 'tblNachnamen',
    'tblAusgabeZeilen', 'tblNummernReserve', 'tblWeiterePersonen',
    'tblVorfahren', 'tblAdoptionen', 'tblPaare', 'tblGedcomQuellen',
    'tblBerufe');
var
  d, namen: TStringList;
  s, name, cls: string;
  i, p, tabellen, quellen, felder: Integer;
begin
  d := TStringList.Create;
  namen := TStringList.Create;
  try
    d.LoadFromFile(ExtractFilePath(ParamStr(0)) + '..\Forms\Datenmodul.dfm');
    tabellen := 0;
    quellen := 0;
    felder := 0;
    for i := 0 to d.Count - 1 do
    begin
      s := Trim(d[i]);
      if Copy(s, 1, 7) <> 'object ' then
        Continue;
      p := Pos(':', s);
      if p <= 7 then
        Continue;
      name := Trim(Copy(s, 8, p - 8));
      cls := Trim(Copy(s, p + 1, MaxInt));
      if cls = 'TTable' then
      begin
        Inc(tabellen);
        namen.Add(name);
        Check(Copy(name, 1, 3) = 'tbl',
          Format('TTable %s hat keinen tbl-Praefix', [name]));
        Check(Pos('Wert', name) = 0,
          Format('TTable %s trägt noch den Platzhalter "Wert"', [name]));
      end
      else if cls = 'TDataSource' then
      begin
        Inc(quellen);
        Check(Copy(name, 1, 3) = 'dsc',
          Format('TDataSource %s hat keinen dsc-Praefix', [name]));
        Check(Pos('Wert', name) = 0,
          Format('TDataSource %s trägt noch den Platzhalter "Wert"', [name]));
      end
      else if (Copy(cls, 1, 1) = 'T') and (Pos('Field', cls) > 0) then
      begin
        Inc(felder);
        Check((Copy(name, 1, 3) = 'tbl') or (Copy(name, 1, 3) = 'cds'),
          Format('Feld %s hat keinen Dataset-Praefix', [name]));
        Check(Pos('Wert', name) = 0,
          Format('Feld %s trägt noch den Platzhalter "Wert"', [name]));
      end;
    end;
    CheckEquals(37, tabellen, '37 fachlich benannte BDE-Tabellen');
    CheckEquals(39, quellen, 'Datenquellen einschliesslich Namenstage');
    Check(felder > 0, 'Feldkomponenten wurden mitbenannt');
    for i := 0 to High(erwartet) do
      Check(namen.IndexOf(erwartet[i]) >= 0,
        'Tabelle ' + erwartet[i] + ' fehlt im Datenmodul');
  finally
    namen.Free;
    d.Free;
  end;
end;

function CodeText(const AQuell: string): string;
var
  i, n: Integer;
begin
  Result := AQuell;
  n := Length(Result);
  i := 1;
  while i <= n do
  begin
    case Result[i] of
      '''':
        begin
          Result[i] := ' ';
          Inc(i);
          while i <= n do
          begin
            if Result[i] = '''' then
            begin
              Result[i] := ' ';
              if (i < n) and (Result[i + 1] = '''') then
              begin
                Result[i + 1] := ' ';
                Inc(i, 2);
                Continue;
              end;
              Inc(i);
              Break;
            end;
            Result[i] := ' ';
            Inc(i);
          end;
        end;
      '/':
        if (i < n) and (Result[i + 1] = '/') then
        begin
          while (i <= n) and (Result[i] <> #10) and (Result[i] <> #13) do
          begin
            Result[i] := ' ';
            Inc(i);
          end;
        end
        else
          Inc(i);
      '{':
        begin
          while (i <= n) and (Result[i] <> '}') do
          begin
            if (Result[i] <> #10) and (Result[i] <> #13) then
              Result[i] := ' ';
            Inc(i);
          end;
          if i <= n then
          begin
            Result[i] := ' ';
            Inc(i);
          end;
        end;
      '(':
        if (i < n) and (Result[i + 1] = '*') then
        begin
          Result[i] := ' ';
          Result[i + 1] := ' ';
          Inc(i, 2);
          while (i <= n) and
                not ((Result[i] = '*') and (i < n) and (Result[i + 1] = ')')) do
          begin
            if (Result[i] <> #10) and (Result[i] <> #13) then
              Result[i] := ' ';
            Inc(i);
          end;
          if i <= n then
          begin
            Result[i] := ' ';
            Result[i + 1] := ' ';
            Inc(i, 2);
          end;
        end
        else
          Inc(i);
    else
      Inc(i);
    end;
  end;
end;

function HatForm1Alias(const ACode, AAlias: string): Boolean;
var
  rest, muster: string;
  p, n: Integer;
begin
  Result := False;
  muster := 'Form1.' + AAlias;
  rest := ACode;
  p := Pos(muster, rest);
  while p > 0 do
  begin
    n := p + Length(muster);
    if (n > Length(rest)) or
       not (rest[n] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) then
    begin
      Result := True;
      Exit;
    end;
    Delete(rest, 1, p);
    p := Pos(muster, rest);
  end;
end;

procedure TKomponentenNamenTests.TestKeineLegacyAliase;
const
  Aliase: array[0..139] of string = (
    'Button1', 'ComboBox1', 'ComboBox10', 'ComboBox11', 'ComboBox12', 'ComboBox13',
    'ComboBox14', 'ComboBox15', 'ComboBox16', 'ComboBox17', 'ComboBox18', 'ComboBox19',
    'ComboBox2', 'ComboBox20', 'ComboBox21', 'ComboBox22', 'ComboBox23', 'ComboBox24',
    'ComboBox25', 'ComboBox26', 'ComboBox3', 'ComboBox4', 'ComboBox5', 'ComboBox6',
    'ComboBox7', 'ComboBox8', 'ComboBox9', 'DBCheckBox1', 'DBComboBox1', 'DBComboBox3',
    'DBComboBox7', 'DBEdit1', 'DBEdit10', 'DBEdit12', 'DBEdit13', 'DBEdit14',
    'DBEdit16', 'DBEdit17', 'DBEdit18', 'DBEdit19', 'DBEdit2', 'DBEdit20',
    'DBEdit21', 'DBEdit22', 'DBEdit3', 'DBEdit32', 'DBEdit33', 'DBEdit35',
    'DBEdit36', 'DBEdit37', 'DBEdit38', 'DBEdit39', 'DBEdit40', 'DBEdit41',
    'DBEdit42', 'DBEdit43', 'DBEdit44', 'DBEdit45', 'DBEdit46', 'DBEdit47',
    'DBEdit48', 'DBEdit49', 'DBEdit5', 'DBEdit50', 'DBEdit51', 'DBEdit52',
    'DBEdit55', 'DBEdit56', 'DBEdit57', 'DBEdit61', 'DBEdit62', 'DBEdit63',
    'DBEdit69', 'DBEdit7', 'DBEdit8', 'DBEdit9', 'DBGrid1', 'DBGrid2',
    'DBGrid3', 'DBMemo1', 'DBNavigator1', 'DBText1', 'DBText2', 'Edit1',
    'Edit10', 'Edit11', 'Edit12', 'Edit13', 'Edit14', 'Edit15',
    'Edit16', 'Edit2', 'Edit3', 'Edit30', 'Edit31', 'Edit4',
    'Edit5', 'Edit6', 'Edit7', 'Edit8', 'Edit9', 'FileListBox1',
    'FileListBox2', 'Image1', 'Label10', 'Label11', 'Label12', 'Label18',
    'Label19', 'Label20', 'Label22', 'Label23', 'Label24', 'Label25',
    'Label3', 'Label35', 'Label44', 'Label45', 'Label46', 'Label47',
    'Label48', 'Label49', 'Label5', 'Label6', 'Label64', 'Label67',
    'Label69', 'Label7', 'Label70', 'Label71', 'Label79', 'Label8',
    'Label81', 'Memo1', 'Panel1', 'StringGrid1', 'StringGrid2', 'StringGrid3',
    'StringGrid5', 'UpDown1'
  );
var
  daten: TStringList;
  code, pfad: string;
  i: Integer;
  sr: TSearchRec;
  ordner: array[0..11] of string;
  o: Integer;
begin
  daten := TStringList.Create;
  try
    daten.LoadFromFile(ExtractFilePath(ParamStr(0)) + '..\Views\AHNHauptfenster.pas');
    code := CodeText(daten.Text);
    for i := Low(Aliase) to High(Aliase) do
    begin
      Check(Pos(' ' + Aliase[i] + ': T', code) = 0,
        'Alias-Deklaration ' + Aliase[i] + ' steht noch im Host');
      Check(Pos(' ' + Aliase[i] + ' := ', code) = 0,
        'Alias-Zuweisung ' + Aliase[i] + ' steht noch im Host');
    end;

    ordner[0] := 'Views';
    ordner[1] := 'ViewModels';
    ordner[2] := 'Vertraege';
    ordner[3] := 'Models';
    ordner[4] := 'Daten';
    ordner[5] := 'Dienste';
    ordner[6] := 'Formatierung';
    ordner[7] := 'Ressourcen';
    ordner[8] := 'Infrastruktur';
    ordner[9] := 'Helfer';
    ordner[10] := 'Tests';
    ordner[11] := 'tools';
    for o := Low(ordner) to High(ordner) do
    begin
      pfad := ExtractFilePath(ParamStr(0)) + '..\' + ordner[o] + '\*.pas';
      if FindFirst(pfad, faAnyFile, sr) <> 0 then
        Continue;
      try
        repeat
          daten.LoadFromFile(ExtractFilePath(ParamStr(0)) + '..\' + ordner[o] + '\' + sr.Name);
          code := CodeText(daten.Text);
          for i := Low(Aliase) to High(Aliase) do
            Check(not HatForm1Alias(code, Aliase[i]),
              'Form1.' + Aliase[i] + ' steht noch in ' + sr.Name);
        until FindNext(sr) <> 0;
      finally
        FindClose(sr);
      end;
    end;
  finally
    daten.Free;
  end;
end;

initialization
  RegisterTest(TKomponentenNamenTests.Suite);
end.
