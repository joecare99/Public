unit AHNTabellenLeerlauf;

{-------------------------------------------------------------------------------
  AHNTabellenLeerlauf - Zeitsteuerung fuer das Schliessen untaetiger Tabellen.

  Nur echte Benutzereingaben und abgeschlossene Programmarbeit gelten als
  Aktivitaet. Das Wiedereroeffnen der Tabellen setzt keinen Zeitstempel; nach
  einer erneuten Ruhephase werden sie deshalb wieder geschlossen.
-------------------------------------------------------------------------------}

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

const
  TabellenLeerlaufZeitMs = 10 * 60 * 1000;
  TabellenLeerlaufMinimiertMs = 60 * 1000;

type
  TTabellenLeerlauf = class
  private
    FLetzteAktivitaet: Cardinal;
    FMinimiertSeit: Cardinal;
    FGeschlossen: Boolean;
    FLeerlaufMs: Cardinal;
    FMinimiertMs: Cardinal;
  public
    constructor Create(AIntervallMs, AMinimiertMs: Cardinal);
    procedure Starte(AJetzt: Cardinal);
    procedure BenutzerAktivitaet(AJetzt: Cardinal);
    function SollSchliessen(AJetzt: Cardinal; AMinimiert, AProgrammAktiv: Boolean;
      ALetzteProgrammarbeit: Cardinal): Boolean;
    procedure AlsGeschlossenMarkieren;
    procedure AlsOffenMarkieren;
    property Geschlossen: Boolean read FGeschlossen;
  end;

procedure BeginneProgrammarbeit;
procedure BeendeProgrammarbeit;
function ProgrammarbeitAktiv: Boolean;
function LetzteProgrammarbeit: Cardinal;

implementation

var
  GProgrammarbeitTiefe: Integer = 0;
  GLetzteProgrammarbeit: Cardinal = 0;

constructor TTabellenLeerlauf.Create(AIntervallMs, AMinimiertMs: Cardinal);
begin
  inherited Create;
  FLeerlaufMs := AIntervallMs;
  FMinimiertMs := AMinimiertMs;
  FLetzteAktivitaet := 0;
  FMinimiertSeit := 0;
  FGeschlossen := False;
end;

procedure TTabellenLeerlauf.Starte(AJetzt: Cardinal);
begin
  FLetzteAktivitaet := AJetzt;
  FMinimiertSeit := 0;
  FGeschlossen := False;
end;

procedure TTabellenLeerlauf.BenutzerAktivitaet(AJetzt: Cardinal);
begin
  FLetzteAktivitaet := AJetzt;
  if FMinimiertSeit <> 0 then
    FMinimiertSeit := AJetzt;
end;

function TTabellenLeerlauf.SollSchliessen(AJetzt: Cardinal; AMinimiert,
  AProgrammAktiv: Boolean; ALetzteProgrammarbeit: Cardinal): Boolean;
var
  Letzte: Cardinal;
begin
  Result := False;
  if FGeschlossen then Exit;
  if AProgrammAktiv then
  begin
    { Auch waehrend eines langen Sicherungs-, Import- oder Exportlaufs
      bleibt der Leerlaufzaehler stehen. }
    FLetzteAktivitaet := AJetzt;
    if FMinimiertSeit <> 0 then
      FMinimiertSeit := AJetzt;
    Exit;
  end;
  Letzte := FLetzteAktivitaet;
  if (ALetzteProgrammarbeit <> 0) and
     (LongInt(ALetzteProgrammarbeit - Letzte) > 0) then
    Letzte := ALetzteProgrammarbeit;
  if AMinimiert then
  begin
    if FMinimiertSeit = 0 then
      FMinimiertSeit := AJetzt;
    if (ALetzteProgrammarbeit <> 0) and
       (LongInt(ALetzteProgrammarbeit - FMinimiertSeit) > 0) then
      FMinimiertSeit := ALetzteProgrammarbeit;
    Result := Cardinal(AJetzt - FMinimiertSeit) >= FMinimiertMs;
  end
  else
  begin
    FMinimiertSeit := 0;
    Result := Cardinal(AJetzt - Letzte) >= FLeerlaufMs;
  end;
end;

procedure TTabellenLeerlauf.AlsGeschlossenMarkieren;
begin
  FGeschlossen := True;
end;

procedure TTabellenLeerlauf.AlsOffenMarkieren;
begin
  FGeschlossen := False;
end;

procedure BeginneProgrammarbeit;
begin
  Inc(GProgrammarbeitTiefe);
  GLetzteProgrammarbeit := Cardinal(GetTickCount64);
end;

procedure BeendeProgrammarbeit;
begin
  if GProgrammarbeitTiefe > 0 then
    Dec(GProgrammarbeitTiefe);
  GLetzteProgrammarbeit := Cardinal(GetTickCount64);
end;

function ProgrammarbeitAktiv: Boolean;
begin
  Result := GProgrammarbeitTiefe > 0;
end;

function LetzteProgrammarbeit: Cardinal;
begin
  Result := GLetzteProgrammarbeit;
end;

end.
