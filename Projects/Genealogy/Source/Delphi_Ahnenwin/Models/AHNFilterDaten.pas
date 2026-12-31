unit AHNFilterDaten;

{ Filter-Datenstruktur fuer Suchen: ein Binaerbaum aus Verknuepfungen
  (UND/ODER) und Blattknoten (Feld, Operator, Wert). Die Feldliste und
  die SQL-Uebersetzung liegen im Datenmodul; die Suche baut nur den
  Baum. }

interface

uses
  SysUtils;

type
  TFilterFeld = (
    ffName, ffNameX, ffVornamen, ffRufname, ffGeschlecht, ffLebt,
    ffReligion, ffBeruf, ffHausname, ffIDNR,
    ffGebtag, ffGebmonat, ffGebjahr, ffGebort,
    ffTauftag, ffTaufmonat, ffTaufjahr, ffTaufort, ffTaufpat,
    ffLebensort, ffSttag, ffStmonat, ffStjahr, ffStort, ffTodesurs,
    ffBegtag, ffBegmonat, ffBegjahr, ffBegort, ffKommentar,
    ffVerbind, ffHtag, ffHmonat, ffHjahr, ffHort, ffTrauz,
    ffSatag, ffSamonat, ffSajahr, ffSaort, ffSatrauz,
    ffSchtag, ffSchmonat, ffSchjahr, ffSchort,
    ffNummer, ffPartnerName);

  TFilterOperator = (foGleich, foUngleich, foGroesser, foKleiner,
    foGroesserGleich, foKleinerGleich, foEnthaelt, foBeginntMit);

  TFilterFeldInfo = record
    Anzeige: string;
    Feld: string;
    Textzone: Boolean;
  end;

  TFilterKnotenArt = (fkaBlatt, fkaUnd, fkaOder);

  TFilterKnoten = class
  private
    FArt: TFilterKnotenArt;
    FLinks: TFilterKnoten;
    FRechts: TFilterKnoten;
    FFeld: TFilterFeld;
    FOperator: TFilterOperator;
    FWert: string;
    FNegiert: Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    class function Blatt(AFeld: TFilterFeld; AOperator: TFilterOperator;
      const AWert: string; ANegiert: Boolean = False): TFilterKnoten;
    class function Und(ALinks, ARechts: TFilterKnoten): TFilterKnoten;
    class function Oder(ALinks, ARechts: TFilterKnoten): TFilterKnoten;
    property Art: TFilterKnotenArt read FArt;
    property Links: TFilterKnoten read FLinks;
    property Rechts: TFilterKnoten read FRechts;
    property Feld: TFilterFeld read FFeld;
    property Operator: TFilterOperator read FOperator;
    property Wert: string read FWert;
    property Negiert: Boolean read FNegiert write FNegiert;
  end;

  { Baut aus der Folge von Kriterien einen Baum mit SQL-Praezedenz
    (UND bindet staerker als ODER). Der Builder besitzt den Baum und
    gibt ihn ueber Baum nur zur Verwendung frei. }
  TFilterBaumBuilder = class
  private
    FBaum: TFilterKnoten;
    FGruppe: TFilterKnoten;
  public
    destructor Destroy; override;
    procedure StarteMit(AKnoten: TFilterKnoten);
    procedure Hinzufuegen(AKnoten: TFilterKnoten;
      const AVerknuepfung: string);
    function Baum: TFilterKnoten;
  end;

function FilterOperatorAusText(const AText: string): TFilterOperator;

implementation

function FilterOperatorAusText(const AText: string): TFilterOperator;
begin
  if AText = '>' then Result := foGroesser
  else if AText = '<' then Result := foKleiner
  else if AText = '>=' then Result := foGroesserGleich
  else if AText = '<=' then Result := foKleinerGleich
  else if AText = '<>' then Result := foUngleich
  else if SameText(AText, 'in') then Result := foEnthaelt
  else Result := foGleich;
end;

constructor TFilterKnoten.Create;
begin
  inherited Create;
  FArt := fkaBlatt;
  FNegiert := False;
end;

destructor TFilterKnoten.Destroy;
begin
  FLinks.Free;
  FRechts.Free;
  inherited Destroy;
end;

class function TFilterKnoten.Blatt(AFeld: TFilterFeld;
  AOperator: TFilterOperator; const AWert: string;
  ANegiert: Boolean): TFilterKnoten;
begin
  Result := TFilterKnoten.Create;
  Result.FArt := fkaBlatt;
  Result.FFeld := AFeld;
  Result.FOperator := AOperator;
  Result.FWert := AWert;
  Result.FNegiert := ANegiert;
end;

class function TFilterKnoten.Und(ALinks, ARechts: TFilterKnoten): TFilterKnoten;
begin
  Result := TFilterKnoten.Create;
  Result.FArt := fkaUnd;
  Result.FLinks := ALinks;
  Result.FRechts := ARechts;
end;

class function TFilterKnoten.Oder(ALinks, ARechts: TFilterKnoten): TFilterKnoten;
begin
  Result := TFilterKnoten.Create;
  Result.FArt := fkaOder;
  Result.FLinks := ALinks;
  Result.FRechts := ARechts;
end;

destructor TFilterBaumBuilder.Destroy;
begin
  FBaum.Free;
  FGruppe.Free;
  inherited Destroy;
end;

procedure TFilterBaumBuilder.StarteMit(AKnoten: TFilterKnoten);
begin
  if FGruppe = nil then
    FGruppe := AKnoten
  else
    Hinzufuegen(AKnoten, 'and');
end;

procedure TFilterBaumBuilder.Hinzufuegen(AKnoten: TFilterKnoten;
  const AVerknuepfung: string);
var
  Verkn: string;
begin
  if (FBaum = nil) and (FGruppe = nil) then
  begin
    { Das erste Kriterium ignoriert die Verknuepfung (Original-Quirk). }
    AKnoten.Negiert := False;
    FGruppe := AKnoten;
    Exit;
  end;

  Verkn := LowerCase(Trim(AVerknuepfung));
  if Verkn = 'or' then
  begin
    if FGruppe = nil then
      FGruppe := AKnoten
    else
    begin
      if FBaum = nil then
        FBaum := FGruppe
      else
        FBaum := TFilterKnoten.Oder(FBaum, FGruppe);
      FGruppe := AKnoten;
    end;
  end
  else
  begin
    if Verkn = 'and not' then
      AKnoten.Negiert := True;
    if FGruppe = nil then
      FGruppe := AKnoten
    else
      FGruppe := TFilterKnoten.Und(FGruppe, AKnoten);
  end;
end;

function TFilterBaumBuilder.Baum: TFilterKnoten;
begin
  if (FBaum <> nil) and (FGruppe <> nil) then
  begin
    FBaum := TFilterKnoten.Oder(FBaum, FGruppe);
    FGruppe := nil;
  end;
  if FBaum <> nil then
    Result := FBaum
  else
    Result := FGruppe;
end;

end.
