unit AHNEhe;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur: Frame des 4. Tabs "Ehen u.a." (TabSheet4).

  Der Frame besitzt alle 37 Controls des Tabs und das reine View-Verhalten:
  Titel und Partnerzeilen anzeigen, Orts-Exits behandeln und Quellen-Exits
  sowie die Partnerauswahl an IEheAktionen melden. Den Verbindungsart-Exit
  delegiert der Frame ueber einen Callback.
  Der Frame besitzt die DataSource; das vom Host injizierte DataSet bleibt
  im Datenmodul.
  Das VM gehoert dem Frame und wird vor der Deaktivierung abbestellt.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, Grids, DB, DBCtrls,
  AHNEheSignale, AHNEheVM, AHNTextHint, AHNCodeCombo, AHNVirtuelleEditoren,
  AHNPersonenReferenzEdit, AHNWinModel, AHNEheDaten,
  AHNDatumsDaten;

type
  TEheWochentagAbfrage = function(ADatum: TAHNEheDatum): string of object;
  TEheortEingabeAbschliessen = function(Sender: TObject): Boolean of object;
  TEheortSpeichern = procedure(AFeld: TField; const AOrt: string;
    AUnveraendert: Boolean) of object;
  TEheVerbindungsartSpeichern = procedure(AFeld: TField; const AWert: string) of object;

  TEheFrame = class(TFrame)
  private
    FVM: TEheViewModel;
    FEheAktionen: IEheAktionen;
    FWochentagAbfrage: TEheWochentagAbfrage;
    FOrtsfeldBetreten: TNotifyEvent;
    FVerbindungsartSpeichern: TEheVerbindungsartSpeichern;
    FEheortEingabeAbschliessen: TEheortEingabeAbschliessen;
    FEheortSpeichern: TEheortSpeichern;
    procedure OrtsfeldVerlassen(ACombo: TDBComboBox);
  published
    dscEhe: TDataSource;
    dscFamilienname: TDataSource;
    shpFamiliennameWarnung: TShape;
    { Original-Adressen siehe AHNHauptfenster.pas / Hauptfenster.dfm. }
    shpWert8: TShape;
    shpWert6: TShape;
    shpWert7: TShape;
    lblArtderVerbindung: TLabel;
    lblKirche: TLabel;
    lblHeirat: TLabel;
    lblTrauzeugen: TLabel;
    lblQuelle: TLabel;
    lblStandesamt: TLabel;
    lblHeirat2: TLabel;
    lblTrauzeugen2: TLabel;
    lblQuelle2: TLabel;
    lblScheidungTrennung: TLabel;
    lblQuelle3: TLabel;
    lblWert67: TLabel;
    lblWochentagKirchlich: TLabel;
    lblWochentagTrennung: TLabel;
    lblWochentagStandesamt: TLabel;
    grdPartner: TStringGrid;
    dbeHtag: TDatumTagComboBox;
    dbeHmonat: TTextHintDBEdit;
    dbeHjahr: TTextHintDBEdit;
    dbeTrauz: TPersonenReferenzEdit;
    dbeSatag: TDatumTagComboBox;
    dbeSamonat: TTextHintDBEdit;
    dbeSajahr: TTextHintDBEdit;
    dbeSatrauz: TPersonenReferenzEdit;
    lblFamilienname: TLabel;
    dbeFamilienname: TPersonenFamiliennameEdit;
    dbcVerbind: TTextHintDBComboBox;
    dbeSchtag: TDatumTagComboBox;
    dbeSchmonat: TTextHintDBEdit;
    dbeSchjahr: TTextHintDBEdit;
    cmbWert20: TTextHintDBComboBox;
    cmbWert21: TTextHintDBComboBox;
    cmbWert22: TTextHintDBComboBox;
    cmbWert23: TComboBox;
    cmbWert24: TComboBox;
    cmbWert25: TComboBox;
    procedure grdPartnerClick(Sender: TObject);
    procedure HjahrExit(Sender: TObject);
    procedure SajahrExit(Sender: TObject);
    procedure SchjahrExit(Sender: TObject);
    procedure VerbindExit(Sender: TObject);
    procedure HeiratsortExit(Sender: TObject);
    procedure StandesamtortExit(Sender: TObject);
    procedure ScheidungsortExit(Sender: TObject);
    procedure HeiratsquelleExit(Sender: TObject);
    procedure StandesamtsquelleExit(Sender: TObject);
    procedure ScheidungsquelleExit(Sender: TObject);
    procedure OrtsfeldBetreten(Sender: TObject);
  public
    destructor Destroy; override;
    procedure BindeDaten(ADataSet: TDataSet);
    procedure BindeFamiliennameDaten(ADataSet: TDataSet);
    procedure SetzeVerbindungBearbeitbar(ABearbeitbar: Boolean);
    procedure SetzeEheAktionen(const AAktionen: IEheAktionen);
    procedure SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
    procedure SetzeEheortAktionen(AAbschliessen: TEheortEingabeAbschliessen;
      ASpeichern: TEheortSpeichern);
    procedure SetzeVerbindungsartSpeichern(ASpeichern: TEheVerbindungsartSpeichern);
    procedure SetzeWochentagAbfrage(AAbfrage: TEheWochentagAbfrage);
    { Der Frame besitzt sein VM; die Verdrahtung uebergibt es. }
    procedure VerbindeViewModel(AVM: TEheViewModel);
    procedure ViewTitelAusfuehren(Sender: TObject; const AText: AnsiString);
    procedure ViewZeilenAusfuehren(Sender: TObject; const AZeilen: TEheZeilen);
    procedure SetzeTitel(const ATitel: AnsiString);
    procedure SetzeZeilen(const AZeilen: TEheZeilen);
    procedure SetzeKirchlichenWochentag(const AWochentag: string);
    procedure SetzeStandesamtlichenWochentag(const AWochentag: string);
    procedure SetzeTrennungswochentag(const AWochentag: string);
    procedure AktualisiereWochentag(ADatum: TAHNEheDatum);
    procedure AktualisiereWochentage;
    procedure LeseEheDatum(ADatum: TAHNEheDatum; out ATeile: TAHNDatumsTeile);
    procedure AktualisierePartnerSpaltenbreiten(
      ASpaltenSkalierung: Double = 1.0);
    procedure InitialisierePartnerRaster(AZeilenhoehe: Integer;
      AFaktor: Double);
    { Die vier statischen Verbindungs-Eintraege brauchen ein Parent-Fenster;
      der Host ruft das nach dem Einbetten des Frames in TabSheet4. }
    procedure SetzeVerbindungsEintraege;
    property VM: TEheViewModel read FVM;
  end;

