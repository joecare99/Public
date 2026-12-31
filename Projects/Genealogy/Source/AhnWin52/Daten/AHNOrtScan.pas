unit AHNOrtScan;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, DB, AHNOrtVorschlaege;

type
  TOrtScan = class
  private
    FIndex: TOrtVorschlaege;
    FTabellen: array[0..3] of TDataSet;
    FPhase: Integer;
    FPositioniert: Boolean;
    procedure ErfasseFeld(ATabelle: TDataSet; const AFeld: string;
      AZaehlen: Boolean);
  public
    constructor Create(AIndex: TOrtVorschlaege; APersonen, AEhen,
      AQuellen, AOrte: TDataSet);
    function Schritt(AMaxDatensaetze, AMaxMillisekunden: Cardinal): Cardinal;
    function Fertig: Boolean;
  end;

implementation

uses AHNOrtTechnischeStrings;

constructor TOrtScan.Create(AIndex: TOrtVorschlaege; APersonen, AEhen,
  AQuellen, AOrte: TDataSet);
begin
  inherited Create;
  if (AIndex = nil) or (APersonen = nil) or (AEhen = nil) or
    (AQuellen = nil) or (AOrte = nil) then
    raise Exception.Create(OrtDatenquelleFehlt);
  FIndex := AIndex;
  FTabellen[0] := APersonen;
  FTabellen[1] := AEhen;
  FTabellen[2] := AQuellen;
  FTabellen[3] := AOrte;
end;

procedure TOrtScan.ErfasseFeld(ATabelle: TDataSet; const AFeld: string;
  AZaehlen: Boolean);
var
  Wert: string;
begin
  Wert := ATabelle.FieldByName(AFeld).AsString;
  if AZaehlen then FIndex.Erfasse(Wert)
  else FIndex.Merke(Wert);
end;

function TOrtScan.Fertig: Boolean;
begin
  Result := FPhase > High(FTabellen);
end;

function TOrtScan.Schritt(AMaxDatensaetze,
  AMaxMillisekunden: Cardinal): Cardinal;
var
  Start: QWord;
  Tabelle: TDataSet;
begin
  Result := 0;
  if (AMaxDatensaetze = 0) or (AMaxMillisekunden = 0) then Exit;
  Start := GetTickCount64;
  while not Fertig do
  begin
    if (Result >= AMaxDatensaetze) or
      (GetTickCount64 - Start >= AMaxMillisekunden) then Exit;
    Tabelle := FTabellen[FPhase];
    if not FPositioniert then
    begin
      if not Tabelle.Active then Tabelle.Open;
      Tabelle.First;
      FPositioniert := True;
    end;
    if not Tabelle.Active then
      raise Exception.Create(OrtDatenquelleGeschlossen);
    if Tabelle.Eof then
    begin
      Inc(FPhase);
      FPositioniert := False;
      Continue;
    end;
    case FPhase of
      0:
        begin
          ErfasseFeld(Tabelle, 'Gebort', True);
          ErfasseFeld(Tabelle, 'Taufort', True);
          ErfasseFeld(Tabelle, 'Stort', True);
          ErfasseFeld(Tabelle, 'Begort', True);
          ErfasseFeld(Tabelle, 'Ort', True);
        end;
      1:
        begin
          ErfasseFeld(Tabelle, 'Hort', True);
          ErfasseFeld(Tabelle, 'Saort', True);
          ErfasseFeld(Tabelle, 'Schort', True);
        end;
      2: ErfasseFeld(Tabelle, 'Standort', True);
      3: ErfasseFeld(Tabelle, 'Ort', False);
    end;
    Tabelle.Next;
    Inc(Result);
  end;
end;

end.
