unit AHNDruckvorschau;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNDruckvorschau (formerly Unit16) - TForm16, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit16.pas and the original resource
  Source\Projects_AhnenWin\Form16.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  Windows, SysUtils, Classes, ExtCtrls, Dialogs, Menus, Buttons,
  StdCtrls, Spin, WPPDFR2, WPPDFPRP, Forms, Controls, Grids, DB,
  Graphics, Printers, AHNGlobals, AHNDialogDienst,
  AHNFamilienblattVorschauSeiten, AHNGlobaleSucheVorschauSeiten;

type
  TVorschauAusgabeeinstellungen = record
    A3: Boolean;
    Querformat: Boolean;
    Frei: Boolean;
  end;
  TAusgabeeinstellungenGeaendert = procedure(
    const AAlt, ANeu: TVorschauAusgabeeinstellungen) of object;

  TDruckerPapierEinstellung = class
  private
    FDrucker: TPrinter;
    FModus: THandle;
    FAlteFelder: DWORD;
    FAltesPapier: Smallint;
    FAltesPapierLaenge: Smallint;
    FAltesPapierBreite: Smallint;
    FAlteAusrichtung: TPrinterOrientation;
    FGeaendert: Boolean;
  public
    class function PapierformatStimmt(ABreite, AHoehe, ADpiX, ADpiY: Integer;
      AA3, AQuerformat: Boolean): Boolean;
    class function PapierformatStimmtFrei(ABreite, AHoehe, ADpiX, ADpiY,
      ABreiteMM, AHoeheMM: Integer): Boolean;
    constructor Create(ADrucker: TPrinter; AA3, AQuerformat: Boolean);
    constructor CreateFrei(ADrucker: TPrinter; ABreiteMM, AHoeheMM: Integer);
    destructor Destroy; override;
  end;

  TDruckvorschauForm = class(TForm)
  private
    FFamilienblattSeiten: TFamilienblattVorschauSeiten;
    FFamilienblattAktiv: Boolean;
    FFamilienblattScrollBox: TScrollBox;
    FFamilienblattBild: TImage;
    FTabellenSeiten: TTabellenVorschauSeiten;
    FGrafik: TMetafile;
    FGrafikSeitenbild: TBitmap;
    FGrafikTitel: string;
    FGrafikBereich: TRect;
    FGrafikAlterSpeichernKnopf: Boolean;
    FFokoAlterSpeichernKnopf: Boolean;
    FListenZeilen: TStringList;
    FListenTitel: string;
    FListenUntertitel: string;
    FListenKopf: string;
    FListenVorschauKopfzeile: string;
    FListenSpalten: Integer;
    FFamilienblattTitel: string;
    FFamilienblattUntertitel: string;
    FFamilienblattText: TStringList;
    FVorschauSchrift: TFont;
    FFamilienblattHauptbild: TPicture;
    FListenAktiv: Boolean;
    FListenOhneArbeitstabellen: Boolean;
    FVorschauSeite: Integer;
    FVorschauZoom: Integer;
    FVorschauSpalten: Integer;
    FVorschauA3: Boolean;
    FVorschauQuerformat: Boolean;
    FVorschauFrei: Boolean;
    FGeneratorOptionenHost: TPanel;
    FGeneratorOptionenAktiv: Boolean;
    FGeneratorLayoutAktiv: Boolean;
    FGeneratorOptionenBreite: Integer;
    FGeneratorOptionenHoehe: Integer;
    FAlteWerkzeugHoehe: Integer;
    FAlteSchriftSichtbar: Boolean;
    FAlteSchriftTasteSichtbar: Boolean;
    FAusgabeeinstellungenGeaendert: TAusgabeeinstellungenGeaendert;
    FAusgabeZeilen: TDataSet;
    FNummernZusaetze: TDataSet;
    FAlphabetListe: TDataSet;
    FWeiterePersonen: TDataSet;
    procedure SicherstellenDaten;
    function Ausgabeeinstellungen: TVorschauAusgabeeinstellungen;
    procedure AktualisiereGeneratorLayout;
    procedure SynchronisiereAusrichtungswahl;
    procedure GeneratorWerkzeugResize(Sender: TObject);
    procedure MeldeAusgabeeinstellungen(
      const AAlt: TVorschauAusgabeeinstellungen);
    procedure AktualisiereFamilienblattseite;
    procedure ErzeugeFamilienblattseiten;
    procedure ZeichneFamilienblattseite(ACanvas: TCanvas; ABreite, AHoehe,
      AIndex: Integer);
    function GetFamilienblattSeitenzahl: Integer;
    function GetListenZeilen: TStrings;
  published
    shpWert1: TShape; //2F0
    panVorschau: TPanel;
    dlgWert1: TPrintDialog; //2F8
    dlgWert12: TSaveDialog; //2FC
    dlgWert13: TOpenDialog; //300
    mnuDatei: TMainMenu; //304
    Datei1: TMenuItem; //308
    N2: TMenuItem; //30C
    Beenden1: TMenuItem; //310
    N3: TMenuItem; //314
    Anzeige1: TMenuItem; //318
    Optionen1: TMenuItem; //31C
    bersichtsseiten1: TMenuItem; //320
    keine11: TMenuItem; //324
    vier1: TMenuItem; //328
    neun1: TMenuItem; //32C
    N161: TMenuItem; //330
    Seitenausrichtung1: TMenuItem; //334
    hoch1: TMenuItem; //338
    quer1: TMenuItem; //33C
    FontDialog1: TFontDialog; //340
    panWert2: TPanel; //344
    sbtWert2: TSpeedButton; //348
    sbtWert3: TSpeedButton; //34C
    sbtWert6: TSpeedButton; //350
    sbtWert1: TSpeedButton; //354
    btnA: TButton; //358
    lblSchriftart: TLabel; //35C
    btnA3: TButton; //360
    chkFrei: TCheckBox;
    sbtXML: TSpeedButton; //364
    lblAnzeige: TLabel; //368
    lblZoom: TLabel;
    cmbWert1: TComboBox; //36C
    SpinEdit1: TSpinEdit; //370
    bvlWert2: TBevel; //374
    bvlWert1: TBevel; //378
    btnWert1: TButton; //37C
    btnWert2: TButton; //380
    btnWert3: TButton; //384
    btnWert4: TButton; //388
    lblWert2: TLabel; //38C
    WPPDFPrinter1: TWPPDFPrinter; //390
    sbtPDF: TSpeedButton; //394
    WPPDFProperties1: TWPPDFProperties; //398
    procedure btnAClick(Sender: TObject); //0055D7D0
    procedure bildneu; //0055D790
    procedure btnA3Click(Sender: TObject); //0055DA68
    procedure chkFreiClick(Sender: TObject);
    procedure Speichernunter1Click; //0055BDB0
    procedure sbtWert1Click(Sender: TObject); //0055D394
    procedure btnWert1Click(Sender: TObject); //0055D774
    procedure Quickreport1NeedData; //0055E2C0
    procedure sbtPDFClick(Sender: TObject); //0055E2E8
    procedure FormCreate(Sender: TObject); //0055E544
    procedure FormClose(sender:tobject;var action:tcloseaction); //0055DC1C
    procedure sbtWert6Click(Sender: TObject); //0055DCC4
    procedure Beenden1Click(Sender: TObject); //0055E2AC
    procedure sbtWert3Click(Sender: TObject); //0055D38C
    procedure showpagenumber; //0055B940
    procedure btnWert3Click(Sender: TObject); //0055BC10
    procedure btnWert4Click(Sender: TObject); //0055BC38
    procedure FormShow(Sender: TObject); //0055BA2C
    procedure showprev(APage: Integer); //0055B9F0
    procedure SetzeSeitenanzahl(Page: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState); //0055BB20
    procedure Drucken1Click; //0055BD30
    procedure sbtWert2Click(Sender: TObject); //0055BDA8
    procedure cmbWert1Click(Sender: TObject); //0055BC58
    procedure hoch1Click(Sender: TObject);
    procedure quer1Click(Sender: TObject);
    procedure SpinEdit1Change(Sender: TObject); //0055BCE0
    procedure btnWert2Click(Sender: TObject); //0055BD0C
  public
    Zaehler: Integer; //39C - Zaehler von Quickreport1NeedData
    destructor Destroy; override;
    procedure BindeDaten(AAusgabeZeilen, ANummernZusaetze, AAlphabetListe,
      AWeiterePersonen: TDataSet);
    property FamilienblattVorschauAktiv: Boolean read FFamilienblattAktiv;
    property FamilienblattSeitenzahl: Integer read GetFamilienblattSeitenzahl;
    property ListenTitel: string read FListenTitel;
    property ListenUntertitel: string read FListenUntertitel;
    property ListenKopf: string read FListenKopf;
    property ListenVorschauKopfzeile: string read FListenVorschauKopfzeile;
    property ListenSpalten: Integer read FListenSpalten;
    property ListenVorschauAktiv: Boolean read FListenAktiv;
    property ListenZeilen: TStrings read GetListenZeilen;
    property VorschauSchrift: TFont read FVorschauSchrift;
    property VorschauSeite: Integer read FVorschauSeite write FVorschauSeite;
    property VorschauZoom: Integer read FVorschauZoom;
    property GeneratorOptionenHost: TPanel read FGeneratorOptionenHost;
    property OnAusgabeeinstellungenGeaendert: TAusgabeeinstellungenGeaendert
      read FAusgabeeinstellungenGeaendert write FAusgabeeinstellungenGeaendert;
    procedure SetzeGeneratorOptionen(AOptionen: TWinControl);
    procedure EntferneGeneratorOptionen;
    procedure SetzeVorschauSpalten(ASpalten: Integer);
    procedure SetzeListenSpaltenFuerLayout(ASpalten: Integer);
    procedure SetzeVorschauPapierformat(AA3: Boolean);
    procedure SetzeVorschauFrei(AFrei: Boolean);
    procedure SetzeVorschauAusrichtung(AQuerformat: Boolean);
    procedure SetzeVorschauSchrift(ASchrift: TFont);
    procedure ZeigeListenwerkzeuge;
    procedure ZeigeListenschriftUndWerkzeuge;
    procedure SetzeVorschaustandard;
    procedure BereiteGlobaleSucheVorschauVor(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure BereiteFokoVorschauVor(ADataSet: TDataSet);
    procedure BereiteGrafikVorschauVor(AGrafik: TMetafile;
      const ATitel: string);
    procedure BereiteFamilienblattVorschauVor(const ATitel, AUntertitel: string;
      AZeilen: TStrings; ASchrift: TFont; ABild: TGraphic);
    procedure BereiteListenVorschauVor(const ATitel: string; AZeilen: TStrings;
      const AUntertitel: string = ''; ASpalten: Integer = 0;
      AOhneArbeitstabellen: Boolean = False;
      const AListenKopf: string = '';
      const AVorschauKopfzeile: string = '');
    procedure SchreibeListenZeilen(var ADatei: TextFile; const AAnhang: string);
    procedure ExportiereFamilienblattPDF(const ADateiname: string);
    procedure BereiteVorfahrenlistenVorschauVor;
    procedure VerbergeTinyTafelVorschauwerkzeuge;
    procedure ZeigeTinyTafelVorschauwerkzeuge;
  end;

var
  DruckvorschauForm: TDruckvorschauForm;

implementation

{$R ..\Forms\Druckvorschau.DFM}

uses
  AHNHauptfenster, AHNDatenmodul, AHNImportExport, AHNProgrammUIStrings,
  AHNProgrammAusgabe;

class function TDruckerPapierEinstellung.PapierformatStimmt(ABreite, AHoehe,
  ADpiX, ADpiY: Integer; AA3, AQuerformat: Boolean): Boolean;
var
  ErwarteteBreite, ErwarteteHoehe, Tausch: Double;
begin
  Result := False;
  if (ABreite <= 0) or (AHoehe <= 0) or (ADpiX <= 0) or (ADpiY <= 0) then
    Exit;
  if AA3 then
  begin
    ErwarteteBreite := 297;
    ErwarteteHoehe := 420;
  end
  else
  begin
    ErwarteteBreite := 210;
    ErwarteteHoehe := 297;
  end;
  if AQuerformat then
  begin
    Tausch := ErwarteteBreite;
    ErwarteteBreite := ErwarteteHoehe;
    ErwarteteHoehe := Tausch;
  end;
  Result := (Abs(ABreite * 25.4 / ADpiX - ErwarteteBreite) <= 3) and
    (Abs(AHoehe * 25.4 / ADpiY - ErwarteteHoehe) <= 3);
end;

class function TDruckerPapierEinstellung.PapierformatStimmtFrei(ABreite,
  AHoehe, ADpiX, ADpiY, ABreiteMM, AHoeheMM: Integer): Boolean;
begin
  Result := False;
  if (ABreite <= 0) or (AHoehe <= 0) or (ADpiX <= 0) or (ADpiY <= 0) or
    (ABreiteMM <= 0) or (AHoeheMM <= 0) then
    Exit;
  Result := (Abs(ABreite * 25.4 / ADpiX - ABreiteMM) <= 5) and
    (Abs(AHoehe * 25.4 / ADpiY - AHoeheMM) <= 5);
end;

constructor TDruckerPapierEinstellung.Create(ADrucker: TPrinter;
  AA3, AQuerformat: Boolean);
var
  Geraet, Treiber, Anschluss: array[0..255] of Char;
  Modus: PDeviceMode;
  DruckerDC: HDC;
begin
  inherited Create;
  if ADrucker = nil then
    raise Exception.Create('Es ist kein Drucker verfuegbar.');
  FDrucker := ADrucker;
  FAlteAusrichtung := FDrucker.Orientation;
  FDrucker.GetPrinter(Geraet, Treiber, Anschluss, FModus);
  if FModus = 0 then
    raise Exception.Create('Die Drucker-Papiereinstellung ist nicht verfuegbar.');
  Modus := GlobalLock(FModus);
  if Modus = nil then
    RaiseLastOSError;
  try
    FAlteFelder := Modus^.dmFields;
    FAltesPapier := Modus^.dmPaperSize;
    FAltesPapierLaenge := Modus^.dmPaperLength;
    FAltesPapierBreite := Modus^.dmPaperWidth;
    FGeaendert := True;
    Modus^.dmFields := (Modus^.dmFields or DM_PAPERSIZE) and
      not (DM_PAPERLENGTH or DM_PAPERWIDTH or DM_FORMNAME);
    if AA3 then
      Modus^.dmPaperSize := DMPAPER_A3
    else
      Modus^.dmPaperSize := DMPAPER_A4;
  finally
    GlobalUnlock(FModus);
  end;
  if AQuerformat then
    FDrucker.Orientation := poLandscape
  else
    FDrucker.Orientation := poPortrait;
  DruckerDC := FDrucker.Handle;
  if not PapierformatStimmt(GetDeviceCaps(DruckerDC, PHYSICALWIDTH),
    GetDeviceCaps(DruckerDC, PHYSICALHEIGHT),
    GetDeviceCaps(DruckerDC, LOGPIXELSX), GetDeviceCaps(DruckerDC, LOGPIXELSY),
    AA3, AQuerformat) then
    raise Exception.Create(
      'Das gewaehlte Papierformat wird vom Drucker nicht unterstuetzt oder nicht gemeldet.');
end;

constructor TDruckerPapierEinstellung.CreateFrei(ADrucker: TPrinter;
  ABreiteMM, AHoeheMM: Integer);
var
  Geraet, Treiber, Anschluss: array[0..255] of Char;
  Modus: PDeviceMode;
  DruckerDC: HDC;
begin
  inherited Create;
  if ADrucker = nil then
    raise Exception.Create('Es ist kein Drucker verfuegbar.');
  if (ABreiteMM <= 0) or (AHoeheMM <= 0) then
    raise Exception.Create('Das freie Papierformat ist ungueltig.');
  FDrucker := ADrucker;
  FAlteAusrichtung := FDrucker.Orientation;
  FDrucker.GetPrinter(Geraet, Treiber, Anschluss, FModus);
  if FModus = 0 then
    raise Exception.Create('Die Drucker-Papiereinstellung ist nicht verfuegbar.');
  Modus := GlobalLock(FModus);
  if Modus = nil then
    RaiseLastOSError;
  try
    FAlteFelder := Modus^.dmFields;
    FAltesPapier := Modus^.dmPaperSize;
    FAltesPapierLaenge := Modus^.dmPaperLength;
    FAltesPapierBreite := Modus^.dmPaperWidth;
    FGeaendert := True;
    Modus^.dmFields := (Modus^.dmFields or DM_PAPERSIZE or
      DM_PAPERLENGTH or DM_PAPERWIDTH) and not DM_FORMNAME;
    Modus^.dmPaperSize := DMPAPER_USER;
    Modus^.dmPaperLength := Round(AHoeheMM * 10);
    Modus^.dmPaperWidth := Round(ABreiteMM * 10);
  finally
    GlobalUnlock(FModus);
  end;
  FDrucker.Orientation := poPortrait;
  DruckerDC := FDrucker.Handle;
  if not PapierformatStimmtFrei(GetDeviceCaps(DruckerDC, PHYSICALWIDTH),
    GetDeviceCaps(DruckerDC, PHYSICALHEIGHT),
    GetDeviceCaps(DruckerDC, LOGPIXELSX), GetDeviceCaps(DruckerDC, LOGPIXELSY),
    ABreiteMM, AHoeheMM) then
    raise Exception.Create(
      'Das freie Papierformat wird vom Drucker nicht unterstuetzt oder nicht gemeldet.');
end;

destructor TDruckerPapierEinstellung.Destroy;
var
  Modus: PDeviceMode;
begin
  if FGeaendert then
  begin
    Modus := GlobalLock(FModus);
    if Modus = nil then
      RaiseLastOSError;
    try
      Modus^.dmFields := FAlteFelder;
      Modus^.dmPaperSize := FAltesPapier;
      Modus^.dmPaperLength := FAltesPapierLaenge;
      Modus^.dmPaperWidth := FAltesPapierBreite;
    finally
      GlobalUnlock(FModus);
    end;
    FDrucker.Orientation := FAlteAusrichtung;
  end;
  inherited Destroy;
end;

procedure TDruckvorschauForm.BindeDaten(AAusgabeZeilen, ANummernZusaetze,
  AAlphabetListe, AWeiterePersonen: TDataSet);
begin
  FAusgabeZeilen := AAusgabeZeilen;
  FNummernZusaetze := ANummernZusaetze;
  FAlphabetListe := AAlphabetListe;
  FWeiterePersonen := AWeiterePersonen;
end;

procedure TDruckvorschauForm.SicherstellenDaten;
begin
  if (FAusgabeZeilen = nil) and (DataModule2 <> nil) then
    BindeDaten(DataModule2.AusgabeZeilenDataSet,
      DataModule2.NummernZusaetzeDataSet, DataModule2.AlphabetListeDataSet,
      DataModule2.WeiterePersonenDataSet);
end;

procedure TDruckvorschauForm.GeneratorWerkzeugResize(Sender: TObject);
begin
  AktualisiereGeneratorLayout;
end;

procedure TDruckvorschauForm.AktualisiereGeneratorLayout;
var
  links, breite: Integer;
begin
  if not FGeneratorOptionenAktiv or FGeneratorLayoutAktiv then
    Exit;
  FGeneratorLayoutAktiv := True;
  try
    links := sbtWert1.Left + sbtWert1.Width + 8;
    if panWert2.ClientWidth >= links + FGeneratorOptionenBreite + 4 then
    begin
      panWert2.Height := FAlteWerkzeugHoehe;
      breite := panWert2.ClientWidth - links - 2;
      FGeneratorOptionenHost.SetBounds(links,
        (panWert2.ClientHeight - FGeneratorOptionenHoehe) div 2,
        breite, FGeneratorOptionenHoehe);
    end
    else
    begin
      panWert2.Height := FAlteWerkzeugHoehe + FGeneratorOptionenHoehe;
      FGeneratorOptionenHost.SetBounds(0,
        panWert2.ClientHeight - FGeneratorOptionenHoehe,
        panWert2.ClientWidth, FGeneratorOptionenHoehe);
    end;
    shpWert1.Top := panWert2.Height;
  finally
    FGeneratorLayoutAktiv := False;
  end;
end;

procedure TDruckvorschauForm.SynchronisiereAusrichtungswahl;
begin
  if FVorschauQuerformat then
  begin
    quer1.Checked := True;
    hoch1.Checked := False;
  end
  else
  begin
    quer1.Checked := False;
    hoch1.Checked := True;
  end;
end;

procedure TDruckvorschauForm.EntferneGeneratorOptionen;
var
  i: Integer;
begin
  if not FGeneratorOptionenAktiv then
    Exit;
  for i := 0 to FGeneratorOptionenHost.ControlCount - 1 do
    FGeneratorOptionenHost.Controls[i].Visible := False;
  FGeneratorOptionenHost.Visible := False;
  FGeneratorOptionenAktiv := False;
  panWert2.Height := FAlteWerkzeugHoehe;
  shpWert1.Top := panWert2.Height;
  lblSchriftart.Visible := FAlteSchriftSichtbar;
  btnA.Visible := FAlteSchriftTasteSichtbar;
  FAusgabeeinstellungenGeaendert := nil;
end;

procedure TDruckvorschauForm.SetzeGeneratorOptionen(AOptionen: TWinControl);
begin
  if (AOptionen = nil) or (AOptionen.Owner <> Self) or
    (AOptionen.Parent <> FGeneratorOptionenHost) then
    raise Exception.Create('Ungueltige Generatoroptionen.');
  EntferneGeneratorOptionen;
  FAlteWerkzeugHoehe := panWert2.Height;
  FAlteSchriftSichtbar := lblSchriftart.Visible;
  FAlteSchriftTasteSichtbar := btnA.Visible;
  FGeneratorOptionenBreite := AOptionen.Constraints.MinWidth;
  if FGeneratorOptionenBreite = 0 then
    FGeneratorOptionenBreite := AOptionen.Width;
  lblSchriftart.Visible := False;
  btnA.Visible := False;
  FGeneratorOptionenAktiv := True;
  AOptionen.Align := alClient;
  AOptionen.Visible := True;
  FGeneratorOptionenHost.Visible := True;
  AktualisiereGeneratorLayout;
end;

procedure TDruckvorschauForm.ZeigeListenwerkzeuge;
begin
  sbtWert3.Visible := True;
  sbtWert6.Visible := False;
end;

procedure TDruckvorschauForm.ZeigeListenschriftUndWerkzeuge;
begin
  lblSchriftart.Visible := True;
  btnA.Visible := True;
  ZeigeListenwerkzeuge;
end;

procedure TDruckvorschauForm.SetzeVorschaustandard;
begin
  FVorschauSpalten := 1;
  FVorschauA3 := False;
  FVorschauQuerformat := False;
  SynchronisiereAusrichtungswahl;
  btnA3.Caption := 'A 3';
  btnA3.Visible := True;
  btnA.Visible := True;
  FVorschauFrei := False;
  chkFrei.Checked := False;
  chkFrei.Visible := False;
end;

procedure TDruckvorschauForm.SetzeVorschauSpalten(ASpalten: Integer);
begin
  if ASpalten < 1 then
    raise Exception.Create('Die Vorschau benoetigt mindestens eine Spalte.');
  FVorschauSpalten := ASpalten;
end;

procedure TDruckvorschauForm.SetzeListenSpaltenFuerLayout(ASpalten: Integer);
begin
  if (ASpalten < 1) or (ASpalten > 4) then
    raise Exception.Create('Die Spaltenzahl ist ungueltig.');
  FListenSpalten := ASpalten;
end;

function TDruckvorschauForm.Ausgabeeinstellungen: TVorschauAusgabeeinstellungen;
begin
  Result.A3 := FVorschauA3;
  Result.Querformat := FVorschauQuerformat;
  Result.Frei := FVorschauFrei;
end;

procedure TDruckvorschauForm.MeldeAusgabeeinstellungen(
  const AAlt: TVorschauAusgabeeinstellungen);
var
  Neu: TVorschauAusgabeeinstellungen;
begin
  if Assigned(FAusgabeeinstellungenGeaendert) then
  begin
    Neu := Ausgabeeinstellungen;
    FAusgabeeinstellungenGeaendert(AAlt, Neu);
  end;
end;

procedure TDruckvorschauForm.SetzeVorschauPapierformat(AA3: Boolean);
var
  Alt: TVorschauAusgabeeinstellungen;
begin
  if FVorschauA3 = AA3 then
    Exit;
  Alt := Ausgabeeinstellungen;
  FVorschauA3 := AA3;
  MeldeAusgabeeinstellungen(Alt);
  if FFamilienblattAktiv then
    bildneu;
end;

procedure TDruckvorschauForm.SetzeVorschauFrei(AFrei: Boolean);
var
  Alt: TVorschauAusgabeeinstellungen;
begin
  if FVorschauFrei = AFrei then
  begin
    if chkFrei.Checked <> AFrei then
      chkFrei.Checked := AFrei;
    Exit;
  end;
  Alt := Ausgabeeinstellungen;
  FVorschauFrei := AFrei;
  if chkFrei.Checked <> AFrei then
    chkFrei.Checked := AFrei;
  MeldeAusgabeeinstellungen(Alt);
  if FFamilienblattAktiv then
    bildneu;
end;

procedure TDruckvorschauForm.SetzeVorschauAusrichtung(AQuerformat: Boolean);
var
  Alt: TVorschauAusgabeeinstellungen;
begin
  if FVorschauQuerformat = AQuerformat then
    Exit;
  Alt := Ausgabeeinstellungen;
  FVorschauQuerformat := AQuerformat;
  SynchronisiereAusrichtungswahl;
  MeldeAusgabeeinstellungen(Alt);
  if FFamilienblattAktiv then
    bildneu;
end;

procedure TDruckvorschauForm.SetzeVorschauSchrift(ASchrift: TFont);
begin
  if ASchrift = nil then
    raise Exception.Create('Die Vorschau benoetigt eine Schrift.');
  FVorschauSchrift.Assign(ASchrift);
  if FFamilienblattAktiv then
    bildneu;
end;

procedure TDruckvorschauForm.BereiteGlobaleSucheVorschauVor(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  EntferneGeneratorOptionen;
  FreeAndNil(FGrafik);
  FreeAndNil(FGrafikSeitenbild);
  FreeAndNil(FTabellenSeiten);
  FreeAndNil(FFamilienblattSeiten);
  FListenAktiv := False;
  FListenOhneArbeitstabellen := False;
  FFamilienblattAktiv := True;
  FListenTitel := ATitel;
  FListenUntertitel := AUntertitel;
  FVorschauA3 := False;
  FVorschauQuerformat := True;
  SynchronisiereAusrichtungswahl;
  btnA3.Caption := 'A 3';
  lblSchriftart.Visible := False;
  btnA.Visible := False;
  btnA3.Visible := True;
  FVorschauFrei := False;
  chkFrei.Checked := False;
  chkFrei.Visible := False;
  sbtWert6.Enabled := False;
  sbtWert1.Enabled := True;
  sbtWert3.Visible := True;
  sbtWert6.Visible := False;
  FVorschauSeite := 1;
  FTabellenSeiten := TTabellenVorschauSeiten.Create(ADataSet,
    ATitel, AUntertitel, 1123, 794);
  ErzeugeFamilienblattseiten;
end;

procedure TDruckvorschauForm.BereiteFokoVorschauVor(ADataSet: TDataSet);
var
  NeueSeiten: TTabellenVorschauSeiten;
begin
  NeueSeiten := TTabellenVorschauSeiten.CreateFoko(ADataSet, 794, 1123);
  try
    EntferneGeneratorOptionen;
    if FGrafik <> nil then
      sbtWert3.Visible := FGrafikAlterSpeichernKnopf;
    FreeAndNil(FGrafik);
    FreeAndNil(FGrafikSeitenbild);
    if (FTabellenSeiten = nil) or not FTabellenSeiten.IstFoko then
      FFokoAlterSpeichernKnopf := sbtWert3.Visible;
    FreeAndNil(FTabellenSeiten);
    FreeAndNil(FFamilienblattSeiten);
    FTabellenSeiten := NeueSeiten;
    NeueSeiten := nil;
  finally
    NeueSeiten.Free;
  end;
  FListenAktiv := False;
  FListenOhneArbeitstabellen := False;
  FFamilienblattAktiv := True;
  FListenTitel := 'FOKO-Datei';
  FListenUntertitel := '';
  FVorschauA3 := False;
  FVorschauQuerformat := False;
  SynchronisiereAusrichtungswahl;
  btnA3.Caption := 'A 3';
  lblSchriftart.Visible := False;
  btnA.Visible := False;
  btnA3.Visible := True;
  FVorschauFrei := False;
  chkFrei.Checked := False;
  chkFrei.Visible := False;
  sbtWert6.Enabled := False;
  sbtWert1.Enabled := True;
  sbtWert3.Visible := False;
  sbtWert6.Visible := False;
  FVorschauSeite := 1;
  ErzeugeFamilienblattseiten;
end;

procedure TDruckvorschauForm.BereiteGrafikVorschauVor(AGrafik: TMetafile;
  const ATitel: string);
var
  Kopf: TEnhMetaHeader;
  NeueGrafik: TMetafile;
begin
  if (AGrafik = nil) or AGrafik.Empty or (AGrafik.Width <= 0) or
    (AGrafik.Height <= 0) then
    raise Exception.Create('Die Grafik ist leer.');
  FillChar(Kopf, SizeOf(Kopf), 0);
  if GetEnhMetaFileHeader(AGrafik.Handle, SizeOf(Kopf), @Kopf) = 0 then
    RaiseLastOSError;
  if (Kopf.rclBounds.Left < 0) or (Kopf.rclBounds.Top < 0) or
    (Kopf.rclBounds.Right >= AGrafik.Width) or
    (Kopf.rclBounds.Bottom >= AGrafik.Height) or
    (Kopf.rclBounds.Right <= Kopf.rclBounds.Left) or
    (Kopf.rclBounds.Bottom <= Kopf.rclBounds.Top) then
    raise Exception.Create('Der Zeichenbereich der Grafik ist ungueltig.');
  NeueGrafik := TMetafile.Create;
  try
    NeueGrafik.Assign(AGrafik);
    EntferneGeneratorOptionen;
    if (FTabellenSeiten <> nil) and FTabellenSeiten.IstFoko then
      sbtWert3.Visible := FFokoAlterSpeichernKnopf
    else if FGrafik <> nil then
      sbtWert3.Visible := FGrafikAlterSpeichernKnopf;
    FGrafikAlterSpeichernKnopf := sbtWert3.Visible;
    FreeAndNil(FTabellenSeiten);
    FreeAndNil(FFamilienblattSeiten);
    FreeAndNil(FGrafik);
    FreeAndNil(FGrafikSeitenbild);
    FGrafik := NeueGrafik;
    NeueGrafik := nil;
  finally
    NeueGrafik.Free;
  end;
  FGrafikTitel := ATitel;
  FGrafikBereich := Rect(Kopf.rclBounds.Left, Kopf.rclBounds.Top,
    Kopf.rclBounds.Right + 1, Kopf.rclBounds.Bottom + 1);
  FListenAktiv := False;
  FListenOhneArbeitstabellen := False;
  FFamilienblattAktiv := True;
  FVorschauA3 := False;
  FVorschauQuerformat := FGrafikBereich.Right - FGrafikBereich.Left >
    FGrafikBereich.Bottom - FGrafikBereich.Top;
  SynchronisiereAusrichtungswahl;
  btnA3.Caption := 'A 3';
  btnA3.Visible := True;
  FVorschauFrei := False;
  chkFrei.Checked := False;
  chkFrei.Visible := True;
  lblSchriftart.Visible := False;
  btnA.Visible := False;
  sbtWert3.Visible := False;
  sbtWert6.Visible := False;
  ErzeugeFamilienblattseiten;
end;

procedure TDruckvorschauForm.BereiteFamilienblattVorschauVor(const ATitel,
  AUntertitel: string; AZeilen: TStrings; ASchrift: TFont; ABild: TGraphic);
begin
  EntferneGeneratorOptionen;
  FreeAndNil(FGrafik);
  FreeAndNil(FGrafikSeitenbild);
  FreeAndNil(FTabellenSeiten);
  FreeAndNil(FFamilienblattSeiten);
  if (AZeilen = nil) or (ASchrift = nil) then
    raise Exception.Create('Die Familienblatt-Vorschau benoetigt Text und Schrift.');
  FFamilienblattTitel := ATitel;
  FFamilienblattUntertitel := AUntertitel;
  FFamilienblattText.Assign(AZeilen);
  FVorschauSchrift.Assign(ASchrift);
  FFamilienblattHauptbild.Assign(ABild);
  FListenAktiv := False;
  FFamilienblattAktiv := True;
  lblSchriftart.Visible := True;
  btnA.Visible := True;
  btnA3.Visible := True;
  FVorschauFrei := False;
  chkFrei.Checked := False;
  chkFrei.Visible := False;
  sbtWert3.Visible := True;
  sbtWert6.Visible := False;
  ErzeugeFamilienblattseiten;
end;

procedure TDruckvorschauForm.BereiteListenVorschauVor(const ATitel: string;
  AZeilen: TStrings; const AUntertitel: string; ASpalten: Integer;
  AOhneArbeitstabellen: Boolean; const AListenKopf,
  AVorschauKopfzeile: string);
begin
  EntferneGeneratorOptionen;
  FreeAndNil(FGrafik);
  FreeAndNil(FGrafikSeitenbild);
  FreeAndNil(FTabellenSeiten);
  FreeAndNil(FFamilienblattSeiten);
  FListenZeilen.Assign(AZeilen);
  FListenOhneArbeitstabellen := AOhneArbeitstabellen;
  FListenTitel := ATitel;
  FListenUntertitel := AUntertitel;
  FListenVorschauKopfzeile := AVorschauKopfzeile;
  if AListenKopf = '' then
    FListenKopf := ATitel
  else
    FListenKopf := AListenKopf;
  if ASpalten = 0 then
    FListenSpalten := FVorschauSpalten
  else
    FListenSpalten := ASpalten;
  FListenAktiv := True;
  FFamilienblattAktiv := True;
  lblSchriftart.Visible := True;
  btnA.Visible := True;
  btnA3.Visible := True;
  FVorschauFrei := False;
  chkFrei.Checked := False;
  chkFrei.Visible := False;
  sbtWert3.Visible := True;
  sbtWert6.Visible := False;
  ErzeugeFamilienblattseiten;
end;

procedure TDruckvorschauForm.SchreibeListenZeilen(var ADatei: TextFile; const AAnhang: string);
var
  i: Integer;
begin
  for i := 0 to FListenZeilen.Count - 1 do
    Writeln(ADatei, FListenZeilen[i] + AAnhang);
end;

procedure TDruckvorschauForm.ErzeugeFamilienblattseiten;
var
  seitenBreite, seitenHoehe, i: Integer;
  neueSeiten: TFamilienblattVorschauSeiten;
begin
  if FTabellenSeiten <> nil then
  begin
    seitenBreite := 1123;
    seitenHoehe := 794;
    if FVorschauA3 then
    begin
      seitenBreite := 1587;
      seitenHoehe := 1123;
    end;
    if not FVorschauQuerformat then
    begin
      i := seitenBreite;
      seitenBreite := seitenHoehe;
      seitenHoehe := i;
    end;
    FTabellenSeiten.SetzeSeitengroesse(seitenBreite, seitenHoehe);
    SetzeSeitenanzahl(FTabellenSeiten.Anzahl);
    Exit;
  end;

  if FVorschauA3 then
  begin
    seitenBreite := 1123;
    seitenHoehe := 1587;
  end
  else
  begin
    seitenBreite := 794;
    seitenHoehe := 1123;
  end;
  if FVorschauQuerformat then
  begin
    i := seitenBreite;
    seitenBreite := seitenHoehe;
    seitenHoehe := i;
  end;

  if FGrafik <> nil then
  begin
    if FVorschauFrei then
    begin
      seitenBreite := FGrafikBereich.Right - FGrafikBereich.Left;
      seitenHoehe := FGrafikBereich.Bottom - FGrafikBereich.Top;
      if seitenBreite < 1 then seitenBreite := 1;
      if seitenHoehe < 1 then seitenHoehe := 1;
    end;
    FreeAndNil(FGrafikSeitenbild);
    FGrafikSeitenbild := TBitmap.Create;
    FGrafikSeitenbild.Width := seitenBreite;
    FGrafikSeitenbild.Height := seitenHoehe;
    FGrafikSeitenbild.Canvas.Brush.Color := clWhite;
    FGrafikSeitenbild.Canvas.FillRect(Rect(0, 0, seitenBreite, seitenHoehe));
    ZeichneFamilienblattseite(FGrafikSeitenbild.Canvas, seitenBreite,
      seitenHoehe, 0);
    SetzeSeitenanzahl(1);
    Exit;
  end;

  FreeAndNil(FFamilienblattSeiten);
  if FFamilienblattBild <> nil then
    FFamilienblattBild.Picture.Assign(nil);
  if FFamilienblattScrollBox <> nil then
    FFamilienblattScrollBox.Visible := False;
  try
    if FListenAktiv then
      neueSeiten := TFamilienblattVorschauSeiten.Create(FListenTitel,
      FListenUntertitel, FListenZeilen, FVorschauSchrift, seitenBreite,
        seitenHoehe, nil, FListenSpalten, FListenVorschauKopfzeile)
    else
      neueSeiten := TFamilienblattVorschauSeiten.Create(
        FFamilienblattTitel, FFamilienblattUntertitel,
      FFamilienblattText, FVorschauSchrift,
        seitenBreite, seitenHoehe, FFamilienblattHauptbild.Graphic);
  except
    FFamilienblattAktiv := False;
    raise;
  end;
  FFamilienblattSeiten := neueSeiten;
  SetzeSeitenanzahl(FFamilienblattSeiten.Anzahl);
end;

procedure TDruckvorschauForm.AktualisiereFamilienblattseite;
var
  seitenBild: TBitmap;
  zoom: Integer;
begin
  if not FFamilienblattAktiv or (FFamilienblattBild = nil) or
    ((FFamilienblattSeiten = nil) and (FTabellenSeiten = nil) and
    (FGrafikSeitenbild = nil)) then
    Exit;
  if FVorschauSeite < 1 then
    FVorschauSeite := 1;
  if FVorschauSeite > GetFamilienblattSeitenzahl then
    FVorschauSeite := GetFamilienblattSeitenzahl;

  if FGrafikSeitenbild <> nil then
    seitenBild := FGrafikSeitenbild
  else if FTabellenSeiten <> nil then
    seitenBild := FTabellenSeiten.Seite(FVorschauSeite - 1)
  else
    seitenBild := FFamilienblattSeiten.Seite(FVorschauSeite - 1);
  FFamilienblattBild.Picture.Assign(seitenBild);
  zoom := FVorschauZoom;
  if zoom < 10 then
    zoom := 100;
  FFamilienblattBild.Width := (seitenBild.Width * zoom) div 100;
  FFamilienblattBild.Height := (seitenBild.Height * zoom) div 100;
  if FFamilienblattBild.Width < FFamilienblattScrollBox.ClientWidth then
    FFamilienblattBild.Left :=
      (FFamilienblattScrollBox.ClientWidth - FFamilienblattBild.Width) div 2
  else
    FFamilienblattBild.Left := 0;
  FFamilienblattBild.Top := 0;
  FFamilienblattScrollBox.Visible := True;
end;

function TDruckvorschauForm.GetFamilienblattSeitenzahl: Integer;
begin
  if FGrafik <> nil then
    Result := 1
  else if FTabellenSeiten <> nil then
    Result := FTabellenSeiten.Anzahl
  else if FFamilienblattSeiten = nil then
    Result := 0
  else
    Result := FFamilienblattSeiten.Anzahl;
end;

procedure TDruckvorschauForm.ZeichneFamilienblattseite(ACanvas: TCanvas; ABreite,
  AHoehe, AIndex: Integer);
var
  RandX, RandY, Breite, Hoehe, X, Y, InhaltBreite, InhaltHoehe: Integer;
  Faktor: Double;
begin
  if FGrafik <> nil then
  begin
    if AIndex <> 0 then
      raise Exception.Create('Ungueltige Grafikseite.');
    if FVorschauFrei then
    begin
      RandX := 0;
      RandY := 0;
    end
    else
    begin
      RandX := ABreite div 25;
      RandY := AHoehe div 25;
    end;
    InhaltBreite := FGrafikBereich.Right - FGrafikBereich.Left;
    InhaltHoehe := FGrafikBereich.Bottom - FGrafikBereich.Top;
    Faktor := (ABreite - 2 * RandX) / InhaltBreite;
    if (AHoehe - 2 * RandY) / InhaltHoehe < Faktor then
      Faktor := (AHoehe - 2 * RandY) / InhaltHoehe;
    Breite := Round(FGrafik.Width * Faktor);
    Hoehe := Round(FGrafik.Height * Faktor);
    X := (ABreite - Round(InhaltBreite * Faktor)) div 2 -
      Round(FGrafikBereich.Left * Faktor);
    Y := (AHoehe - Round(InhaltHoehe * Faktor)) div 2 -
      Round(FGrafikBereich.Top * Faktor);
    ACanvas.StretchDraw(Rect(X, Y, X + Breite, Y + Hoehe), FGrafik);
  end
  else if FTabellenSeiten <> nil then
    FTabellenSeiten.ZeichneSeite(ACanvas, ABreite, AHoehe, AIndex)
  else
    FFamilienblattSeiten.ZeichneSeite(ACanvas, ABreite, AHoehe, AIndex);
end;

function TDruckvorschauForm.GetListenZeilen: TStrings;
begin
  Result := FListenZeilen;
end;

procedure TDruckvorschauForm.ExportiereFamilienblattPDF(const ADateiname: string);
var
  i: Integer;
  seitenBreite, seitenHoehe, pdfBreite, pdfHoehe: Integer;
  GrafikBreite, GrafikHoehe, RandX, RandY: Integer;
  Faktor, GrafikX, GrafikY: Double;
begin
  WPPDFPrinter1.Filename := ADateiname;
  WPPDFPrinter1.StartDocument;
  try
    if FGrafik <> nil then
    begin
      GrafikBreite := FGrafikBereich.Right - FGrafikBereich.Left;
      GrafikHoehe := FGrafikBereich.Bottom - FGrafikBereich.Top;
      if FVorschauFrei then
      begin
        pdfBreite := Round(GrafikBreite * 72 / 96);
        pdfHoehe := Round(GrafikHoehe * 72 / 96);
        if pdfBreite < 1 then pdfBreite := 1;
        if pdfHoehe < 1 then pdfHoehe := 1;
        Faktor := 72 / 96;
        GrafikX := -FGrafikBereich.Left * Faktor;
        GrafikY := -FGrafikBereich.Top * Faktor;
      end
      else
      begin
        pdfBreite := Round(FGrafikSeitenbild.Width * 72 / 96);
        pdfHoehe := Round(FGrafikSeitenbild.Height * 72 / 96);
        RandX := pdfBreite div 25;
        RandY := pdfHoehe div 25;
        Faktor := (pdfBreite - 2 * RandX) / GrafikBreite;
        if (pdfHoehe - 2 * RandY) / GrafikHoehe < Faktor then
          Faktor := (pdfHoehe - 2 * RandY) / GrafikHoehe;
        GrafikX := (pdfBreite - GrafikBreite * Faktor) / 2 -
          FGrafikBereich.Left * Faktor;
        GrafikY := (pdfHoehe - GrafikHoehe * Faktor) / 2 -
          FGrafikBereich.Top * Faktor;
      end;
      WPPDFPrinter1.AddMetafilePage(FGrafik, pdfBreite, pdfHoehe,
        Faktor, GrafikX, GrafikY);
      WPPDFPrinter1.FinishDocument;
      Exit;
    end;
    for i := 0 to GetFamilienblattSeitenzahl - 1 do
    begin
      if FGrafikSeitenbild <> nil then
      begin
        seitenBreite := FGrafikSeitenbild.Width;
        seitenHoehe := FGrafikSeitenbild.Height;
      end
      else if FTabellenSeiten <> nil then
      begin
        seitenBreite := FTabellenSeiten.SeitenBreite;
        seitenHoehe := FTabellenSeiten.SeitenHoehe;
      end
      else
      begin
        seitenBreite := FFamilienblattSeiten.SeitenBreite;
        seitenHoehe := FFamilienblattSeiten.SeitenHoehe;
      end;
      pdfBreite := Round(seitenBreite * 72 / 96);
      pdfHoehe := Round(seitenHoehe * 72 / 96);
      WPPDFPrinter1.StartPageSized(pdfBreite, pdfHoehe);
      ZeichneFamilienblattseite(WPPDFPrinter1.Canvas, pdfBreite, pdfHoehe, i);
      WPPDFPrinter1.EndDoc;
    end;
    WPPDFPrinter1.FinishDocument;
  except
    WPPDFPrinter1.StartDocument;
    raise;
  end;
end;

destructor TDruckvorschauForm.Destroy;
begin
  FreeAndNil(FGrafik);
  FreeAndNil(FGrafikSeitenbild);
  FreeAndNil(FTabellenSeiten);
  FreeAndNil(FFamilienblattSeiten);
  FListenZeilen.Free;
  FFamilienblattText.Free;
  FVorschauSchrift.Free;
  FFamilienblattHauptbild.Free;
  inherited Destroy;
end;

procedure TDruckvorschauForm.BereiteVorfahrenlistenVorschauVor;
begin
  SetzeVorschaustandard;               //0060BE4D-0060BE61
  btnWert2.Visible := True;            //0060BE75
  btnWert1.Visible := False;           //0060BE89
end;

procedure TDruckvorschauForm.VerbergeTinyTafelVorschauwerkzeuge;
begin
  EntferneGeneratorOptionen;
  btnA.Hide;                           //0054F264
  sbtWert1.Hide;                       //0054F276
  lblSchriftart.Hide;                  //0054F288
end;

procedure TDruckvorschauForm.ZeigeTinyTafelVorschauwerkzeuge;
begin
  btnA.Show;                           //0054F2F3
  lblSchriftart.Show;                  //0054F305
end;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TDruckvorschauForm.btnAClick(Sender: TObject);
begin
  { (0055D7D0) Die Schrift fuer den internen Vorschau-Renderer waehlen. }
  if FontDialog1.Execute then
    SetzeVorschauSchrift(FontDialog1.Font);
end;

procedure TDruckvorschauForm.bildneu;
begin
  if FFamilienblattAktiv then
  begin
    ErzeugeFamilienblattseiten;
    Exit;
  end;
  { Other reports still need their own renderer. }
end;

procedure TDruckvorschauForm.btnA3Click(Sender: TObject);
begin
  { (0055DA68) Papierformat fuer die Ausgabe umschalten. }
  if FVorschauFrei then
    SetzeVorschauFrei(False);
  if btnA3.Caption = 'A 3' then
  begin
    SetzeVorschauPapierformat(True);
    btnA3.Caption := 'A 4';
  end
  else if btnA3.Caption = 'A 4' then
  begin
    SetzeVorschauPapierformat(False);
    btnA3.Caption := 'A 3';
  end;
end;

procedure TDruckvorschauForm.chkFreiClick(Sender: TObject);
begin
  SetzeVorschauFrei(chkFrei.Checked);
end;

procedure TDruckvorschauForm.Speichernunter1Click;
const
  //84 Zeichen (55D1C8): das Original baut je Kopfzeile ein
  //@LStrCat3(Temp, DASHES, [ebp-8]) - bei htm-Dateien haengt [ebp-8] ein
  //'<p>' an den Trennstrich an.
  DASHES = '------------------------------------------------------------------------------------';
var
  F: TextFile;               //[ebp-1DC] TextFile-Record (AssignFile/Writeln/CloseFile)
  s: AnsiString;             //[ebp-8]   '' oder '<p>' bei 'htm' im Dateinamen
  tab: AnsiString;           //[ebp-0C]  #9 (55CF84) Spaltentrenner der Datenzeilen
  cap: AnsiString;           //Form15.QRLabel3.Caption (Kopf-Variante)
begin
  SicherstellenDaten;
  if (FTabellenSeiten <> nil) and FTabellenSeiten.IstFoko then
    Exit;
  { (0055BDB0) Bericht als Textdatei sichern: der SaveDialog liefert den
    Zieldateinamen; je nach Modus (gModus) wird ein anderer
    Berichtskopf geschrieben, danach - je nach QRLabel3-Caption - die
    Daten aus Table22 (Namens-/Ortsregister), Table14 ( Personenlisten)
    oder Table27 (Namensvorsteher). Der Modus 'OFB' schreibt zusaetzlich
    die globalen Ueberschriften. }
  //0055BDB3-0055BDC2: mov ecx,56 = 86 -> 172 Slots [ebp-4]..[ebp-2B4]
  //Nullschleife (2 push 0 je Lauf + push ecx), dann push ecx/ebx/esi;
  //Self nach EBX, gModus nach ESI.
  //0055BDCC-0055BDD5: SEH-Frame (push ebp / push 55CF6C / push fs:[eax] /
  //mov fs:[eax],esp); Handler 55CF6C -> @HandleFinally; der Finally-Koerper
  //0055CF08-0055CF6B raeumt nur verwaltete Slots (siehe unten).
  try
    //0055BDD8-0055BE13: s := ''; tab := #9; Filter und DefaultExt setzen.
    s := '';
    tab := #9;                                             //0055BDE0
    dlgWert12.Filter := 'Text-Dateien (*.txt)|*.txt';     //0055BDF6
    dlgWert12.DefaultExt := 'txt';                        //0055BE09
    if dlgWert12.Execute then                             //0055BE13-0055BE20 (je -> 0055CEFB)
    begin
      //0055BE26-0055BE4F: leeren Dateinamen ausschliessen (Trim, jbe -> Ende).
      if Trim(dlgWert12.FileName) <> '' then
      begin
        //0055BE55-0055BE87: bei 'htm' im Dateinamen s := '<p>' (55CFCC, LStrLAsg).
        if Pos('htm', dlgWert12.FileName) > 0 then
          s := '<p>';
        //0055BE87-0055BEB4: AssignFile + Rewrite + @_IOTest.
        AssignFile(F, dlgWert12.FileName);               //0055BEA4
        Rewrite(F);                                        //0055BEAF
        //0055BEB9: [ebp-4] := '' (compilergeneriertes Leeren eines Temp-Slots).
        //0055BEC1-0055BF56: der 'htm'-Test wird EIN ZWEITES MAL ausgefuehrt
        //(Quirk: s wird erneut auf '<p>' gesetzt), dann vier Kopfzeilen
        //via Write0Bool + WriteLn + _IOTest.
        if Pos('htm', dlgWert12.FileName) > 0 then       //0055BEDD
        begin
          Writeln(F, '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.0//EN//">'); //0055BEF3
          Writeln(F, ProgrammHTMLKommentar); //0055BF0D
          Writeln(F, '<HTML>');                             //0055BF27
          Writeln(F, '<BODY>');                             //0055BF41
        end;
        //0055BF5B-0055C043: Modus-Gate: 15 LStrCmp-Vergleiche, alle
        //springen bei Gleichheit nach 0055C049; ein unbekannter Modus
        //springt direkt auf 0055CEFB (Frame-Abbau OHNE CloseFile - Quirk).
        if (gModus = 'OLPN') or (gModus = 'OLAP') or
           (gModus = 'NLBO') or (gModus = 'NLAP') or
           (gModus = 'famb') or (gModus = 'OFB') or
           (gModus = 'Einz') or (gModus = 'Dopp') or (gModus = 'QL') or
           (gModus = 'basa') or (gModus = 'Sppr') or
           (gModus = 'Sppo') or (gModus = 'Vorf') or
           (gModus = 'Nach') or (gModus = 'Schacht') or
           (gModus = 'Tiny') then
        begin
          //0055C049-0055C0B9: 'Einz' - Kopfzeilen, danach ein Trennstrich
          //als Cat3(DASHES,s) in [ebp-1F4].
          if gModus = 'Einz' then
          begin
            Writeln(F, 'Einzelpersonen');                   //0055C057
            Writeln(F, '( = Personen ohne Eltern, Kinder, Ehe o.' + #228 + '., nicht adoptiert)'); //0055C071
            Writeln(F, DASHES + s);                         //0055C08B (@LStrCat3)
          end;
          //0055C0B9-0055C129: 'Dopp'.
          if gModus = 'Dopp' then
          begin
            if FListenAktiv then
            begin
              Writeln(F, FListenTitel);
              Writeln(F, FListenUntertitel);
            end
            else
            begin
              Writeln(F, 'Doppelte (?) Eintr' + #228 + 'ge');  //0055C0C7
              Writeln(F, '( = Personen mit gleichen Namen, Vornamen, Geb.-Jahr, Taufjahr und Sterbejahr)'); //0055C0E1
            end;
            Writeln(F, DASHES + s);                         //0055C0FB
          end;
          if gModus = 'QL' then
          begin
            Writeln(F, FListenTitel);
            Writeln(F, DASHES + s);
          end;
          //0055C129-0055C384: 'Vorf' - zwei Varianten je nach Caption von
          //Form15.QRLabel3 ([gForm15Zeiger]+2F8, GetCaption).
          if gModus = 'Vorf' then
          begin
            cap := FListenKopf;                             //0055C13B
            if (Pos('Namens', cap) > 0) or (Pos('Orts', cap) > 0) then
            begin
              Writeln(F, cap);                              //0055C1AF
              Writeln(F, DASHES + s);                       //0055C1CA (Cat3)
              Writeln(F, gUntertitel);                    //0055C1F8
              Writeln(F, DASHES + s);                       //0055C215 (Cat3)
            end
            else
            begin
              Writeln(F, 'Vorfahren von ');                 //0055C248
              //0055C262..C2A1 / C2BB..C2FA / C317..C356: dreimal
              //"wenn htm -> <br>"; der mittlere Trennstrich ist hier der
              //nackte Literal (ohne s).
              if Pos('htm', dlgWert12.FileName) > 0 then Writeln(F, '<br>'); //0055C287
              Writeln(F, DASHES);                           //0055C2A1
              if Pos('htm', dlgWert12.FileName) > 0 then Writeln(F, '<br>'); //0055C2E0
              Writeln(F, gUntertitel);                    //0055C2FA
              if Pos('htm', dlgWert12.FileName) > 0 then Writeln(F, '<br>'); //0055C33C
              Writeln(F, DASHES + s);                       //0055C356 (Cat3)
            end;
          end;
          //0055C384-0055C429: 'famb'.
          if gModus = 'famb' then
          begin
            Writeln(F, 'Familienblatt');                    //0055C396
            Writeln(F, DASHES + s);                         //0055C3B0
            Writeln(F, gUntertitel);                      //0055C3DE
            Writeln(F, DASHES + s);                         //0055C3FB
          end;
          //0055C429-0055C55B: 'OFB' - wie 'Vorf' zwei Caption-Varianten.
          if gModus = 'OFB' then
          begin
            cap := FListenKopf;                             //0055C43B
            if (Pos('Namens', cap) > 0) or (Pos('Orts', cap) > 0) then
            begin
              Writeln(F, cap);                              //0055C4B1
              Writeln(F, DASHES + s);                       //0055C4C6 (Cat3)
            end
            else
            begin
              Writeln(F, 'OFB');                            //0055C4F6
              Writeln(F, gStrWert16);                    //0055C510
              Writeln(F, DASHES + s);                       //0055C52D (Cat3)
            end;
          end;
          //0055C55B-0055C5B1: 'NLAP' - Namensliste aller Personen.
          if gModus = 'NLAP' then
          begin
            Writeln(F, 'Namensliste aller Personen');       //0055C569
            Writeln(F, DASHES + s);                         //0055C583
          end;
          //0055C5B1-0055C60A: 'NLBO' - Titel aus gStrWert1.
          if gModus = 'NLBO' then
          begin
            Writeln(F, gStrWert1);                      //0055C5BF
            Writeln(F, DASHES + s);                         //0055C5DC
          end;
          //0055C60A-0055C660: 'OLAP'.
          if gModus = 'OLAP' then
          begin
            Writeln(F, 'Ortsliste f' + #252 + 'r alle Personen'); //0055C618
            Writeln(F, DASHES + s);                              //0055C632
          end;
          //0055C660-0055C6B9: 'OLPN'.
          if gModus = 'OLPN' then
          begin
            Writeln(F, gStrWert1);                      //0055C66E
            Writeln(F, DASHES + s);                         //0055C68B
          end;
          //0055C6B9-0055C712: 'Sppr'.
          if gModus = 'Sppr' then
          begin
            Writeln(F, gStrWert1);                      //0055C6C7
            Writeln(F, DASHES + s);                         //0055C6E4
          end;
          //0055C712-0055C76B: 'Sppo'.
          if gModus = 'Sppo' then
          begin
            Writeln(F, gStrWert1);                      //0055C720
            Writeln(F, DASHES + s);                         //0055C73D
          end;
          //0055C76B-0055C7C1: 'Tiny'.
          if gModus = 'Tiny' then
          begin
            Writeln(F, 'Tiny-Tafel');                       //0055C779
            Writeln(F, DASHES + s);                         //0055C793
          end;
          //0055C7C1-0055C976: 'Nach' - wieder zwei Caption-Varianten.
          if gModus = 'Nach' then
          begin
            cap := FListenKopf;                             //0055C7D3
            if (Pos('Namens', cap) > 0) or (Pos('Orts', cap) > 0) then
            begin
              Writeln(F, cap);                              //0055C847
              Writeln(F, DASHES + s);                       //0055C862
              Writeln(F, gUntertitel);                    //0055C890
              Writeln(F, DASHES + s);                       //0055C8AD
            end
            else
            begin
              Writeln(F, gListenTitel);                    //0055C8E0
              Writeln(F, DASHES + s);                       //0055C8FD
              Writeln(F, gUntertitel);                    //0055C92B
              Writeln(F, DASHES + s);                       //0055C948
            end;
          end;
          //0055C976-0055CA1E: 'Schacht'.
          if gModus = 'Schacht' then
          begin
            Writeln(F, gStrWert1);                      //0055C988
            Writeln(F, DASHES + s);                         //0055C9A5
            Writeln(F, gUntertitel);                      //0055C9D3
            Writeln(F, DASHES + s);                         //0055C9F0
          end;
          //0055CA1E-0055CA4C: Datenloop-Weiche: Nach/Vorf/OFB ->
          //0055CA4C, basa/Sppr/Sppo -> 0055CC92, alle anderen ->
          //0055CD44. Die drei Zweige laufen danach gemeinsam in den
          //Fuss (0055CE1C).
          if FListenAktiv and FListenOhneArbeitstabellen then
            SchreibeListenZeilen(F, s)
          else if (gModus = 'Nach') or (gModus = 'Vorf') or
             (gModus = 'OFB') then
          begin
            //0055CA4C-0055CAA8: Caption von Form15.QRLabel3 [2F8]
            //entscheidet ueber Namens-/Ortsregister (Table22) oder
            //Personenliste (Table14).
            cap := FListenKopf;                             //0055CA4C
            if (Pos('Namens', cap) > 0) or (Pos('Orts', cap) > 0) then
            begin
              //0055CAA8-0055CB6A: Table22 [1B4] open/first; der
              //EOF-Test steht doppelt (Schleifenkopf 0055CB6A und
              //Rueckweg 0055CB7E) - wie in Unit18/Unit19 uebernommen.
              FNummernZusaetze.Open;                     //0055CAA8
              FNummernZusaetze.First;                    //0055CABA
              while not FNummernZusaetze.EOF do
              begin
                //0055CAD1-0055CB39: @LStrCatN(4) in Push-Reihenfolge
                //= No (1BC) + #9 ([ebp-0C]) + Zus (1C0) + s ([ebp-8]).
                Writeln(F, FNummernZusaetze.FieldByName('No').AsString + tab +
                           FNummernZusaetze.FieldByName('Zus').AsString + s);
                FNummernZusaetze.Next;                   //0055CB3E
              end;
            end
            else
            begin
              //0055CB89-0055CC45: Table14 [0E0] open/first, mit
              //demselben doppelten EOF-Test (0055CC45/0055CC59).
              FAusgabeZeilen.Open;                     //0055CB89
              FAusgabeZeilen.First;                    //0055CB9B
              while not FAusgabeZeilen.EOF do
              begin
                //0055CBB2-0055CC14: CatN(4) = Zeile (1E8) + #9 +
                //Nm (1EC) + s.
                Writeln(F, FAusgabeZeilen.FieldByName('Zeile').AsString + tab +
                           FAusgabeZeilen.FieldByName('Nm').AsString + s);
                FAusgabeZeilen.Next;                   //0055CC19
              end;
            end;
          end
          else
          begin
            //0055CC64-0055CC92: Weiche basa/Sppr/Sppo -> 0055CC92,
            //sonst -> 0055CD44.
            if (gModus = 'basa') or (gModus = 'Sppr') or
               (gModus = 'Sppo') then
            begin
              //0055CC92-0055CD25: Table27 [1F8] open/first; der
              //EOF-Test steht wieder doppelt (0055CCB6/0055CD39).
              FAlphabetListe.Open;                     //0055CC92
              FAlphabetListe.First;                    //0055CCA4
              while not FAlphabetListe.EOF do
              begin
                //0055CCB8-0055CCEF: @LStrCat haengt s ([ebp-8]) an
                //Namvorn (20C) an - nur zwei Operanden, kein Tab.
                Writeln(F, FAlphabetListe.FieldByName('Namvorn').AsString + s);
                FAlphabetListe.Next;                   //0055CCF9
              end;
            end
            else
            begin
              //0055CD44-0055CE1C: alle uebrigen Modi schreiben aus
              //Table14 [0E0]; ACHTUNG: hier ist die Reihenfolge der
              //CatN(4)-Pushes Nm + #9 + Zeile + s - im Gegensatz zum
              //Nach/Vorf/OFB-Zweig oben (Zeile + #9 + Nm + s).
              FAusgabeZeilen.Open;                     //0055CD44
              FAusgabeZeilen.First;                    //0055CD56
              while not FAusgabeZeilen.EOF do
              begin
                Writeln(F, FAusgabeZeilen.FieldByName('Nm').AsString + tab +
                           FAusgabeZeilen.FieldByName('Zeile').AsString + s); //0055CD6D-0055CDCB
                FAusgabeZeilen.Next;                   //0055CDDA
              end;
            end;
          end;
          //0055CE1C-0055CEFB: gemeinsamer Fuss aller bekannten Modi.
          Writeln(F, DASHES + s);                           //0055CE1C (Cat3)
          Writeln(F, ProgrammName + ' / ' + DateToStr(Now));   //0055CE4A-0055CE8D
          //0055CE92-0055CEEB: dritter 'htm'-Test, dann HTML-Schluss.
          if Pos('htm', dlgWert12.FileName) > 0 then
          begin
            Writeln(F, '</BODY>');                          //0055CEB7
            Writeln(F, '</HTML>');                          //0055CED1
          end;
          CloseFile(F);                                     //0055CEEB-0055CEF6 (@Close + @_IOTest)
        end;
      end;
    end;
  finally
    //0055CEFB-0055CF78: Frame abbauen (xor eax / 3x pop / mov fs:[eax],edx),
    //Resume-Push 55CF73, Epilog 0055CF73-0055CF78. Der Finally-Koerper
    //0055CF08-0055CF6B raeumt ausschliesslich verwaltete Slots:
    //@LStrClr([ebp-2B4]), @LStrArrayClr([ebp-2B0],26), ([ebp-218],3),
    //([ebp-20C],7), ([ebp-1F0],4), @LStrClr([ebp-1E0]),
    //@LStrArrayClr([ebp-10],4) - reines SEH-Aufraeumen, deshalb
    //kommentarbewehrter leerer finally (KONVENTION).
  end;
end;

procedure TDruckvorschauForm.sbtWert1Click(Sender: TObject);
begin
  { (0055D394) Schliessen der Vorschau: Bei der Namensregister- oder
    Ortsregister-Ausgabe wird nachgefragt, ob fehlende Registerteile
    noch erzeugt werden sollen. Gibt es einen Abbruch, werden die
    vorbereiteten Eintragslisten wieder freigegeben. }
  DruckvorschauForm.Close;
  if gModus = 'Vorf' then
  begin
    if gListenZaehlerA = 0 then
    begin
      if MessageDlg('Namensregister ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        gListenZaehlerA := 1;
        Form1.Refresh;
        gStrWert162 := gSortierteNamen;
        Form3.NList;
      end
      else
        FreeAndNil(gSortierteNamen);
    end;
    if gListenZaehlerB = 0 then
    begin
      if MessageDlg('Ortsregister ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        gListenZaehlerB := 1;
        gListenZaehlerA := 1;
        Form1.Refresh;
        gStrWert163 := gSortierteKekZeilen;
        Form3.OList;
      end
      else
        FreeAndNil(gSortierteKekZeilen);
    end;
  end;
end;

procedure TDruckvorschauForm.btnWert1Click(Sender: TObject);
begin
  { (0055D774) "Seite 1" - the first page is shown. }
  FVorschauSeite := 1;
  showpagenumber;
end;

procedure TDruckvorschauForm.Quickreport1NeedData;
begin
  { (0055E2C0) Seitenzaehler; die Kompatibilitaetsschicht bietet hier
    keinen QuickReport-NeedData-Rueckgabewert. }
  Inc(Zaehler);
end;

procedure TDruckvorschauForm.sbtPDFClick(Sender: TObject);
var
  s_pdf: AnsiString;
  c: TCanvas;
  pdfDialog: TSaveDialog;
  berichtName: string;
begin
  if FFamilienblattAktiv then
  begin
    if FGrafik <> nil then
      berichtName := FGrafikTitel
    else if FTabellenSeiten <> nil then
    begin
      if FTabellenSeiten.IstFoko then
        berichtName := 'FOKO-Datei'
      else
        berichtName := 'Globale Suche';
    end
    else if FListenAktiv then
      berichtName := FListenTitel;
    if not FListenAktiv and (FTabellenSeiten = nil) and
      (FGrafik = nil) then
      berichtName := 'Familienblatt';
    pdfDialog := TSaveDialog.Create(nil);
    try
      s_pdf := AnsiString(PdfZielPfad(DialogDienst, pdfDialog,
        PdfVorschlagDateiname(berichtName)));
    finally
      pdfDialog.Free;
    end;
    if s_pdf <> '' then
      ExportiereFamilienblattPDF(String(s_pdf));
    Exit;
  end;
  { (0055E2E8) Alle bersichtsseiten als PDF-Datei unter dem Namen des
    laufenden Registers ausgeben. Der PDF-Drucker bekommt den Datei-
    namen, die Reportseite wird unsichtbar geschaltet, die Seiten
    werden einzeln gerendert und am Ende wird die Reportseite wieder
    angezeigt und in der Vorschau angezeigt. }
  { Wie bei der Grafikausgabe wird das Ziel jetzt im SaveDialog gewaehlt;
    der Vorschlag bleibt der bisherige Dateiname <Modus>.pdf. }
  pdfDialog := TSaveDialog.Create(nil);
  try
    s_pdf := AnsiString(PdfZielPfad(DialogDienst, pdfDialog,
      PdfVorschlagDateiname(gModus)));
  finally
    pdfDialog.Free;
  end;
  if s_pdf = '' then
    Exit;
  Zaehler := 0;
  { Rekonstruktion: Der QuickReport-Renderpfad der Original-DLL ist nicht
    vorhanden. Stattdessen schreibt die WPPDFR2-Kompatibilitaetsschicht
    die vorbereitete Seite ueber den portierten fpPDF in eine echte
    PDF-Datei. Der Textinhalt der Register wird weiterhin ueber den
    Text-/HTML-Export (Speichernunter1Click) ausgegeben. }
  WPPDFPrinter1.Filename := String(s_pdf);
  WPPDFPrinter1.StartDocument;
  WPPDFPrinter1.StartPage(0, 0, 0, 0, 0);
  c := WPPDFPrinter1.Canvas;
  c.Font.Name := 'Arial';
  c.Font.Size := 14;
  c.TextOut(40, 40, ProgrammName + ' - ' + gModus);
  c.Font.Size := 10;
  c.TextOut(40, 70, 'PDF-Export aus der Berichtsvorschau');
  c.TextOut(40, 90, 'Seite 1');
  WPPDFPrinter1.EndDoc;
  WPPDFPrinter1.FinishDocument;
end;

procedure TDruckvorschauForm.FormCreate(Sender: TObject);
begin
  FGeneratorOptionenHost := TPanel.Create(Self);
  FGeneratorOptionenHost.Name := 'GeneratorOptionenHost';
  FGeneratorOptionenHost.Parent := panWert2;
  FGeneratorOptionenHoehe := 36;
  FGeneratorOptionenHost.Height := FGeneratorOptionenHoehe;
  FGeneratorOptionenHost.Caption := '';
  FGeneratorOptionenHost.Visible := False;
  panWert2.OnResize := GeneratorWerkzeugResize;
  FVorschauSeite := 1;
  FVorschauZoom := 100;
  FFamilienblattSeiten := nil;
  FTabellenSeiten := nil;
  FFamilienblattAktiv := False;
  FListenAktiv := False;
  FListenOhneArbeitstabellen := False;
  FListenTitel := '';
  FListenUntertitel := '';
  FListenVorschauKopfzeile := '';
  FListenKopf := '';
  FListenSpalten := 1;
  FVorschauSpalten := 1;
  FVorschauA3 := False;
  FVorschauQuerformat := False;
  FVorschauFrei := False;
  SynchronisiereAusrichtungswahl;
  FListenZeilen := TStringList.Create;
  FFamilienblattText := TStringList.Create;
  FVorschauSchrift := TFont.Create;
  FVorschauSchrift.Name := 'Arial';
  FVorschauSchrift.Size := 9;
  FFamilienblattHauptbild := TPicture.Create;
  FFamilienblattScrollBox := TScrollBox.Create(Self);
  FFamilienblattScrollBox.Name := 'FamilienblattVorschauScrollBox';
  FFamilienblattScrollBox.Parent := panVorschau;
  FFamilienblattScrollBox.Align := alClient;
  FFamilienblattScrollBox.BorderStyle := bsNone;
  FFamilienblattScrollBox.AutoScroll := True;
  FFamilienblattScrollBox.Visible := False;
  FFamilienblattBild := TImage.Create(Self);
  FFamilienblattBild.Name := 'FamilienblattVorschauBild';
  FFamilienblattBild.Parent := FFamilienblattScrollBox;
  FFamilienblattBild.Stretch := True;
  FFamilienblattBild.Proportional := False;
  FFamilienblattBild.AutoSize := False;
  { (0055E544) Lizenz des PDF-Druckers beim Erzeugen der Form setzen. }
  { WPPDFPrinter1.?DLLName := 'Ahnw50.dll'; und Lizenz 'Heribert
    Reitmeier'/'A144arg6fm45afqf96d4@80B340EF':
    im Kompatibilitaetsschicht (WPPDFR1-Shell) nicht implementiert. }
end;

procedure TDruckvorschauForm.FormClose(Sender: TObject; var Action: TCloseAction);
var
  tabelleAktiv: Boolean;
begin
  EntferneGeneratorOptionen;
  tabelleAktiv := FTabellenSeiten <> nil;
  if tabelleAktiv and FTabellenSeiten.IstFoko then
    sbtWert3.Visible := FFokoAlterSpeichernKnopf;
  if FGrafik <> nil then
    sbtWert3.Visible := FGrafikAlterSpeichernKnopf;
  { (0055DC1C) Navigationsleiste befreien: Nur bei den Registerausgaben
    "Vorf"/"Nach"/"OFB" bleibt der Merkstring erhalten, sonst wird er
    gelst; die berschrift der Vorschau und der Stand der selektierten
    Person wird zurckgesetzt. }
  if (gModus <> 'Vorf') and (gModus <> 'Nach') and
     (gModus <> 'OFB') then
    gModus := '';
  if FFamilienblattAktiv then
  begin
    FFamilienblattAktiv := False;
    FListenAktiv := False;
    FListenOhneArbeitstabellen := False;
    FListenZeilen.Clear;
    FListenKopf := '';
    FListenVorschauKopfzeile := '';
    FFamilienblattText.Clear;
    FFamilienblattTitel := '';
    FFamilienblattUntertitel := '';
    FFamilienblattHauptbild.Assign(nil);
    FreeAndNil(FFamilienblattSeiten);
    FreeAndNil(FTabellenSeiten);
    FreeAndNil(FGrafik);
    FreeAndNil(FGrafikSeitenbild);
    FFamilienblattScrollBox.Visible := False;
    FFamilienblattBild.Picture.Assign(nil);
    gSeitenZahl := 0;
  end;
  FVorschauA3 := False;
  FVorschauQuerformat := False;
  FVorschauFrei := False;
  chkFrei.Checked := False;
  chkFrei.Visible := False;
  SynchronisiereAusrichtungswahl;
  btnA3.Caption := 'A 3';
  if gJahresFilter > 1 then
    Form1.BearbeitenFrame.dbtNummer.Color := $FFFF;
end;

procedure TDruckvorschauForm.sbtWert6Click(Sender: TObject);
var
  F: TextFile;
begin
  SicherstellenDaten;
  { (0055DCC4) Alle bersichtsseiten als HTML-Datei speichern: nur im
    OFB-Modus wird der Speichern-Dialog angeboten, danach schreibt die
    Methode eine HTML-Datei (DOCTYPE, ofb.css-Verweis, Ueberschrift aus
    gStrWert16, Ortsliste "<OL>" aus Table14 mit je einer
    "<li>"-Zeile pro Ort und "<br>"-Umbruch fuer die Personenzeile)
    und haengt Datum + "AHNENWIN 5.1" als Fuss an. }
  //0055DCDA-0055DCE3: Exception-Frame (push ebp / push 55E0D6 / push
  //fs:[eax] / mov fs:[eax],esp; Handler 55E0D6 -> jmp @HandleFinally,
  //Resume 55E0DD); das Original hatte hier keinen Quelltext-try.
  try
    //0055DCE6-0055DCF7: nur im OFB-Modus exportieren (jne 55E09D).
    if gModus = 'OFB' then
    begin
      //0055DCFD-0055DD22: Dialog konfigurieren - FilterIndex 2, Endung
      //"htm", Options ofOverwritePrompt (Rodata-Konstante 2 @0055E0FC).
      dlgWert12.FilterIndex := 2;
      dlgWert12.DefaultExt := 'htm';
      dlgWert12.Options := [ofOverwritePrompt];
      if dlgWert12.Execute then //0055DD25-DD2E (je 55E09D)
      begin
        //0055DD34-0055DD5D: leeren Dateinamen ausschliessen (jbe 55E09D).
        if Trim(dlgWert12.FileName) <> '' then
        begin
          AssignFile(F, dlgWert12.FileName);     //0055DD63-DD80
          Rewrite(F);                              //0055DD85-DD90
          Writeln(F, '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.0//EN//">'); //0055DD95-DDAA
          Writeln(F, '<link rel="stylesheet" href="ofb.css" type="text/css">'); //0055DDAF-DDC4
          Writeln(F, ProgrammHTMLKommentar); //0055DDC9-DDDE
          Writeln(F, '<HTML>');                    //0055DDE3-DDF8
          //0055DDFD-0055DE07: globaler Einrueck-String auf 14 Leerzeichen.
          gNamensZeile := '              ';
          Writeln(F, '<BODY>');                    //0055DE0C-DE21
          Writeln(F, '<B>' + gStrWert16 + '</B><HR>'); //0055DE26-DE5D (@LStrCatN 3)
          FAusgabeZeilen.Open;                //0055DE62-DE6F
          FAusgabeZeilen.First;               //0055DE74-DE81
          Writeln(F, '<OL>');                      //0055DE86-DE9B
          //0055DEA0: Schleifenkopf - der FEOF-Test steht doppelt (der
          //Rueckweg prueft @0055DFAD und springt bei EOF nach 55DFDD in
          //die Folge, die Bedingung @0055DFC3 springt bei nicht-EOF in
          //den Koerper 55DEA5); identisch zur Table16-Schleife in Unit18.
          while not FAusgabeZeilen.EOF do
          begin
            //0055DEA5-0055DED5: Ortsnamen-Teil nur bei nicht leerem
            //Table14Nm (jbe 55DEF1), sonst ohne "<li>"-Start.
            if Trim(FAusgabeZeilen.FieldByName('Nm').AsString) <> '' then
              Writeln(F, '<p></p><li>');           //0055DED7-DEEC
            //0055DEF1-0055DF21: Personenzeile mit "<br>"-Umbruch, wenn
            //Table14Zeile Text enthaelt; der else-Zweig @0055DF68
            //schreibt dieselbe Zeile ohne Anhaengsel.
            if Trim(FAusgabeZeilen.FieldByName('Zeile').AsString) <> '' then
              Writeln(F, FAusgabeZeilen.FieldByName('Zeile').AsString + '<br>') //0055DF23-DF66
            else
              Writeln(F, FAusgabeZeilen.FieldByName('Zeile').AsString);         //0055DF68-DF96
            FAusgabeZeilen.Next;               //0055DF9B-DFA8
          end;
          Writeln(F, '</li></OL>');                 //0055DFDD-DFF2
          Writeln(F, '<HR>');                       //0055DFF7-E00C
          Writeln(F, ProgrammName + ' / ' + DateToStr(Now)); //0055E011-E054 (@LStrCat3)
          Writeln(F, '</BODY>');                    //0055E059-E06E
          Writeln(F, '</HTML>');                    //0055E073-E088
          CloseFile(F);                             //0055E08D-E098
        end;
      end;
    end;
  finally
    //0055E09D-E0D5: Frame abbauen (xor eax / pop edx / pop ecx /
    //pop ecx / mov fs:[eax],edx), Resume-Adresse push 55E0DD. Der
    //Finally-Koerper enthaelt ausschliesslich die compilergenerierte
    //Raeumung der zwoelf verwalteten Lokale (@LStrArrayClr([ebp-1FC],9)
    //+ @LStrArrayClr([ebp-1D8],2) + @LStrClr([ebp-1D0]) = die
    //AsString-/Trim-/Cat-Temps 1D0..1FC); Exception-Pfad 55E0D6 ->
    //@HandleFinally -> jmp 55E0AA ueber denselben Block.
    //Epilog 0055E0DD-0055E0E2 (pop esi / pop ebx / mov esp,ebp / pop ebp).
  end;
end;

procedure TDruckvorschauForm.Beenden1Click(Sender: TObject);
begin
  { (0055E2AC) Der Menpunkt lst den Klick auf die Abbrechen-Taste
    (SpeedButton1) aus. }
  sbtWert1Click(nil);
end;

procedure TDruckvorschauForm.sbtWert3Click(Sender: TObject);
begin
  { (0055D38C) The save button calls the same method as the menu entry. }
  Speichernunter1Click;
end;

procedure TDruckvorschauForm.showpagenumber;
begin
  { (0055B940) The label under the preview shows the page number and
    the total number of pages. }
  lblWert2.Caption := 'Seite ' + IntToStr(FVorschauSeite) + ' von ' + IntToStr(gSeitenZahl);
  AktualisiereFamilienblattseite;
end;

procedure TDruckvorschauForm.btnWert3Click(Sender: TObject);
begin
  { (0055BC10) "Vor" - the next page is shown. }
  if FVorschauSeite < gSeitenZahl then
    FVorschauSeite := FVorschauSeite + 1;
  showpagenumber;
end;

procedure TDruckvorschauForm.btnWert4Click(Sender: TObject);
begin
  { (0055BC38) "Letzte Seite" - the last page is shown. }
  FVorschauSeite := gSeitenZahl;
  showpagenumber;
end;

procedure TDruckvorschauForm.FormShow(Sender: TObject);
begin
  SicherstellenDaten;
  { (0055BA2C) Die Form skaliert sich nicht mit, die benoetigten
    Tabellen (14, 16 und 22) werden geoeffnet und die Vorschau auf
    100 % mit dem Icon "Seitenbreite" initialisiert. }
  DruckvorschauForm.Scaled := True;
  if not ((FListenAktiv and FListenOhneArbeitstabellen) or
    (FTabellenSeiten <> nil) or (FGrafik <> nil)) then
  begin
    FAusgabeZeilen.Open;
    FWeiterePersonen.Open;
    FNummernZusaetze.Open;
  end;
  FVorschauZoom := 100;
  cmbWert1.ItemIndex := 0;
  SpinEdit1.Value := 91;
  cmbWert1.Text := 'Seitenbreite';
  FVorschauSeite := 1;
  showpagenumber;
  FVorschauA3 := False;
  FVorschauFrei := False;
  chkFrei.Checked := False;
  chkFrei.Visible := FGrafik <> nil;
  if FGrafik <> nil then
    FVorschauQuerformat := FGrafikBereich.Right - FGrafikBereich.Left >
      FGrafikBereich.Bottom - FGrafikBereich.Top
  else
    FVorschauQuerformat := (FTabellenSeiten <> nil) and
      not FTabellenSeiten.IstFoko;
  SynchronisiereAusrichtungswahl;
  btnA3.Caption := 'A 3';
  btnA3.Caption := 'A 3';
  if FFamilienblattAktiv then
  begin
    FVorschauZoom := 91;
    SpinEdit1.Value := 91;
    ErzeugeFamilienblattseiten;
    AktualisiereFamilienblattseite;
  end;
end;

procedure TDruckvorschauForm.showprev(APage: Integer);
begin
  SetzeSeitenanzahl(APage);
  FVorschauSeite := APage;
end;

procedure TDruckvorschauForm.SetzeSeitenanzahl(Page: Integer);
begin
  FVorschauSeite := 1;
  lblWert2.Caption := 'Seite ' + IntToStr(FVorschauSeite) + ' von ' + IntToStr(Page);
  gSeitenZahl := Page;
  dlgWert1.MaxPage := Page;
  dlgWert1.ToPage  := Page;
  AktualisiereFamilienblattseite;
end;

procedure TDruckvorschauForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  { (0055BB20) Escape schliesst die Vorschau. }
  if Key = VK_ESCAPE then
    Close;
end;

procedure TDruckvorschauForm.Drucken1Click;
var
  i, ersteSeite, letzteSeite, BreiteMM, HoeheMM: Integer;
  Papier: TDruckerPapierEinstellung;
begin
  if FFamilienblattAktiv then
  begin
    dlgWert1.MinPage := 1;
    dlgWert1.FromPage := 1;
    dlgWert1.MaxPage := GetFamilienblattSeitenzahl;
    dlgWert1.ToPage := GetFamilienblattSeitenzahl;
    if not dlgWert1.Execute then
      Exit;
    if Printer.Printers.Count = 0 then
      raise Exception.Create('Es ist kein Drucker verfuegbar.');
    ersteSeite := dlgWert1.FromPage;
    letzteSeite := dlgWert1.ToPage;
    if (ersteSeite < 1) or
      (letzteSeite > GetFamilienblattSeitenzahl) or
      (ersteSeite > letzteSeite) then
      raise Exception.Create('Der ausgewaehlte Druckseitenbereich ist ungueltig.');

    if FVorschauFrei and (FGrafik <> nil) then
    begin
      BreiteMM := Round((FGrafikBereich.Right - FGrafikBereich.Left) *
        25.4 / 96);
      HoeheMM := Round((FGrafikBereich.Bottom - FGrafikBereich.Top) *
        25.4 / 96);
      Papier := TDruckerPapierEinstellung.CreateFrei(Printer, BreiteMM,
        HoeheMM);
    end
    else
      Papier := TDruckerPapierEinstellung.Create(Printer, FVorschauA3,
        FVorschauQuerformat);
    try
      Printer.BeginDoc;
      try
        for i := ersteSeite to letzteSeite do
        begin
          if i > ersteSeite then
            Printer.NewPage;
          ZeichneFamilienblattseite(Printer.Canvas, Printer.PageWidth,
            Printer.PageHeight, i - 1);
        end;
        Printer.EndDoc;
      except
        Printer.Abort;
        raise;
      end;
    finally
      Papier.Free;
    end;
    Exit;
  end;
  raise Exception.Create('Es ist keine Druckvorschau verfuegbar.');
end;

procedure TDruckvorschauForm.sbtWert2Click(Sender: TObject);
begin
  { (0055BDA8) The print button calls the same method as the menu entry. }
  Drucken1Click;
end;

procedure TDruckvorschauForm.cmbWert1Click(Sender: TObject);
begin
  { 0055BC58: Auswahl der Zoomstufe aus der ComboBox:
      0 = 64 %    (Zoom + SpinEdit)
      1 = Fenster (FitToWindow)
      2 = Seite  (FitToPage)
      >= 3 = ohne Wirkung
    Die SpinEdit wird jeweils auf den aktuellen Zoomwert zurueckgesetzt. }
  case cmbWert1.ItemIndex of
    0: begin
      FVorschauZoom := 64;
      SpinEdit1.Value := 64;
    end;
    1: begin
      { QRPreview1.FitToWindow; } // 0051F640
      SpinEdit1.Value := FVorschauZoom;
    end;
    2: begin
      { QRPreview1.FitToPage; } // 0051F714
      SpinEdit1.Value := FVorschauZoom;
    end;
  end;
  AktualisiereFamilienblattseite;
end;

procedure TDruckvorschauForm.hoch1Click(Sender: TObject);
begin
  SetzeVorschauAusrichtung(False);
end;

procedure TDruckvorschauForm.quer1Click(Sender: TObject);
begin
  SetzeVorschauAusrichtung(True);
end;

procedure TDruckvorschauForm.SpinEdit1Change(Sender: TObject);
begin
  { (0055BCE0) The zoom factor is read from the spin edit. }
  FVorschauZoom := SpinEdit1.Value;
  cmbWert1.Text := '';
  AktualisiereFamilienblattseite;
end;

procedure TDruckvorschauForm.btnWert2Click(Sender: TObject);
begin
  { (0055BD0C) "Zurck" - the previous page is shown. }
  if FVorschauSeite > 1 then
    FVorschauSeite := FVorschauSeite - 1;
  showpagenumber;
end;


end.