implementation

uses Dialogs, AHNHelpers;

{$R ..\Forms\Ehe.dfm}

procedure TEheFrame.SetzeVerbindungBearbeitbar(ABearbeitbar: Boolean);
begin
  dscEhe.Enabled := ABearbeitbar;
  cmbWert23.Enabled := ABearbeitbar;
  cmbWert24.Enabled := ABearbeitbar;
  cmbWert25.Enabled := ABearbeitbar;
  if not ABearbeitbar then
  begin
    cmbWert23.Text := '';
    cmbWert24.Text := '';
    cmbWert25.Text := '';
  end;
end;

procedure TEheFrame.LeseEheDatum(ADatum: TAHNEheDatum;
  out ATeile: TAHNDatumsTeile);

  function Feldwert(AFeld: TField): string;
  begin
    Result := '';
    if Assigned(AFeld) then Result := AFeld.AsString;
  end;
begin
  ATeile.Tag := '';
  ATeile.Monat := '';
  ATeile.Jahr := '';
  case ADatum of
    aedKirchlich:
      begin
        ATeile.Tag := Feldwert(dbeHtag.Field);
        ATeile.Monat := Feldwert(dbeHmonat.Field);
        ATeile.Jahr := Feldwert(dbeHjahr.Field);
      end;
    aedStandesamt:
      begin
        ATeile.Tag := Feldwert(dbeSatag.Field);
        ATeile.Monat := Feldwert(dbeSamonat.Field);
        ATeile.Jahr := Feldwert(dbeSajahr.Field);
      end;
    aedTrennung:
      begin
        ATeile.Tag := Feldwert(dbeSchtag.Field);
        ATeile.Monat := Feldwert(dbeSchmonat.Field);
        ATeile.Jahr := Feldwert(dbeSchjahr.Field);
      end;
  end;
end;

procedure TEheFrame.SetzeVerbindungsEintraege;
begin
  { Original-DFM: vier statische Eintraege. Nicht im Frame-DFM gespeichert,
    weil TComboBox.Items ein Handle und damit ein Parent-Fenster braucht. }
  if dbcVerbind.Items.Count > 0 then
    Exit;
  dbcVerbind.Items.Add(EheVerbindungEheschliessung);
  dbcVerbind.Items.Add(EheVerbindungVerlobung);
  dbcVerbind.Items.Add(EheVerbindungLebensgemeinschaft);
  dbcVerbind.Items.Add(EheVerbindungAndere);
end;

destructor TEheFrame.Destroy;
begin
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abbestellen(ViewTitelAusfuehren);
    FVM.AktionZeilen.Abbestellen(ViewZeilenAusfuehren);
    FVM.Free;
    FVM := nil;
  end;
  inherited Destroy;
end;

