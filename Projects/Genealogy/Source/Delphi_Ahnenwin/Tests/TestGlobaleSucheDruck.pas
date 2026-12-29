unit TestGlobaleSucheDruck;

interface

implementation

uses Windows, SysUtils, StrUtils, Classes, DB, DBClient, Graphics, Forms, ExtCtrls,
  TestFramework,
  AHNGlobaleSucheDruckDienst, AHNGlobaleSucheVorschauSeiten,
  AHNDruckvorschau, AHNGlobals;

type
  TGlobaleSucheDruckPortProbe = class(TInterfacedObject,
    IGlobaleSucheDruckPort)
  public
    Ablauf: string;
    Anzahl: Integer;
    AbbruchTitel: Boolean;
    Daten: TDataSet;
    Titel: string;
    Untertitel: string;
    Meldung: string;
    DialogTitel: string;
    DialogPrompt: string;
    VorschauDatenStimmt: Boolean;
    procedure SetzeDruckmodus;
    function Trefferzahl: Integer;
    procedure ZeigeMeldung(const AText: string);
    function FrageBerichtstitel(const ATitel, APrompt: string;
      var AWert: string): Boolean;
    procedure MerkeBerichtstitel(const ATitel, AUntertitel: string);
    function Druckdaten: TDataSet;
    procedure OeffneDruckdaten;
    procedure BereiteVorschauVor(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
  end;

  TGlobaleSucheDruckTests = class(TTestCase)
  private
    FPortObjekt: TGlobaleSucheDruckPortProbe;
    FPort: IGlobaleSucheDruckPort;
    FDaten: TClientDataSet;
    FDienst: TGlobaleSucheDruckDienst;
    FScrollFehler: Boolean;
    procedure FehlerBeimScrollen(Sender: TDataSet);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestErgebnisseWerdenMitEingegebenemTitelGedruckt;
    procedure TestKeineTrefferBeendenDenAblaufVorDemDialog;
    procedure TestTitelabbruchOeffnetKeinenBericht;
    procedure TestInterneVorschauUebernimmtAlle15FelderUndStelltCursorWiederHer;
    procedure TestInterneVorschauPaginiertAlleSuchzeilen;
    procedure TestFokoSnapshotUndLeereListe;
    procedure TestFokoEditUndLesefehlerErhaltenQuelle;
    procedure TestFokoSeitenVorschauUndPDF;
  end;

procedure FokoFelderAnlegen(ADaten: TClientDataSet);
const
  Namen: array[0..8] of string =
    ('NAME', 'BEKENN', 'STAAT', 'PLZ_KZ', 'ORT', 'TER', 'MK', 'VON', 'BIS');
var
  i: Integer;
begin
  for i := Low(Namen) to High(Namen) do
    ADaten.FieldDefs.Add(Namen[i], ftString, 64);
  ADaten.CreateDataSet;
end;

procedure TGlobaleSucheDruckTests.FehlerBeimScrollen(Sender: TDataSet);
begin
  if FScrollFehler then
  begin
    FScrollFehler := False;
    raise Exception.Create('Synthetischer Lesefehler');
  end;
end;

procedure GlobaleSuchfelderAnlegen(ADaten: TClientDataSet);
const
  Stringfelder: array[0..13] of string =
    ('name', 'gebtag', 'gebmonat', 'gebjahr', 'gebort', 'sttag',
     'stmonat', 'stjahr', 'stort', 'htag', 'hmonat', 'hjahr', 'hort',
     'hname');
var
  i: Integer;
begin
  ADaten.FieldDefs.Add('nummer', ftInteger);
  for i := Low(Stringfelder) to High(Stringfelder) do
    ADaten.FieldDefs.Add(Stringfelder[i], ftString, 64);
  ADaten.CreateDataSet;
end;

procedure TGlobaleSucheDruckPortProbe.SetzeDruckmodus;
begin
  Ablauf := Ablauf + 'Modus;';
end;

function TGlobaleSucheDruckPortProbe.Trefferzahl: Integer;
begin
  Ablauf := Ablauf + 'Treffer;';
  Result := Anzahl;
end;

procedure TGlobaleSucheDruckPortProbe.ZeigeMeldung(const AText: string);
begin
  Meldung := AText;
  Ablauf := Ablauf + 'Meldung;';
end;

function TGlobaleSucheDruckPortProbe.FrageBerichtstitel(const ATitel,
  APrompt: string; var AWert: string): Boolean;
begin
  DialogTitel := ATitel;
  DialogPrompt := APrompt;
  Ablauf := Ablauf + 'Titelabfrage;';
  AWert := 'Trefferliste';
  Result := not AbbruchTitel;
end;

procedure TGlobaleSucheDruckPortProbe.MerkeBerichtstitel(const ATitel,
  AUntertitel: string);
begin
  Titel := ATitel;
  Untertitel := AUntertitel;
  Ablauf := Ablauf + 'Titelmerken;';
end;

function TGlobaleSucheDruckPortProbe.Druckdaten: TDataSet;
begin
  Ablauf := Ablauf + 'Datenquelle;';
  Result := Daten;
end;

procedure TGlobaleSucheDruckPortProbe.OeffneDruckdaten;
begin
  Ablauf := Ablauf + 'DatenOeffnen;';
end;

procedure TGlobaleSucheDruckPortProbe.BereiteVorschauVor(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  VorschauDatenStimmt := (ADataSet = Daten) and (ATitel = Titel) and
    (AUntertitel = Untertitel);
  Ablauf := Ablauf + 'Vorschau;';
end;

procedure TGlobaleSucheDruckTests.SetUp;
begin
  inherited SetUp;
  FDaten := TClientDataSet.Create(nil);
  FPortObjekt := TGlobaleSucheDruckPortProbe.Create;
  FPort := FPortObjekt;
  FPortObjekt.Daten := FDaten;
  FPortObjekt.Anzahl := 3;
  FDienst := TGlobaleSucheDruckDienst.Create(FPort);
end;

procedure TGlobaleSucheDruckTests.TearDown;
begin
  FDienst.Free;
  FPort := nil;
  FPortObjekt := nil;
  FDaten.Free;
  inherited TearDown;
end;

procedure TGlobaleSucheDruckTests.TestErgebnisseWerdenMitEingegebenemTitelGedruckt;
begin
  Check(FDienst.Ausfuehren = gsdeVorschauVorbereitet);
  CheckEquals('Modus;Treffer;Titelabfrage;Titelmerken;Datenquelle;DatenOeffnen;Vorschau;',
    FPortObjekt.Ablauf);
  CheckEquals('Trefferliste', FPortObjekt.Titel);
  CheckEquals('Nr.       Name geb.am in ...', FPortObjekt.Untertitel);
  CheckEquals('Globale Suche', FPortObjekt.DialogTitel);
  CheckEquals('Überschrift: ', FPortObjekt.DialogPrompt);
  Check(FPortObjekt.VorschauDatenStimmt,
    'Die interne Vorschau erhaelt Datensatz, Titel und Untertitel');
end;

procedure TGlobaleSucheDruckTests.TestKeineTrefferBeendenDenAblaufVorDemDialog;
begin
  FPortObjekt.Anzahl := 0;
  Check(FDienst.Ausfuehren = gsdeKeineTreffer);
  CheckEquals('Modus;Treffer;Meldung;', FPortObjekt.Ablauf);
  CheckEquals('Keine Suchergebnisse vorhanden.', FPortObjekt.Meldung);
end;

procedure TGlobaleSucheDruckTests.TestTitelabbruchOeffnetKeinenBericht;
begin
  FPortObjekt.AbbruchTitel := True;
  Check(FDienst.Ausfuehren = gsdeAbgebrochen);
  CheckEquals('Modus;Treffer;Titelabfrage;', FPortObjekt.Ablauf);
end;

procedure TGlobaleSucheDruckTests.TestInterneVorschauUebernimmtAlle15FelderUndStelltCursorWiederHer;
const
  ErsteWerte: array[0..14] of string =
    ('101', 'Nachname Eins', '*', '02', '1901', 'Koblenz',
     '+', '03', '1980', 'Bonn', 'oo', '04', '1922', 'Köln',
     'Partner Eins');
var
  Vorschau: TGlobaleSucheVorschauSeiten;
  FormularVorschau: TDruckvorschauForm;
  Bitmap: TBitmap;
  i: Integer;
begin
  GlobaleSuchfelderAnlegen(FDaten);
  FDaten.Append;
  for i := Low(ErsteWerte) to High(ErsteWerte) do
    if i = 0 then
      FDaten.FieldByName('nummer').AsInteger := StrToInt(ErsteWerte[i])
    else
      FDaten.Fields[i].AsString := ErsteWerte[i];
  FDaten.Post;
  FDaten.Append;
  FDaten.FieldByName('nummer').AsInteger := 202;
  FDaten.FieldByName('name').AsString := 'Nachname Zwei';
  FDaten.Post;
  FDaten.First;
  FDaten.Next;

  Vorschau := TGlobaleSucheVorschauSeiten.Create(FDaten, 'Trefferliste',
    'Nr.       Name geb.am in ...', 1123, 794);
  try
    CheckEquals(2, Vorschau.Zeilenanzahl);
    for i := Low(ErsteWerte) to High(ErsteWerte) do
      CheckEquals(ErsteWerte[i], Vorschau.Zellenwert[0, i],
        'Feldindex ' + IntToStr(i));
    CheckEquals('Nachname Zwei', FDaten.FieldByName('name').AsString,
      'Der Quelldatensatzcursor wird wiederhergestellt');
    CheckEquals(1123, Vorschau.Seite(0).Width);
    CheckEquals(794, Vorschau.Seite(0).Height);
    Check(Vorschau.Anzahl >= 1);
    Bitmap := TBitmap.Create;
    try
      Bitmap.Width := 1123;
      Bitmap.Height := 794;
      Vorschau.ZeichneSeite(Bitmap.Canvas, Bitmap.Width, Bitmap.Height, 0);
    finally
      Bitmap.Free;
    end;
    FormularVorschau := TDruckvorschauForm.Create(nil);
    try
      FormularVorschau.BereiteGlobaleSucheVorschauVor(FDaten,
        'Trefferliste', 'Nr.       Name geb.am in ...');
      Check(FormularVorschau.FamilienblattVorschauAktiv);
      Check(not FormularVorschau.ListenVorschauAktiv);
      Check(FormularVorschau.FamilienblattSeitenzahl >= 1);
      Check(FormularVorschau.btnA3.Visible);
    finally
      FormularVorschau.Free;
    end;
  finally
    Vorschau.Free;
  end;
end;

procedure TGlobaleSucheDruckTests.TestInterneVorschauPaginiertAlleSuchzeilen;
var
  Vorschau: TGlobaleSucheVorschauSeiten;
  FormularVorschau: TDruckvorschauForm;
  AlteSeitenzahl: Integer;
  i: Integer;
begin
  AlteSeitenzahl := gSeitenZahl;
  GlobaleSuchfelderAnlegen(FDaten);
  for i := 1 to 80 do
  begin
    FDaten.Append;
    FDaten.FieldByName('nummer').AsInteger := i;
    FDaten.FieldByName('name').AsString := 'Person ' + IntToStr(i);
    FDaten.FieldByName('hname').AsString := 'Partner ' + IntToStr(i);
    FDaten.Post;
  end;
  Vorschau := TGlobaleSucheVorschauSeiten.Create(FDaten, 'Trefferliste',
    'Nr.       Name geb.am in ...', 1123, 794);
  try
    CheckEquals(80, Vorschau.Zeilenanzahl);
    Check(Vorschau.Anzahl > 1, 'Viele Treffer muessen auf mehrere Seiten laufen');
    CheckEquals('Partner 80', Vorschau.Zellenwert[79, 14]);
    Vorschau.SetzeSeitengroesse(1587, 1123);
    CheckEquals(80, Vorschau.Zeilenanzahl);
    Check(Vorschau.Anzahl >= 1);
    CheckEquals('Partner 80', Vorschau.Zellenwert[79, 14]);
  finally
    Vorschau.Free;
  end;
  FormularVorschau := TDruckvorschauForm.Create(nil);
  try
    FormularVorschau.BereiteGlobaleSucheVorschauVor(FDaten,
      'Trefferliste', 'Nr.       Name geb.am in ...');
    Check(FormularVorschau.FamilienblattSeitenzahl > 1);
    CheckEquals(FormularVorschau.FamilienblattSeitenzahl, gSeitenZahl);
    CheckEquals('Seite 1 von ' + IntToStr(gSeitenZahl),
      FormularVorschau.lblWert2.Caption);
    FormularVorschau.btnWert3Click(nil);
    CheckEquals(2, FormularVorschau.VorschauSeite);
    CheckEquals('Seite 2 von ' + IntToStr(gSeitenZahl),
      FormularVorschau.lblWert2.Caption);
  finally
    FormularVorschau.Free;
    gSeitenZahl := AlteSeitenzahl;
  end;
end;

procedure TGlobaleSucheDruckTests.TestFokoSnapshotUndLeereListe;
const
  Werte: array[0..8] of string =
    ('Alpha', 'ev', 'DE', '12345', 'Koblenz', 'ABC', '12', '1700', '1900');
var
  Seiten: TGlobaleSucheVorschauSeiten;
  i: Integer;
begin
  FokoFelderAnlegen(FDaten);
  Seiten := TGlobaleSucheVorschauSeiten.CreateFoko(FDaten, 794, 1123);
  try
    CheckEquals(0, Seiten.Zeilenanzahl);
    CheckEquals(1, Seiten.Anzahl);
  finally
    Seiten.Free;
  end;
  FDaten.Append;
  for i := 0 to 8 do
    FDaten.Fields[i].AsString := Werte[i];
  FDaten.Post;
  FDaten.Append;
  FDaten.FieldByName('NAME').AsString := 'Beta';
  FDaten.Post;
  FDaten.Filter := 'NAME = ''Alpha''';
  FDaten.Filtered := True;
  Seiten := TGlobaleSucheVorschauSeiten.CreateFoko(FDaten, 794, 1123);
  try
    CheckEquals(1, Seiten.Zeilenanzahl);
    for i := 0 to 8 do
      CheckEquals(Werte[i], Seiten.Zellenwert[0, i]);
    CheckEquals('Alpha', FDaten.FieldByName('NAME').AsString);
    Check(FDaten.Filtered);
  finally
    Seiten.Free;
  end;
  FDaten.Filtered := False;
  FDaten.Last;
  Seiten := TGlobaleSucheVorschauSeiten.CreateFoko(FDaten, 794, 1123);
  try
    CheckEquals(2, Seiten.Zeilenanzahl);
    CheckEquals('Beta', Seiten.Zellenwert[1, 0]);
    CheckEquals('Beta', FDaten.FieldByName('NAME').AsString);
  finally
    Seiten.Free;
  end;
end;

procedure TGlobaleSucheDruckTests.TestFokoEditUndLesefehlerErhaltenQuelle;
var
  Seiten: TGlobaleSucheVorschauSeiten;
  Abgewiesen: Boolean;
begin
  FokoFelderAnlegen(FDaten);
  FDaten.AppendRecord(['Alpha', '', '', '', '', '', '', '', '']);
  FDaten.AppendRecord(['Beta', '', '', '', '', '', '', '', '']);
  FDaten.Last;
  FDaten.Edit;
  FDaten.FieldByName('NAME').AsString := 'Noch nicht gespeichert';
  Abgewiesen := False;
  try
    Seiten := TGlobaleSucheVorschauSeiten.CreateFoko(FDaten, 794, 1123);
    Seiten.Free;
  except
    on E: Exception do Abgewiesen := True;
  end;
  Check(Abgewiesen);
  Check(FDaten.State = dsEdit);
  CheckEquals('Noch nicht gespeichert', FDaten.FieldByName('NAME').AsString);
  FDaten.Cancel;
  FDaten.Append;
  FDaten.FieldByName('NAME').AsString := 'Neuer Datensatz';
  Abgewiesen := False;
  try
    Seiten := TGlobaleSucheVorschauSeiten.CreateFoko(FDaten, 794, 1123);
    Seiten.Free;
  except
    on E: Exception do Abgewiesen := True;
  end;
  Check(Abgewiesen);
  Check(FDaten.State = dsInsert);
  CheckEquals('Neuer Datensatz', FDaten.FieldByName('NAME').AsString);
  FDaten.Cancel;
  FDaten.Last;
  FScrollFehler := True;
  FDaten.AfterScroll := FehlerBeimScrollen;
  Abgewiesen := False;
  try
    Seiten := TGlobaleSucheVorschauSeiten.CreateFoko(FDaten, 794, 1123);
    Seiten.Free;
  except
    on E: Exception do
      Abgewiesen := E.Message = 'Synthetischer Lesefehler';
  end;
  FDaten.AfterScroll := nil;
  Check(Abgewiesen);
  Check(not FDaten.ControlsDisabled);
  CheckEquals('Beta', FDaten.FieldByName('NAME').AsString);
end;

procedure TGlobaleSucheDruckTests.TestFokoSeitenVorschauUndPDF;
var
  Vorschau, AltForm: TDruckvorschauForm;
  Bild: TImage;
  PDF: TStringList;
  Unvollstaendig: TClientDataSet;
  SuchDaten: TClientDataSet;
  Dateiname: string;
  i, AlteSeiten, AnzahlSeiten, Treffer, Position: Integer;
  Abgewiesen: Boolean;
begin
  FokoFelderAnlegen(FDaten);
  for i := 1 to 100 do
    FDaten.AppendRecord(['Person' + Format('%.3d', [i]), 'ev', 'DE', '12345',
      'Koblenz', 'ABC', '12', '1700', '1900']);
  AltForm := DruckvorschauForm;
  AlteSeiten := gSeitenZahl;
  Vorschau := TDruckvorschauForm.Create(nil);
  PDF := TStringList.Create;
  Dateiname := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'foko-' + IntToStr(GetCurrentProcessId) + '-' +
    IntToStr(GetTickCount) + '.pdf';
  try
    DruckvorschauForm := Vorschau;
    Vorschau.BereiteFokoVorschauVor(FDaten);
    Check(Vorschau.FamilienblattSeitenzahl > 1);
    Check(not Vorschau.sbtWert3.Visible);
    Check(not Vorschau.btnA.Visible);
    Bild := Vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
    CheckEquals(794, Bild.Picture.Bitmap.Width);
    CheckEquals(1123, Bild.Picture.Bitmap.Height);
    AnzahlSeiten := Vorschau.FamilienblattSeitenzahl;
    Unvollstaendig := TClientDataSet.Create(nil);
    try
      Unvollstaendig.FieldDefs.Add('NAME', ftString, 32);
      Unvollstaendig.CreateDataSet;
      Abgewiesen := False;
      try
        Vorschau.BereiteFokoVorschauVor(Unvollstaendig);
      except
        on E: Exception do Abgewiesen := True;
      end;
      Check(Abgewiesen);
      CheckEquals(AnzahlSeiten, Vorschau.FamilienblattSeitenzahl);
      Check(Vorschau.FamilienblattVorschauAktiv);
    finally
      Unvollstaendig.Free;
    end;
    Vorschau.ExportiereFamilienblattPDF(Dateiname);
    PDF.LoadFromFile(Dateiname);
    Check(Pos('%PDF-', PDF.Text) = 1);
    for i := 1 to 100 do
      Check(Pos('Person' + Format('%.3d', [i]), PDF.Text) > 0,
        'Fehlende PDF-Zeile ' + IntToStr(i));
    Check(Pos('Koblenz', PDF.Text) > 0);
    Check(Pos('12345', PDF.Text) > 0);
    Check(Pos('1700', PDF.Text) > 0);
    Check(Pos('1900', PDF.Text) > 0);
    Treffer := 0;
    Position := 1;
    repeat
      Position := PosEx('/MediaBox', PDF.Text, Position);
      if Position > 0 then
      begin
        Inc(Treffer);
        Inc(Position, Length('/MediaBox'));
      end;
    until Position = 0;
    CheckEquals(AnzahlSeiten, Treffer);
    Check(Pos('/MediaBox [0 0 596 842]', PDF.Text) > 0,
      'A4 muss in PDF-Punkten ausgegeben werden');
    Treffer := 0;
    Position := 1;
    repeat
      Position := PosEx('FOKO-Datei', PDF.Text, Position);
      if Position > 0 then
      begin
        Inc(Treffer);
        Inc(Position, Length('FOKO-Datei'));
      end;
    until Position = 0;
    CheckEquals(AnzahlSeiten, Treffer);
    Vorschau.btnA3Click(nil);
    CheckEquals(1123, Bild.Picture.Bitmap.Width);
    CheckEquals(1587, Bild.Picture.Bitmap.Height);
    Vorschau.ExportiereFamilienblattPDF(Dateiname);
    PDF.LoadFromFile(Dateiname);
    Check(Pos('/MediaBox [0 0 842 1190]', PDF.Text) > 0,
      'A3 muss in PDF-Punkten ausgegeben werden');
    Vorschau.SetzeVorschauAusrichtung(True);
    CheckEquals(1587, Bild.Picture.Bitmap.Width);
    CheckEquals(1123, Bild.Picture.Bitmap.Height);
    Vorschau.ExportiereFamilienblattPDF(Dateiname);
    PDF.LoadFromFile(Dateiname);
    Check(Pos('/MediaBox [0 0 1190 842]', PDF.Text) > 0,
      'A3 quer muss in PDF-Punkten ausgegeben werden');
    SuchDaten := TClientDataSet.Create(nil);
    try
      GlobaleSuchfelderAnlegen(SuchDaten);
      SuchDaten.Append;
      SuchDaten.FieldByName('nummer').AsInteger := 101;
      SuchDaten.FieldByName('name').AsString := 'Globale Person';
      SuchDaten.Post;
      Vorschau.BereiteGlobaleSucheVorschauVor(SuchDaten, 'Globale Suche',
        'Nr.       Name');
      Vorschau.FormShow(nil);
      Check(Vorschau.sbtWert3.Visible);
      CheckEquals(1123, Bild.Picture.Bitmap.Width);
      CheckEquals(794, Bild.Picture.Bitmap.Height);
      Vorschau.ExportiereFamilienblattPDF(Dateiname);
      PDF.LoadFromFile(Dateiname);
      Check(Pos('Globale Person', PDF.Text) > 0);
      Check(Pos('/MediaBox [0 0 842 596]', PDF.Text) > 0);
    finally
      SuchDaten.Free;
    end;
  finally
    if FileExists(Dateiname) then
      DeleteFile(Dateiname);
    PDF.Free;
    Vorschau.Free;
    DruckvorschauForm := AltForm;
    gSeitenZahl := AlteSeiten;
  end;
end;

initialization
  RegisterTest(TGlobaleSucheDruckTests.Suite);
end.
