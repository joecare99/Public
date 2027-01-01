unit AHNAuswahl;

{-------------------------------------------------------------------------------
  Bewusste Abweichung vom Original (2026-12-13): View des Auswahl-Tabs.

  Die zwei Editfelder und der suchen-Button des modalen Dialogs Form3
  (00583D74) stehen jetzt dauerhaft in einem 40 px hohen Panel oben im
  Frame; das Ergebnisgrid liegt darunter. Das Grid zeigt einen lokalen,
  unveraenderlichen Snapshot; der Teilstringfilter durchsucht Name, Vorname
  und AKA. Standardmaessig wird die Ausgabe auf 500 Treffer begrenzt.
  BDE-Aktionen laufen weiterhin ueber IAuswahlAktionen zum Host.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, Grids, DBGrids, DB,
  DBClient,
  Windows, Messages, AHNTextHint, AHNAuswahlAktionen, AHNAuswahlVM;

type
  TAuswahlFrame = class(TFrame)
  private
    FAktionen: IAuswahlAktionen;
    FQuelldaten: TDataSet;
    FPersonenRaster: TClientDataSet;
    FPersonenRasterBereit, FPersonenRasterTop500,
      FPersonenRasterMitFilter, FSortAktiv: Boolean;
    FTop500ZustandBekannt, FTop500AutoDeaktiviert,
      FTop500Aktualisierung: Boolean;
    FFilterText, FFilterTextKlein: string;
    FFilterBegriffe: TStringList;
    procedure MeldeSuche(AQuelle: TAuswahlSuchQuelle;
      AFokusZurListe: Boolean = True);
    procedure MeldePersonOeffnen;
    function PasstSchnellfilter(DataSet: TDataSet): Boolean;
    procedure LadePersonenRaster(ALimitAufTop500: Boolean);
    procedure SetzeSchnellfilter(const AText: string);
    procedure AktualisiereSchnellfilter;
    procedure AktualisiereTop500Status;
  published
    dscAuswahl: TDataSource;
    panFilter: TPanel; //40 px, Align alTop, Caption leer
    lblNameOder: TLabel;
    lblDatensatzNr: TLabel;
    lblVornamen: TLabel;
    lblSchnellfilter: TLabel;
    edtNameOderNummer: TTextHintEdit;
    edtVornamen: TTextHintEdit;
    edtSchnellfilter: TTextHintEdit;
    chkTop500: TCheckBox;
    btnSuchen: TButton;
    dbgPersonen: TDBGrid; //424 (adresskompatibler Alias des Original-Grids)
    procedure btnSuchenClick(Sender: TObject);
    procedure edtNameOderNummerExit(Sender: TObject);
    procedure edtVornamenExit(Sender: TObject);
    procedure edtSchnellfilterChange(Sender: TObject);
    procedure chkTop500Click(Sender: TObject);
    procedure edtNameOderNummerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtVornamenKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtNameOderNummerKeyPress(Sender: TObject; var Key: Char);
    procedure edtVornamenKeyPress(Sender: TObject; var Key: Char);
    procedure GridDblClick(Sender: TObject);
    procedure GridKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure GridTitleClick(Column: TColumn);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure BindeDaten(ADataSet: TDataSet);
    procedure SetzeAuswahlAktionen(const AAktionen: IAuswahlAktionen);
    procedure AuswahlAktivieren;
    procedure PositioniereNummer(ANummer: Integer);
  end;

implementation

uses AHNFamilienname;

{$R ..\Forms\Auswahl.DFM}

constructor TAuswahlFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FFilterBegriffe := TStringList.Create;
  FPersonenRaster := TClientDataSet.Create(nil);
  FPersonenRaster.FieldDefs.Add('Nummer', ftInteger);
  FPersonenRaster.FieldDefs.Add('Name', ftString, 80);
  FPersonenRaster.FieldDefs.Add('Vornamen', ftString, 100);
  FPersonenRaster.FieldDefs.Add('Namex', ftString, 60);
  FPersonenRaster.FieldDefs.Add('Gebjahr', ftString, 8);
  FPersonenRaster.FieldDefs.Add('Gebort', ftString, 120);
  FPersonenRaster.FieldDefs.Add('Taufjahr', ftString, 8);
  FPersonenRaster.FieldDefs.Add('Taufort', ftString, 120);
  FPersonenRaster.FieldDefs.Add('Stjahr', ftString, 8);
  FPersonenRaster.FieldDefs.Add('IDNR', ftString, 30);
  FPersonenRaster.CreateDataSet;
  dscAuswahl.DataSet := FPersonenRaster;
end;

destructor TAuswahlFrame.Destroy;
begin
  dscAuswahl.DataSet := nil;
  FFilterBegriffe.Free;
  FPersonenRaster.Free;
  inherited Destroy;
end;

function TAuswahlFrame.PasstSchnellfilter(DataSet: TDataSet): Boolean;
var
  NamexTeile: TNamexTeile;
  Feld: TField;
  Name, Vornamen, Alias, Namex, Begriff: string;
  I: Integer;

  function Enthaelt(const AWert, ABegriff: string): Boolean;
  begin
    Result := Pos(ABegriff, AWert) > 0;
  end;

begin
  Result := FFilterBegriffe.Count = 0;
  if Result then Exit;
  Feld := DataSet.FindField('Name');
  Name := '';
  if Assigned(Feld) then Name := AnsiLowerCase(Feld.AsString);
  Feld := DataSet.FindField('Vornamen');
  Vornamen := '';
  if Assigned(Feld) then Vornamen := AnsiLowerCase(Feld.AsString);
  Feld := DataSet.FindField('Namex');
  Alias := '';
  if Assigned(Feld) then
  begin
    Namex := Feld.AsString;
    ZerlegeNamex(Namex, NamexTeile);
    Alias := AnsiLowerCase(NamexTeile.Alias);
  end;
  for I := 0 to FFilterBegriffe.Count - 1 do
  begin
    Begriff := FFilterBegriffe[I];
    if not (Enthaelt(Name, Begriff) or Enthaelt(Vornamen, Begriff) or
      Enthaelt(Alias, Begriff)) then
    begin
      Result := False;
      Exit;
    end;
  end;
  Result := True;
end;

procedure TAuswahlFrame.LadePersonenRaster(ALimitAufTop500: Boolean);
const
  TextFelder: array[0..8] of string = ('Name', 'Vornamen', 'Namex',
    'Gebjahr', 'Gebort', 'Taufjahr', 'Taufort', 'Stjahr', 'IDNR');
var
  Bookmark: TBookmark;
  HatBookmark: Boolean;
  Nummer, Quelle: TField;
  GridDatenquelle: TDataSource;
  I: Integer;
  Passt: Boolean;
begin
  if FPersonenRasterBereit and
    (FPersonenRasterTop500 = ALimitAufTop500) then Exit;
  GridDatenquelle := dbgPersonen.DataSource;
  dbgPersonen.DataSource := nil;
  try
    FPersonenRasterBereit := False;
    FPersonenRaster.Filtered := False;
    FPersonenRaster.IndexFieldNames := '';
    FPersonenRaster.EmptyDataSet;
    if (FQuelldaten = nil) or not FQuelldaten.Active then
      raise EDatabaseError.Create(
        'Die Personenauswahl ist fuer Schnellfilter oder Sortierung nicht verfuegbar.');
    if FQuelldaten.State in [dsEdit, dsInsert] then
      raise EDatabaseError.Create(
        'Die Personenauswahl kann waehrend einer offenen Bearbeitung nicht aktualisiert werden.');
    Nummer := FQuelldaten.FindField('Nummer');
    if Nummer = nil then
      raise EDatabaseError.Create(
        'Das Nummernfeld fehlt in der Personenauswahl.');
    Bookmark := nil;
    HatBookmark := False;
    try
      Bookmark := FQuelldaten.GetBookmark;
      HatBookmark := Bookmark <> nil;
      FQuelldaten.First;
      while not FQuelldaten.Eof and
        (not ALimitAufTop500 or (FPersonenRaster.RecordCount < 500)) do
      begin
        Passt := PasstSchnellfilter(FQuelldaten);
        if Passt then
        begin
          FPersonenRaster.Append;
          FPersonenRaster.FieldByName('Nummer').AsInteger := Nummer.AsInteger;
          for I := Low(TextFelder) to High(TextFelder) do
          begin
            Quelle := FQuelldaten.FindField(TextFelder[I]);
            if (Quelle <> nil) and not Quelle.IsNull then
              FPersonenRaster.FieldByName(TextFelder[I]).AsString :=
                Quelle.AsString;
          end;
          FPersonenRaster.Post;
        end;
        FQuelldaten.Next;
      end;
    finally
      if HatBookmark then
      begin
        try
          if FQuelldaten.BookmarkValid(Bookmark) then
            FQuelldaten.GotoBookmark(Bookmark);
        finally
          FQuelldaten.FreeBookmark(Bookmark);
        end;
      end;
    end;
    FPersonenRasterBereit := True;
    FPersonenRasterTop500 := ALimitAufTop500;
    FPersonenRasterMitFilter := FFilterTextKlein <> '';
    FSortAktiv := False;
    dscAuswahl.DataSet := FPersonenRaster;
    FPersonenRaster.First;
  finally
    dbgPersonen.DataSource := GridDatenquelle;
  end;
end;

procedure TAuswahlFrame.AktualisiereSchnellfilter;
begin
  AktualisiereTop500Status;
  SetzeSchnellfilter(edtSchnellfilter.Text);
  if FFilterText = '' then
  begin
    if FPersonenRasterBereit then
    begin
      FPersonenRaster.Filtered := False;
      if not FSortAktiv or FPersonenRasterTop500 or
        FPersonenRasterMitFilter then
      begin
        dscAuswahl.DataSet := FQuelldaten;
        FPersonenRasterBereit := False;
        FPersonenRasterTop500 := False;
        FPersonenRasterMitFilter := False;
        FSortAktiv := False;
      end;
    end;
    Exit;
  end;
  FPersonenRasterBereit := False;
  LadePersonenRaster(chkTop500.Checked);
  FPersonenRaster.First;
end;

procedure TAuswahlFrame.AktualisiereTop500Status;
var
  Bookmark: TBookmark;
  HatBookmark: Boolean;
  GridDatenquelle: TDataSource;
  Datensaetze: Integer;
begin
  if FTop500ZustandBekannt or (FQuelldaten = nil) or
    not FQuelldaten.Active or
    (FQuelldaten.State in [dsEdit, dsInsert]) then Exit;

  GridDatenquelle := dbgPersonen.DataSource;
  dbgPersonen.DataSource := nil;
  FQuelldaten.DisableControls;
  Bookmark := nil;
  HatBookmark := False;
  try
    try
      Bookmark := FQuelldaten.GetBookmark;
      HatBookmark := Bookmark <> nil;
      FQuelldaten.First;
      Datensaetze := 0;
      while not FQuelldaten.Eof and (Datensaetze < 500) do
      begin
        Inc(Datensaetze);
        if Datensaetze < 500 then FQuelldaten.Next;
      end;
      FTop500ZustandBekannt := True;
      FTop500Aktualisierung := True;
      try
        if Datensaetze < 500 then
        begin
          if chkTop500.Checked then
          begin
            FTop500AutoDeaktiviert := True;
            chkTop500.Checked := False;
          end;
          chkTop500.Enabled := not FTop500AutoDeaktiviert;
        end
        else
        begin
          chkTop500.Enabled := True;
          if FTop500AutoDeaktiviert then
          begin
            chkTop500.Checked := True;
            FTop500AutoDeaktiviert := False;
          end;
        end;
      finally
        FTop500Aktualisierung := False;
      end;
    finally
      if HatBookmark then
      begin
        try
          if FQuelldaten.BookmarkValid(Bookmark) then
            FQuelldaten.GotoBookmark(Bookmark);
        finally
          FQuelldaten.FreeBookmark(Bookmark);
        end;
      end;
    end;
  finally
    FQuelldaten.EnableControls;
    dbgPersonen.DataSource := GridDatenquelle;
  end;
end;

procedure TAuswahlFrame.SetzeSchnellfilter(const AText: string);
var
  I, Anfang: Integer;
begin
  FFilterText := Trim(AText);
  FFilterTextKlein := AnsiLowerCase(FFilterText);
  FFilterBegriffe.Clear;
  I := 1;
  while I <= Length(FFilterTextKlein) do
  begin
    while (I <= Length(FFilterTextKlein)) and
      (FFilterTextKlein[I] <= ' ') do Inc(I);
    Anfang := I;
    while (I <= Length(FFilterTextKlein)) and
      (FFilterTextKlein[I] > ' ') do Inc(I);
    if I > Anfang then
      FFilterBegriffe.Add(Copy(FFilterTextKlein, Anfang, I - Anfang));
  end;
  if FFilterBegriffe.Count = 0 then
  begin
    FFilterText := '';
    FFilterTextKlein := '';
  end;
end;

procedure TAuswahlFrame.BindeDaten(ADataSet: TDataSet);
begin
  FQuelldaten := ADataSet;
  SetzeSchnellfilter('');
  FPersonenRaster.Filtered := False;
  FPersonenRaster.IndexFieldNames := '';
  FPersonenRaster.EmptyDataSet;
  FPersonenRasterBereit := False;
  FPersonenRasterTop500 := False;
  FPersonenRasterMitFilter := False;
  FSortAktiv := False;
  FTop500ZustandBekannt := False;
  chkTop500.Enabled := True;
  if FTop500AutoDeaktiviert then
  begin
    FTop500Aktualisierung := True;
    try
      chkTop500.Checked := True;
    finally
      FTop500Aktualisierung := False;
    end;
    FTop500AutoDeaktiviert := False;
  end;
  dscAuswahl.DataSet := ADataSet;
end;

procedure TAuswahlFrame.SetzeAuswahlAktionen(const AAktionen: IAuswahlAktionen);
begin
  FAktionen := AAktionen;
end;

procedure TAuswahlFrame.AuswahlAktivieren;
begin
  SetzeSchnellfilter('');
  FTop500ZustandBekannt := False;
  FTop500ZustandBekannt := False;
  FPersonenRaster.Filtered := False;
  FPersonenRaster.IndexFieldNames := '';
  FPersonenRasterBereit := False;
  FPersonenRasterTop500 := False;
  FPersonenRasterMitFilter := False;
  FSortAktiv := False;
  dscAuswahl.DataSet := FQuelldaten;
  edtNameOderNummer.Text := '';
  edtVornamen.Text := '';
  edtSchnellfilter.Text := '';
  AktualisiereTop500Status;
  if edtNameOderNummer.CanFocus then
    edtNameOderNummer.SetFocus;
end;

procedure TAuswahlFrame.MeldeSuche(AQuelle: TAuswahlSuchQuelle;
  AFokusZurListe: Boolean);
var
  begriff: TAuswahlSuchbegriff;
  Auftrag: TAuswahlSuchauftrag;
begin
  begriff.Quelle := AQuelle;
  begriff.NameOderNummer := edtNameOderNummer.Text;
  begriff.Vorname := edtVornamen.Text;
  Auftrag := TAuswahlViewModel.SuchauftragAus(begriff);
  if Auftrag.Art <> asaKein then
  begin
    SetzeSchnellfilter('');
    FPersonenRaster.Filtered := False;
    FPersonenRaster.IndexFieldNames := '';
    FPersonenRasterBereit := False;
    FPersonenRasterTop500 := False;
    FPersonenRasterMitFilter := False;
    FSortAktiv := False;
    dscAuswahl.DataSet := FQuelldaten;
    edtSchnellfilter.Text := '';
    if Assigned(FAktionen) then
      FAktionen.PersonSuchen(Auftrag);
    if Auftrag.Art = asaNummer then PositioniereNummer(Auftrag.Nummer);
  end;
  if AFokusZurListe and dbgPersonen.CanFocus then
    dbgPersonen.SetFocus;
end;

procedure TAuswahlFrame.PositioniereNummer(ANummer: Integer);
begin
  if (dscAuswahl.DataSet <> nil) and dscAuswahl.DataSet.Active and
    (ANummer > 0) then
    dscAuswahl.DataSet.Locate('Nummer', ANummer, []);
end;

procedure TAuswahlFrame.edtSchnellfilterChange(Sender: TObject);
begin
  AktualisiereSchnellfilter;
end;

procedure TAuswahlFrame.chkTop500Click(Sender: TObject);
begin
  if FTop500Aktualisierung then Exit;
  FTop500ZustandBekannt := False;
  AktualisiereTop500Status;
  if Trim(edtSchnellfilter.Text) <> '' then
    AktualisiereSchnellfilter;
end;

procedure TAuswahlFrame.btnSuchenClick(Sender: TObject);
begin
  MeldeSuche(asqButton, False);
end;

procedure TAuswahlFrame.edtNameOderNummerExit(Sender: TObject);
begin
  MeldeSuche(asqNameExit, False);
end;

procedure TAuswahlFrame.edtVornamenExit(Sender: TObject);
begin
  MeldeSuche(asqVornameExit, False);
end;

procedure TAuswahlFrame.edtNameOderNummerKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Key = 27) and Assigned(FAktionen) then
    FAktionen.Schliessen;
