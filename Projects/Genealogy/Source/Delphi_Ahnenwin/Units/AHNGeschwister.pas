unit AHNGeschwister;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur, Schritt 6: frame for the "Geschwister" tab (TabSheet5).

  The frame owns Label26 and StringGrid4 and all local view behaviour:
  setting the caption with its original centring, grid clearing/row output,
  and the double-click that applies the original cell filter before using
  IGeschwisterAktionen. It has no hidden access to global Form1 and does not
  read DataModule2; the host
  passes the context explicitly through the lists of AHNGeschwisterSignale.
  The formatted texts and rules live in AHNGeschwisterVM.

  Titel, Zeilen, Leerung und die Gitter-Geometrie laufen weiter ueber die
  Ereigniskette; der Doppelklick geht nach der lokalen Nummernpruefung direkt
  senderlos ueber IGeschwisterAktionen an den Host.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, Grids, Controls, Forms, Menus,
  AHNGeschwisterSignale, AHNGeschwisterVM;

type
  TGeschwisterFrame = class(TFrame)
  private
    FVM: TGeschwisterViewModel;
    FGeschwisterAktionen: IGeschwisterAktionen;
  published
    lblWert26: TLabel;      //474 (original component address)
    grdGeschwister: TStringGrid;  //478 (original component address)
    pmnGeschwister: TPopupMenu;
    mniBruderHinzufuegen: TMenuItem;
    mniSchwesterHinzufuegen: TMenuItem;
    procedure GeschwisterDoppelklick(Sender: TObject);
    procedure BruderHinzufuegenClick(Sender: TObject);
    procedure SchwesterHinzufuegenClick(Sender: TObject);
    procedure pmnGeschwisterPopup(Sender: TObject);
  public
    destructor Destroy; override;
    procedure SetzeSpaltenbreiten;
    procedure SetzeZeilenhoehe(AHoehe: Integer);
    procedure SkaliereSpalten(AFaktor: Double);
    procedure SetzeTitel(const ATitel: AnsiString; AKontextBreite: Integer);
    procedure Leere;
    procedure SetzeZeilenAnzahl(AN: Integer);
    procedure SetzeZeile(AZeile: Integer;
      const AZeilenDaten: TGeschwisterZeile; const AKennung: AnsiString);
    function ZeilenAnzahl: Integer;
    { Der View kennt sein ViewModel und abonniert dessen Aktionslisten. }
    procedure VerbindeViewModel(AVM: TGeschwisterViewModel);
    procedure SetzeGeschwisterAktionen(
      const AAktionen: IGeschwisterAktionen);
    procedure ViewTitelAusfuehren(Sender: TObject; const AText: AnsiString;
      AKontextBreite: Integer);
    procedure ViewLeerenAusfuehren(Sender: TObject);
    procedure ViewZeilenhoeheAusfuehren(Sender: TObject; AHoehe: Integer);
    procedure ViewSkalierenAusfuehren(Sender: TObject; AFaktor: Double);
    procedure ViewSpaltenbreitenAusfuehren(Sender: TObject);
    procedure ViewZeileAusfuehren(Sender: TObject; AZeile: Integer;
      const AZeilenDaten: TGeschwisterZeile; const AKennung: AnsiString);
    property VM: TGeschwisterViewModel read FVM;
    property GeschwisterAktionen: IGeschwisterAktionen
      read FGeschwisterAktionen;
  end;

implementation

{$R ..\Forms\Geschwister.dfm}

destructor TGeschwisterFrame.Destroy;
begin
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abbestellen(ViewTitelAusfuehren);
    FVM.AktionLeeren.Abbestellen(ViewLeerenAusfuehren);
    FVM.AktionZeilen.Abbestellen(ViewZeileAusfuehren);
    FVM.AktionZeilenhoehe.Abbestellen(ViewZeilenhoeheAusfuehren);
    FVM.AktionSkalieren.Abbestellen(ViewSkalierenAusfuehren);
    FVM.AktionSpaltenbreiten.Abbestellen(ViewSpaltenbreitenAusfuehren);
    FVM.Free;
    FVM := nil;
  end;
  inherited Destroy;