procedure TEheFrame.BindeDaten(ADataSet: TDataSet);
begin
  dscEhe.DataSet := ADataSet;
end;

procedure TEheFrame.BindeFamiliennameDaten(ADataSet: TDataSet);
begin
  dscFamilienname.DataSet := ADataSet;
  cmbWert20.DataSource := dscEhe;
  cmbWert21.DataSource := dscEhe;
  cmbWert22.DataSource := dscEhe;
end;

procedure TEheFrame.SetzeEheAktionen(const AAktionen: IEheAktionen);
begin
  FEheAktionen := AAktionen;
end;

procedure TEheFrame.SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
begin
  FOrtsfeldBetreten := ABetreten;
end;

procedure TEheFrame.SetzeEheortAktionen(
  AAbschliessen: TEheortEingabeAbschliessen; ASpeichern: TEheortSpeichern);
begin
  FEheortEingabeAbschliessen := AAbschliessen;
  FEheortSpeichern := ASpeichern;
end;

procedure TEheFrame.SetzeVerbindungsartSpeichern(
  ASpeichern: TEheVerbindungsartSpeichern);
begin
  FVerbindungsartSpeichern := ASpeichern;
end;

procedure TEheFrame.OrtsfeldBetreten(Sender: TObject);
begin
  if Assigned(FOrtsfeldBetreten) then
    FOrtsfeldBetreten(Sender);
end;

procedure TEheFrame.SetzeWochentagAbfrage(AAbfrage: TEheWochentagAbfrage);
begin
  FWochentagAbfrage := AAbfrage;
end;

procedure TEheFrame.VerbindeViewModel(AVM: TEheViewModel);
begin
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abbestellen(ViewTitelAusfuehren);
    FVM.AktionZeilen.Abbestellen(ViewZeilenAusfuehren);
    FVM.Free;
    FVM := nil;
  end;
  FVM := AVM;
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abonnieren(ViewTitelAusfuehren);
    FVM.AktionZeilen.Abonnieren(ViewZeilenAusfuehren);
  end;
end;

procedure TEheFrame.ViewTitelAusfuehren(Sender: TObject;
  const AText: AnsiString);
begin
  SetzeTitel(AText);
end;

procedure TEheFrame.ViewZeilenAusfuehren(Sender: TObject;
  const AZeilen: TEheZeilen);
begin
  SetzeZeilen(AZeilen);
end;

procedure TEheFrame.SetzeTitel(const ATitel: AnsiString);
begin
  lblWert67.Caption := ATitel;
end;

procedure TEheFrame.SetzeKirchlichenWochentag(const AWochentag: string);
begin
  lblWochentagKirchlich.Caption := AWochentag;
  lblWochentagKirchlich.Visible := AWochentag <> '';
end;

procedure TEheFrame.SetzeStandesamtlichenWochentag(const AWochentag: string);
begin
  lblWochentagStandesamt.Caption := AWochentag;
  lblWochentagStandesamt.Visible := AWochentag <> '';
end;

procedure TEheFrame.SetzeTrennungswochentag(const AWochentag: string);
begin
  lblWochentagTrennung.Caption := AWochentag;
  lblWochentagTrennung.Visible := AWochentag <> '';
end;

procedure TEheFrame.AktualisiereWochentag(ADatum: TAHNEheDatum);
var
  Text: string;
begin
  Text := '';
  if Assigned(FWochentagAbfrage) then
    Text := FWochentagAbfrage(ADatum);
  case ADatum of
    aedKirchlich: SetzeKirchlichenWochentag(Text);
    aedStandesamt: SetzeStandesamtlichenWochentag(Text);
    aedTrennung: SetzeTrennungswochentag(Text);
  end;
end;

procedure TEheFrame.AktualisiereWochentage;
begin
  AktualisiereWochentag(aedKirchlich);
  AktualisiereWochentag(aedStandesamt);
  AktualisiereWochentag(aedTrennung);
end;

procedure TEheFrame.AktualisierePartnerSpaltenbreiten(
  ASpaltenSkalierung: Double);
begin
  grdPartner.ColWidths[0] :=
    Round(grdPartner.Width * 1.3 / 10 * ASpaltenSkalierung);
  grdPartner.ColWidths[1] :=
    Round(grdPartner.Width * 4.5 / 10 * ASpaltenSkalierung);
  grdPartner.ColWidths[2] :=
    Round(grdPartner.Width * 1.2 / 10 * ASpaltenSkalierung);
  grdPartner.ColWidths[3] :=
    Round(grdPartner.Width * 1.2 / 10 * ASpaltenSkalierung);
  grdPartner.ColWidths[4] :=
    Round(grdPartner.Width * 1.5 / 10 * ASpaltenSkalierung);
end;