end;

procedure TAuswahlFrame.edtVornamenKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = 27) and Assigned(FAktionen) then
    FAktionen.Schliessen;
end;

procedure TAuswahlFrame.edtNameOderNummerKeyPress(Sender: TObject;
  var Key: Char);
begin
  if Key = #13 then
  begin
    MeldeSuche(asqButton, False);
    Key := #0;
  end;
end;

procedure TAuswahlFrame.edtVornamenKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    MeldeSuche(asqButton);
    Key := #0;
  end;
end;

procedure TAuswahlFrame.GridDblClick(Sender: TObject);
begin
  MeldePersonOeffnen;
end;

procedure TAuswahlFrame.MeldePersonOeffnen;
var
  feld: TField;
begin
  if not Assigned(FAktionen) or not Assigned(dscAuswahl.DataSet) then Exit;
  if not dscAuswahl.DataSet.Active or dscAuswahl.DataSet.IsEmpty then Exit;
  feld := dscAuswahl.DataSet.FindField('Nummer');
  if Assigned(feld) and not feld.IsNull and (feld.AsInteger > 0) then
    FAktionen.PersonOeffnen(feld.AsInteger);
end;

procedure TAuswahlFrame.GridKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Pos(Chr(Key), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') > 0) and Assigned(FAktionen) then
    FAktionen.BuchstabeSuchen(Key);
  if Key = 13 then
    MeldePersonOeffnen;
  if (Key = 27) and Assigned(FAktionen) then
    FAktionen.Schliessen;
end;

procedure TAuswahlFrame.GridTitleClick(Column: TColumn);
begin
  if (Column = nil) or (Column.FieldName = '') then Exit;
  if (FQuelldaten = nil) or not FQuelldaten.Active then Exit;
  LadePersonenRaster((FFilterText <> '') and chkTop500.Checked);
  if FPersonenRaster.FindField(Column.FieldName) = nil then
    raise EDatabaseError.CreateFmt('Sortierfeld "%s" fehlt in der Personenauswahl.',
      [Column.FieldName]);
  FPersonenRaster.Filtered := False;
  FPersonenRaster.IndexFieldNames := Column.FieldName;
  FSortAktiv := True;
  FPersonenRaster.First;
end;

end.