end;

procedure TGeschwisterFrame.SetzeGeschwisterAktionen(
  const AAktionen: IGeschwisterAktionen);
begin
  FGeschwisterAktionen := AAktionen;
end;

procedure TGeschwisterFrame.VerbindeViewModel(AVM: TGeschwisterViewModel);
begin
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abbestellen(ViewTitelAusfuehren);
    FVM.AktionLeeren.Abbestellen(ViewLeerenAusfuehren);
    FVM.AktionZeilen.Abbestellen(ViewZeileAusfuehren);
    FVM.AktionZeilenhoehe.Abbestellen(ViewZeilenhoeheAusfuehren);
    FVM.AktionSkalieren.Abbestellen(ViewSkalierenAusfuehren);
    FVM.AktionSpaltenbreiten.Abbestellen(ViewSpaltenbreitenAusfuehren);
    FVM.Free;
    FVM := nil;
  end;
  FVM := AVM;
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abonnieren(ViewTitelAusfuehren);
    FVM.AktionLeeren.Abonnieren(ViewLeerenAusfuehren);
    FVM.AktionZeilen.Abonnieren(ViewZeileAusfuehren);
    FVM.AktionZeilenhoehe.Abonnieren(ViewZeilenhoeheAusfuehren);
    FVM.AktionSkalieren.Abonnieren(ViewSkalierenAusfuehren);
    FVM.AktionSpaltenbreiten.Abonnieren(ViewSpaltenbreitenAusfuehren);
  end;
end;

procedure TGeschwisterFrame.SetzeSpaltenbreiten;
begin
  { Original FormCreate: the five widths are derived from the grid width. }
  grdGeschwister.ColWidths[0] := Round(grdGeschwister.Width * 1.3 / 10);
  grdGeschwister.ColWidths[1] := Round(grdGeschwister.Width * 4.5 / 10);
  grdGeschwister.ColWidths[2] := Round(grdGeschwister.Width * 1.2 / 10);
  grdGeschwister.ColWidths[3] := Round(grdGeschwister.Width * 1.2 / 10);
  grdGeschwister.ColWidths[4] := Round(grdGeschwister.Width * 1.5 / 10);
end;

procedure TGeschwisterFrame.SetzeZeilenhoehe(AHoehe: Integer);
begin
  grdGeschwister.DefaultRowHeight := AHoehe;
end;

procedure TGeschwisterFrame.SkaliereSpalten(AFaktor: Double);
var
  i: Integer;
begin
  for i := 0 to 4 do
    grdGeschwister.ColWidths[i] := Round(grdGeschwister.ColWidths[i] * AFaktor);
end;

procedure TGeschwisterFrame.SetzeTitel(const ATitel: AnsiString;
  AKontextBreite: Integer);
begin
  lblWert26.Caption := ATitel;
  lblWert26.Left := Round((AKontextBreite - lblWert26.Width) / 2.0);
end;

procedure TGeschwisterFrame.Leere;
var
  i, zeile: Integer;
begin
  { Original TabSheet5Enter: clear the existing cells, then RowCount := 0. }
  i := grdGeschwister.RowCount - 1;
  if i >= 0 then
  begin
    Inc(i);
    zeile := 0;
    repeat
      grdGeschwister.Cells[0, zeile] := '';
      grdGeschwister.Cells[1, zeile] := '';
      grdGeschwister.Cells[2, zeile] := '';
      grdGeschwister.Cells[3, zeile] := '';
      grdGeschwister.Cells[4, zeile] := '';
      Inc(zeile);
      Dec(i);
    until i = 0;
  end;
  grdGeschwister.RowCount := 0;
end;

