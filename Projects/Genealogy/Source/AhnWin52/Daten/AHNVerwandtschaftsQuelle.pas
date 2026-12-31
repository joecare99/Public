unit AHNVerwandtschaftsQuelle;

{$mode objfpc}{$H+}
{$codepage utf8}

{ Speichergestuetzte Quelle fuer die Verwandtschaftspruefung. Die Referenz
  verwendet dafuer die BDE-Tabellen tblPersonen7/tblEhen4; der Port liest
  AWD.DB und MRG.DB einmalig in diese Arrays und bildet die Cursor-Semantik
  der Referenz nach. }

interface

uses
  AHNVerwandtschaftsPruefung;

type
  TAHW52VerwandtschaftsPerson = record
    Nummer, Vater, Mutter: Integer;
  end;
  TAHW52VerwandtschaftsPersonen = array of TAHW52VerwandtschaftsPerson;

  TAHW52VerwandtschaftsEhe = record
    Nummer, Epnum: Integer;
  end;
  TAHW52VerwandtschaftsEhen = array of TAHW52VerwandtschaftsEhe;

  TAHW52VerwandtschaftsQuelle = class(TVerwandtschaftsQuelle)
  private
    FPersonen: TAHW52VerwandtschaftsPersonen;
    FEhen: TAHW52VerwandtschaftsEhen;
    FVerbindungIndex: Integer;
    FVerbindungAktiv: Boolean;
  public
    constructor Create(const APersonen: TAHW52VerwandtschaftsPersonen;
      const AEhen: TAHW52VerwandtschaftsEhen);
    procedure Oeffne; override;
    function SuchePerson(ANummer: Integer;
      out APerson: TVerwandtschaftPerson): Boolean; override;
    function SucheVerbindungen(ANummer: Integer): Boolean; override;
    function VerbindungVerfuegbar: Boolean; override;
    function VerbindungsPerson: Integer; override;
    function VerbindungsPartner: Integer; override;
    procedure NaechsteVerbindung; override;
  end;

implementation

constructor TAHW52VerwandtschaftsQuelle.Create(
  const APersonen: TAHW52VerwandtschaftsPersonen;
  const AEhen: TAHW52VerwandtschaftsEhen);
begin
  inherited Create;
  FPersonen := APersonen;
  FEhen := AEhen;
  FVerbindungIndex := -1;
  FVerbindungAktiv := False;
end;

procedure TAHW52VerwandtschaftsQuelle.Oeffne;
begin
  { Die Daten liegen bereits vollstaendig im Speicher. }
end;

function TAHW52VerwandtschaftsQuelle.SuchePerson(ANummer: Integer;
  out APerson: TVerwandtschaftPerson): Boolean;
var
  I: Integer;
begin
  Result := False;
  APerson.Nummer := 0;
  APerson.Vater := 0;
  APerson.Mutter := 0;
  for I := 0 to High(FPersonen) do
    if FPersonen[I].Nummer = ANummer then
    begin
      APerson.Nummer := FPersonen[I].Nummer;
      APerson.Vater := FPersonen[I].Vater;
      APerson.Mutter := FPersonen[I].Mutter;
      Result := True;
      Exit;
    end;
end;

function TAHW52VerwandtschaftsQuelle.SucheVerbindungen(
  ANummer: Integer): Boolean;
var
  I: Integer;
begin
  FVerbindungIndex := -1;
  FVerbindungAktiv := False;
  for I := 0 to High(FEhen) do
    if FEhen[I].Nummer = ANummer then
    begin
      FVerbindungIndex := I;
      FVerbindungAktiv := True;
      Break;
    end;
  Result := FVerbindungAktiv;
end;

function TAHW52VerwandtschaftsQuelle.VerbindungVerfuegbar: Boolean;
begin
  Result := FVerbindungAktiv and (FVerbindungIndex >= 0) and
    (FVerbindungIndex <= High(FEhen));
end;

function TAHW52VerwandtschaftsQuelle.VerbindungsPerson: Integer;
begin
  if VerbindungVerfuegbar then
    Result := FEhen[FVerbindungIndex].Nummer
  else
    Result := 0;
end;

function TAHW52VerwandtschaftsQuelle.VerbindungsPartner: Integer;
begin
  if VerbindungVerfuegbar then
    Result := FEhen[FVerbindungIndex].Epnum
  else
    Result := 0;
end;

procedure TAHW52VerwandtschaftsQuelle.NaechsteVerbindung;
begin
  if not FVerbindungAktiv then Exit;
  Inc(FVerbindungIndex);
  if FVerbindungIndex > High(FEhen) then
  begin
    FVerbindungAktiv := False;
    FVerbindungIndex := -1;
  end;
end;

end.
