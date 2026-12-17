unit AHNPersonenlisteVertrag;

interface

uses Classes;

type
  TPersonenlistenArt = (plaEinzelpersonen, plaMehrfachEintraege);

  TPersonenlistenRasterZeile = record
    Name: string;
    Nummer: Integer;
  end;
  TPersonenlistenRaster = array of TPersonenlistenRasterZeile;

  TPersonenSprungdaten = class
  private
    FNummern: array of Integer;
  public
    procedure Leeren;
    procedure Setze(AZeile, ANummer: Integer);
    function Nummer(AZeile: Integer; out ANummer: Integer): Boolean;
    function Verschiebe(AVon, ANach: Integer): Boolean;
  end;

  TPersonenlistenOption = (ploGeburtsjahr, ploGeburtsort, ploTaufjahr,
    ploTaufort, ploSterbejahr, ploSterbeort, ploBestattungsjahr,
    ploBestattungsort, ploBeruf, ploIDNR);
  TPersonenlistenOptionen = set of TPersonenlistenOption;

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
  i, nummer: Integer;
begin
  Result := (AVon >= 0) and (ANach >= 0) and
    (AVon < Length(FNummern)) and (ANach < Length(FNummern));
  if not Result then Exit;
  nummer := FNummern[AVon];
  if AVon < ANach then
    for i := AVon to ANach - 1 do FNummern[i] := FNummern[i + 1]
  else
    for i := AVon downto ANach + 1 do FNummern[i] := FNummern[i - 1];
  FNummern[ANach] := nummer;
end;

end.