procedure TGeschwisterFrame.SetzeZeilenAnzahl(AN: Integer);
begin
  grdGeschwister.RowCount := AN;
end;

procedure TGeschwisterFrame.SetzeZeile(AZeile: Integer;
  const AZeilenDaten: TGeschwisterZeile; const AKennung: AnsiString);
begin
  { AZeile is the original 1-based 'zeile' counter; the grid is 0-based. }
  grdGeschwister.Cells[0, AZeile - 1] := AZeilenDaten.Nummer;
  grdGeschwister.Cells[1, AZeile - 1] := AZeilenDaten.Name;
  grdGeschwister.Cells[2, AZeile - 1] := AZeilenDaten.Geburt;
  grdGeschwister.Cells[3, AZeile - 1] := AZeilenDaten.Sterben;
  grdGeschwister.Cells[4, AZeile - 1] := AKennung;
end;

function TGeschwisterFrame.ZeilenAnzahl: Integer;
begin
  Result := grdGeschwister.RowCount;
end;

procedure TGeschwisterFrame.GeschwisterDoppelklick(Sender: TObject);
var
  zelle: AnsiString;
begin
  { Original StringGrid4DblClick (005E7654): only cells greater than a
    space are converted to a number and opened. Filter locally so the
    senderless host contract gets an Integer, not a grid payload. }
  if FGeschwisterAktionen = nil then
    Exit;
  zelle := grdGeschwister.Cells[0, grdGeschwister.Row];
  if TGeschwisterViewModel.IstNummerZelle(zelle) then
    FGeschwisterAktionen.GeschwisterAuswaehlen(StrToInt(zelle));
end;

procedure TGeschwisterFrame.BruderHinzufuegenClick(Sender: TObject);
begin
  if FGeschwisterAktionen <> nil then
    FGeschwisterAktionen.BruderEntwurfBeginnen;
end;

procedure TGeschwisterFrame.SchwesterHinzufuegenClick(Sender: TObject);
begin
  if FGeschwisterAktionen <> nil then
    FGeschwisterAktionen.SchwesterEntwurfBeginnen;
end;

procedure TGeschwisterFrame.pmnGeschwisterPopup(Sender: TObject);
begin
  mniBruderHinzufuegen.Enabled := FGeschwisterAktionen <> nil;
  mniSchwesterHinzufuegen.Enabled := FGeschwisterAktionen <> nil;
end;

procedure TGeschwisterFrame.ViewTitelAusfuehren(Sender: TObject;
  const AText: AnsiString; AKontextBreite: Integer);
begin
  SetzeTitel(AText, AKontextBreite);
end;

procedure TGeschwisterFrame.ViewLeerenAusfuehren(Sender: TObject);
begin
  Leere;
end;

procedure TGeschwisterFrame.ViewZeilenhoeheAusfuehren(Sender: TObject;
  AHoehe: Integer);
begin
  SetzeZeilenhoehe(AHoehe);
end;

procedure TGeschwisterFrame.ViewSkalierenAusfuehren(Sender: TObject;
  AFaktor: Double);
begin
  SkaliereSpalten(AFaktor);
end;

procedure TGeschwisterFrame.ViewSpaltenbreitenAusfuehren(Sender: TObject);
begin
  SetzeSpaltenbreiten;
end;

procedure TGeschwisterFrame.ViewZeileAusfuehren(Sender: TObject;
  AZeile: Integer; const AZeilenDaten: TGeschwisterZeile;
  const AKennung: AnsiString);
begin
  { Original: pro Zeile zuerst SetzeZeilenAnzahl(zeile), dann SetzeZeile.
    Auf dem Rueckweg stellt der View die Zeilenzahl selbst sicher - das
    Gitter waechst monoton und steht am Ende exakt so wie im Original. }
  if grdGeschwister.RowCount < AZeile then
    grdGeschwister.RowCount := AZeile;
  SetzeZeile(AZeile, AZeilenDaten, AKennung);
end;

end.
