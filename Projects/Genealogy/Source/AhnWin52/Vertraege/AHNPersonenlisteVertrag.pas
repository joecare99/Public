unit AHNPersonenlisteVertrag;

{$mode objfpc}{$H+}

interface

uses Classes;

type
  TPersonenlistenArt = (plaEinzelpersonen, plaMehrfachEintraege);

  TPersonenlistenRasterZeile = record
    Name: string;
    Nummer: Integer;
  end;
  TPersonenlistenRaster = array of TPersonenlistenRasterZeile;

  TKindBeziehung = (kbBiologisch, kbAdoptiert);
  TKindBeziehungen = set of TKindBeziehung;

  TKindBeziehungsdaten = class
  private
    FZeilen: array of TKindBeziehungen;
    FZusatzKinder: Boolean;
  public
    procedure Leeren;
    procedure Setze(AZeile: Integer; ABeziehungen: TKindBeziehungen);
    function Beziehungen(AZeile: Integer): TKindBeziehungen;
    procedure Verschiebe(AVon, ANach: Integer);
    property ZusatzKinder: Boolean read FZusatzKinder write FZusatzKinder;
  end;

  TPersonenSprungdaten = class
  private
    FNummern: array of Integer;
  public
    procedure Leeren;
    procedure Setze(AZeile, ANummer: Integer);
    function Nummer(AZeile: Integer; out ANummer: Integer): Boolean;
    function Verschiebe(AVon, ANach: Integer): Boolean;
  end;

  TKinderBeziehungszustand = class
  private
    FSprungdaten: TPersonenSprungdaten;
    FBeziehungen: TKindBeziehungsdaten;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Leeren;
    procedure Setze(AZeile, ANummer: Integer; ABeziehungen: TKindBeziehungen);
    property Sprungdaten: TPersonenSprungdaten read FSprungdaten;
    property Beziehungen: TKindBeziehungsdaten read FBeziehungen;
  end;

  TPersonenlistenOption = (ploGeburtsjahr, ploGeburtsort, ploTaufjahr,
    ploTaufort, ploSterbejahr, ploSterbeort, ploBestattungsjahr,
    ploBestattungsort, ploBeruf, ploIDNR);
  TPersonenlistenOptionen = set of TPersonenlistenOption;
  TPersonenlistenOptionswerte = array[TPersonenlistenOption] of string;
  TPersonenlistenOptionenFormatieren = function(
    const AWerte: TPersonenlistenOptionswerte;
    AOptionen: TPersonenlistenOptionen): string;
  TEinzelpersonenWert = (epName, epVornamen, epBeruf, epGeburtsjahr,
    epGeburtsort, epGeburtstag, epGeburtsmonat, epTaufjahr, epTaufort,
    epTauftag, epTaufmonat, epSterbejahr, epSterbeort, epSterbetag,
    epSterbemonat, epBestattungsjahr, epBestattungsort, epBestattungstag,
    epBestattungsmonat);
  TEinzelpersonenWertLesen = function(AWert: TEinzelpersonenWert): string of object;
  TEinzelpersonenFormatieren = function(ALesen: TEinzelpersonenWertLesen): string;

  IPersonenlistenDuplikatDaten = interface
    ['{5A196884-3EC8-4550-98DD-8A8D255B0B93}']
    function Name: string;
    function Vornamen: string;
    function Nummer: Integer;
    function OptionenText: string;
    procedure BeginneZeile;
    procedure SetzeZeilentext(const AText: string);
    procedure SpeichereZeile;
  end;

  IPersonenlistenDuplikatVerarbeitung = interface
    ['{43AE424F-FF04-400B-94E0-2965A83BABF4}']
    procedure Zuruecksetzen;
    procedure Verarbeite(const ADaten: IPersonenlistenDuplikatDaten);
  end;

  IPersonenlistenFortschritt = interface
    ['{44B2BA14-1A34-4C80-BE14-3A60DCCB2E91}']
    procedure Fortschritt(ANummer: Integer);
  end;

  IPersonenlistenDaten = interface
    ['{4B9C21E7-41A5-476B-A29B-0847E9F122CA}']
    function PersonenAnzahl: Integer;
    function BereiteScanVor: Integer;
    procedure Scanne(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen;
      const AFortschritt: IPersonenlistenFortschritt;
      out ARasterZeilen: TPersonenlistenRaster);
    procedure SchliesseScan(APersonenNummer: Integer);
    function BerichtZeilenAnzahl: Integer;
    procedure OeffneBerichtsdaten;
  end;

  IPersonenlistenAnsicht = interface(IPersonenlistenFortschritt)
    ['{B041B6E3-ED46-40E6-82CB-A16F3C0A13C9}']
    function BereiteVor(APersonenlistenArt: TPersonenlistenArt;
      out AOptionen: TPersonenlistenOptionen;
      out ADuplikatFilter: string): Boolean;
    procedure BereiteFortschrittVor(APersonenlistenArt: TPersonenlistenArt);
    procedure SchliesseFortschritt;
    procedure ZeigeKeineDaten;
    procedure ZeigeEinzelpersonen(const ARasterZeilen: TPersonenlistenRaster);
    procedure ZeigeKeineTreffer;
    procedure BereiteBerichtVor(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen; const ADuplikatFilter: string);
  end;

