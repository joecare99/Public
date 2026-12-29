unit AHW52PersonEditViewModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TAHW52PersonEditViewModel = class
  private
    FElternSprung: array[0..3] of LongInt;
    FVerbindungsSprung: array of LongInt;
    FKinderSprung: array of LongInt;
  public
    procedure Leeren;
    procedure ElternSprungLeeren;
    procedure SetzeElternSprung(AIndex: Integer; ANummer: LongInt);
    function ElternSprung(AIndex: Integer; out ANummer: LongInt): Boolean;
    procedure VerbindungsSprungLeeren;
    procedure SetzeVerbindungsSprung(AZeile: Integer; ANummer: LongInt);
    function VerbindungsSprung(AZeile: Integer;
      out ANummer: LongInt): Boolean;
    procedure KinderSprungLeeren;
    procedure SetzeKinderSprung(AZeile: Integer; ANummer: LongInt);
    function KinderSprung(AZeile: Integer; out ANummer: LongInt): Boolean;
    function VerbindungsAnzahl: Integer;
    function KinderAnzahl: Integer;
  end;

implementation

procedure TAHW52PersonEditViewModel.Leeren;
begin
  ElternSprungLeeren;
  VerbindungsSprungLeeren;
  KinderSprungLeeren;
end;

procedure TAHW52PersonEditViewModel.ElternSprungLeeren;
begin
  FillChar(FElternSprung, SizeOf(FElternSprung), 0);
end;

procedure TAHW52PersonEditViewModel.SetzeElternSprung(AIndex: Integer;
  ANummer: LongInt);
begin
  if (AIndex < Low(FElternSprung)) or (AIndex > High(FElternSprung)) then Exit;
  if ANummer > 0 then FElternSprung[AIndex] := ANummer
  else FElternSprung[AIndex] := 0;
end;

function TAHW52PersonEditViewModel.ElternSprung(AIndex: Integer;
  out ANummer: LongInt): Boolean;
begin
  ANummer := 0;
  if (AIndex < Low(FElternSprung)) or (AIndex > High(FElternSprung)) then
    Exit(False);
  if FElternSprung[AIndex] <= 0 then Exit(False);
  ANummer := FElternSprung[AIndex];
  Result := True;
end;

procedure TAHW52PersonEditViewModel.VerbindungsSprungLeeren;
begin
  SetLength(FVerbindungsSprung, 0);
end;

procedure TAHW52PersonEditViewModel.SetzeVerbindungsSprung(AZeile: Integer;
  ANummer: LongInt);
begin
  if AZeile < 0 then Exit;
  if AZeile >= Length(FVerbindungsSprung) then
    SetLength(FVerbindungsSprung, AZeile + 1);
  if ANummer > 0 then FVerbindungsSprung[AZeile] := ANummer
  else FVerbindungsSprung[AZeile] := 0;
end;

function TAHW52PersonEditViewModel.VerbindungsSprung(AZeile: Integer;
  out ANummer: LongInt): Boolean;
begin
  ANummer := 0;
  if (AZeile < 0) or (AZeile >= Length(FVerbindungsSprung)) then Exit(False);
  if FVerbindungsSprung[AZeile] <= 0 then Exit(False);
  ANummer := FVerbindungsSprung[AZeile];
  Result := True;
end;

procedure TAHW52PersonEditViewModel.KinderSprungLeeren;
begin
  SetLength(FKinderSprung, 0);
end;

procedure TAHW52PersonEditViewModel.SetzeKinderSprung(AZeile: Integer;
  ANummer: LongInt);
begin
  if AZeile < 0 then Exit;
  if AZeile >= Length(FKinderSprung) then
    SetLength(FKinderSprung, AZeile + 1);
  if ANummer > 0 then FKinderSprung[AZeile] := ANummer
  else FKinderSprung[AZeile] := 0;
end;

function TAHW52PersonEditViewModel.KinderSprung(AZeile: Integer;
  out ANummer: LongInt): Boolean;
begin
  ANummer := 0;
  if (AZeile < 0) or (AZeile >= Length(FKinderSprung)) then Exit(False);
  if FKinderSprung[AZeile] <= 0 then Exit(False);
  ANummer := FKinderSprung[AZeile];
  Result := True;
end;

function TAHW52PersonEditViewModel.VerbindungsAnzahl: Integer;
begin
  Result := Length(FVerbindungsSprung);
end;

function TAHW52PersonEditViewModel.KinderAnzahl: Integer;
begin
  Result := Length(FKinderSprung);
end;

end.
