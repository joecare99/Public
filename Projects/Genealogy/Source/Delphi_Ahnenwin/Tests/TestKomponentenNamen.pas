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
  AHNFokoBearbeiten, AHNFokoAbkuerzungen, AHNImportExport;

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
    procedure TestEventnamenFolgenElementnamen;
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
    Check(KomponentVon(f, 'edtNameOderNummer') is TEdit,
      'edtNameOderNummer ist TEdit');
    Check(KomponentVon(f, 'edtVornamen') is TEdit, 'edtVornamen ist TEdit');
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

initialization
  RegisterTest(TKomponentenNamenTests.Suite);
end.