implementation

constructor TKinderBeziehungszustand.Create;
begin
  inherited Create;
  FSprungdaten := TPersonenSprungdaten.Create;
  FBeziehungen := TKindBeziehungsdaten.Create;
end;

destructor TKinderBeziehungszustand.Destroy;
begin
  FBeziehungen.Free;
  FSprungdaten.Free;
  inherited Destroy;
end;

procedure TKinderBeziehungszustand.Leeren;
begin
  FSprungdaten.Leeren;
  FBeziehungen.Leeren;
end;

procedure TKinderBeziehungszustand.Setze(AZeile, ANummer: Integer;
  ABeziehungen: TKindBeziehungen);
begin
  FSprungdaten.Setze(AZeile, ANummer);
  FBeziehungen.Setze(AZeile, ABeziehungen);
end;

procedure TKindBeziehungsdaten.Leeren;
begin
  SetLength(FZeilen, 0);
  FZusatzKinder := False;
end;

procedure TKindBeziehungsdaten.Setze(AZeile: Integer; ABeziehungen: TKindBeziehungen);
begin
  if AZeile < 0 then Exit;
  if AZeile >= Length(FZeilen) then SetLength(FZeilen, AZeile + 1);
  FZeilen[AZeile] := ABeziehungen;
end;

function TKindBeziehungsdaten.Beziehungen(AZeile: Integer): TKindBeziehungen;
begin
  Result := [];
  if (AZeile >= 0) and (AZeile < Length(FZeilen)) then
    Result := FZeilen[AZeile];
end;

procedure TKindBeziehungsdaten.Verschiebe(AVon, ANach: Integer);
var
  I: Integer;
  Wert: TKindBeziehungen;
begin
  if (AVon < 0) or (ANach < 0) or (AVon >= Length(FZeilen)) or
     (ANach >= Length(FZeilen)) then Exit;
  Wert := FZeilen[AVon];
  if AVon < ANach then
    for I := AVon to ANach - 1 do FZeilen[I] := FZeilen[I + 1]
  else
    for I := AVon downto ANach + 1 do FZeilen[I] := FZeilen[I - 1];
  FZeilen[ANach] := Wert;
end;

procedure TPersonenSprungdaten.Leeren;
begin
  SetLength(FNummern, 0);
end;

procedure TPersonenSprungdaten.Setze(AZeile, ANummer: Integer);
begin
  if AZeile < 0 then Exit;
  if AZeile >= Length(FNummern) then
    SetLength(FNummern, AZeile + 1);
  if ANummer > 0 then
    FNummern[AZeile] := ANummer
  else
    FNummern[AZeile] := 0;
end;

function TPersonenSprungdaten.Nummer(AZeile: Integer;
  out ANummer: Integer): Boolean;
begin
  ANummer := 0;
  if (AZeile >= 0) and (AZeile < Length(FNummern)) then
    ANummer := FNummern[AZeile];
  Result := ANummer > 0;
end;

function TPersonenSprungdaten.Verschiebe(AVon, ANach: Integer): Boolean;
var
  i, GespeicherteNummer: Integer;
begin
  Result := (AVon >= 0) and (ANach >= 0) and
    (AVon < Length(FNummern)) and (ANach < Length(FNummern));
  if not Result then Exit;
  GespeicherteNummer := FNummern[AVon];
  if AVon < ANach then
    for i := AVon to ANach - 1 do FNummern[i] := FNummern[i + 1]
  else
    for i := AVon downto ANach + 1 do FNummern[i] := FNummern[i - 1];
  FNummern[ANach] := GespeicherteNummer;
end;

end.