procedure TEheFrame.InitialisierePartnerRaster(AZeilenhoehe: Integer;
  AFaktor: Double);
var
  I: Integer;
begin
  grdPartner.DefaultRowHeight := AZeilenhoehe;
  for I := 0 to grdPartner.ColCount - 1 do
    grdPartner.ColWidths[I] := Round(grdPartner.ColWidths[I] * AFaktor);
end;

procedure TEheFrame.SetzeZeilen(const AZeilen: TEheZeilen);
var
  i, j: Integer;
begin
  { Original 005D6C68..005D6CB4: erst alle Zellen leeren, dann schreiben. }
  for j := 0 to grdPartner.ColCount - 1 do
    for i := 0 to grdPartner.RowCount - 1 do
      grdPartner.Cells[j, i] := '';
  if Length(AZeilen) = 0 then
  begin
    grdPartner.RowCount := 1;
    Exit;
  end;
  grdPartner.RowCount := Length(AZeilen);
  for i := 0 to High(AZeilen) do
    for j := 0 to 4 do
      grdPartner.Cells[j, i] := AZeilen[i].Spalte[j];
end;

procedure TEheFrame.grdPartnerClick(Sender: TObject);
var
  nummer: Integer;
begin
  if (FEheAktionen = nil) or (FVM = nil) then
    Exit;
  if FVM.Sprungnummer(grdPartner.Row, nummer) then
    FEheAktionen.VerbindungAuswaehlen(nummer);
end;

procedure TEheFrame.HjahrExit(Sender: TObject);
var
  Meldung: string;
begin
  AktualisiereWochentag(aedKirchlich);
  Meldung := DatumPruefMeldung(dbeHtag.Text, dbeHmonat.Text, dbeHjahr.Text);
  if Meldung <> '' then
    ShowMessage(Meldung);
end;

procedure TEheFrame.SajahrExit(Sender: TObject);
var
  Meldung: string;
begin
  AktualisiereWochentag(aedStandesamt);
  Meldung := DatumPruefMeldung(dbeSatag.Text, dbeSamonat.Text, dbeSajahr.Text);
  if Meldung <> '' then
    ShowMessage(Meldung);
end;

procedure TEheFrame.SchjahrExit(Sender: TObject);
var
  Meldung: string;
begin
  AktualisiereWochentag(aedTrennung);
  Meldung := DatumPruefMeldung(dbeSchtag.Text, dbeSchmonat.Text, dbeSchjahr.Text);
  if Meldung <> '' then
    ShowMessage(Meldung);
end;

procedure TEheFrame.VerbindExit(Sender: TObject);
var
  Wert: string;
begin
  if not Assigned(FVerbindungsartSpeichern) then Exit;
  if Assigned(dbcVerbind.Field) and
    TEheViewModel.NormalisiereVerbindungsart(dbcVerbind.Field.AsString,
      evrEheschliessung, Wert) then
    FVerbindungsartSpeichern(dbcVerbind.Field, Wert);
  if Assigned(dbcVerbind.Field) and
    TEheViewModel.NormalisiereVerbindungsart(dbcVerbind.Field.AsString,
      evrAndere, Wert) then
    FVerbindungsartSpeichern(dbcVerbind.Field, Wert);
end;

procedure TEheFrame.OrtsfeldVerlassen(ACombo: TDBComboBox);
var
  Unveraendert: Boolean;
  Feld: TField;
begin
  if not Assigned(FEheortEingabeAbschliessen) or
    not Assigned(FEheortSpeichern) then Exit;
  Unveraendert := FEheortEingabeAbschliessen(ACombo);
  Feld := ACombo.Field;
  FEheortSpeichern(Feld, ACombo.Text, Unveraendert);
end;

procedure TEheFrame.HeiratsortExit(Sender: TObject);
begin
  OrtsfeldVerlassen(cmbWert20);
end;

procedure TEheFrame.StandesamtortExit(Sender: TObject);
begin
  OrtsfeldVerlassen(cmbWert21);
end;

procedure TEheFrame.ScheidungsortExit(Sender: TObject);
begin
  OrtsfeldVerlassen(cmbWert22);
end;

procedure TEheFrame.HeiratsquelleExit(Sender: TObject);
begin
  if Assigned(FEheAktionen) then FEheAktionen.EheFeldVerlassen(eaHeiratsquelleExit);
end;

procedure TEheFrame.StandesamtsquelleExit(Sender: TObject);
begin
  if Assigned(FEheAktionen) then FEheAktionen.EheFeldVerlassen(eaStandesamtsquelleExit);
end;

procedure TEheFrame.ScheidungsquelleExit(Sender: TObject);
begin
  if Assigned(FEheAktionen) then FEheAktionen.EheFeldVerlassen(eaScheidungsquelleExit);
end;

end.
