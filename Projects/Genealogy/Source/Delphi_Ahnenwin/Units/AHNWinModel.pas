unit AHNWinModel;

interface

type
  TAHNPersonenDatum = (apdGeburt, apdTaufe, apdTod, apdBeerdigung);
  TAHNEheDatum = (aedKirchlich, aedStandesamt, aedTrennung);
  TPersonenWochentagAbfrage =
    function(ADatum: TAHNPersonenDatum): string of object;
  TBerufRegistrieren = procedure(const ABeruf: string) of object;
  THofnameRegistrieren = procedure(const AHofname: string) of object;
  TPersonenVornamenVerlassen =
    procedure(const AVornamen: string; AEntwurfAktiv: Boolean) of object;
  TPersonenEintragVornamenVerlassen =
    procedure(const AVornamen: string) of object;

  TOrtEingabeModel = class
  private
    FQuelle: TObject;
    FWert: string;
    FPerson, FPartner: Integer;
  public
    procedure Merken(AQuelle: TObject; const AWert: string;
      APerson, APartner: Integer);
    procedure Vergessen(AQuelle: TObject);
    function GleicheEingabe(AQuelle: TObject; APerson, APartner: Integer): Boolean;
    function Abschliessen(AQuelle: TObject; const AWert: string;
      APerson, APartner: Integer; APartnerPruefen: Boolean): Boolean;
  end;

  TAHNWinModel = class
  public
    class function PersonenAlter(gebtag, gebmonat, gebjahr: string;
      stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string): string; static;
    class function WochentagName(const ADatum: AnsiString): AnsiString; static;
  end;

implementation

uses SysUtils, DateUtils;

procedure TOrtEingabeModel.Merken(AQuelle: TObject; const AWert: string;
  APerson, APartner: Integer);
begin
  FQuelle := AQuelle;
  FWert := AWert;
  FPerson := APerson;
  FPartner := APartner;
end;

procedure TOrtEingabeModel.Vergessen(AQuelle: TObject);
begin
  if FQuelle = AQuelle then FQuelle := nil;
end;

function TOrtEingabeModel.GleicheEingabe(AQuelle: TObject;
  APerson, APartner: Integer): Boolean;
begin
  Result := (FQuelle = AQuelle) and (FPerson = APerson) and
    (FPartner = APartner);
end;

function TOrtEingabeModel.Abschliessen(AQuelle: TObject; const AWert: string;
  APerson, APartner: Integer; APartnerPruefen: Boolean): Boolean;
begin
  Result := (FQuelle <> AQuelle) or (FPerson <> APerson) or
    (APartnerPruefen and (FPartner <> APartner)) or (FWert = AWert);
  FQuelle := nil;
end;

class function TAHNWinModel.PersonenAlter(gebtag, gebmonat, gebjahr: string;
  stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string): string;
var
  ok, ausTauf: Boolean;
  sT, sM, sJ: string;
  dT, dM, dJ: Integer;
begin
  Result := '';
  ausTauf := False;
  if Trim(gebjahr) = '' then
  begin
    gebtag := tauftag;
    gebmonat := taufmonat;
    gebjahr := taufjahr;
    ausTauf := True;
  end;
  sT := ''; sM := ''; sJ := '';
  ok := True;
  try
    StrToDate(gebtag + '.' + gebmonat + '.' + gebjahr);
  except
    ok := False;
  end;
  if ok then
    try
      StrToDate(sttag + '.' + stmonat + '.' + stjahr);
    except
      ok := False;
    end;
  if ok then
  begin
    dT := StrToInt(sttag) - StrToInt(gebtag);
    dM := StrToInt(stmonat) - StrToInt(gebmonat);
    dJ := StrToInt(stjahr) - StrToInt(gebjahr);
    if dT < 0 then
    begin
      Dec(dM);
      try
        dT := DaysInAMonth(StrToInt(gebjahr), StrToInt(gebmonat)) -
              StrToInt(gebtag) + StrToInt(sttag);
      except
      end;
    end;
    if dM < 0 then
    begin
      Dec(dJ);
      Inc(dM, 12);
    end;
    if dT > 0 then sT := IntToStr(dT) + ' T';
    if dM > 0 then sM := IntToStr(dM) + ' M ';
    if dJ > 0 then sJ := IntToStr(dJ) + ' J ';
    if ausTauf then
      Result := sJ
    else
      Result := sT + sM + sJ;
  end
  else
  begin
    if Trim(gebjahr) <> '' then
      if Trim(stjahr) <> '' then
        try
          Result := IntToStr(StrToInt(stjahr) - StrToInt(gebjahr)) + ' J';
        except
        end;
    if (Trim(gebtag) <> '') or (Trim(gebmonat) <> '') or
       (Trim(sttag) <> '') or (Trim(stmonat) <> '') then
      try
        Result := 'ca. ' + IntToStr(StrToInt(stjahr) - StrToInt(gebjahr)) + ' J';
      except
      end;
  end;
end;

class function TAHNWinModel.WochentagName(
  const ADatum: AnsiString): AnsiString;
var
  Datum: TDateTime;
begin
  Result := '';
  try
    Datum := StrToDate(ADatum);
  except
    Exit;
  end;
  case DayOfWeek(Datum) of
    1: Result := 'So';
    2: Result := 'Mo';
    3: Result := 'Di';
    4: Result := 'Mi';
    5: Result := 'Do';
    6: Result := 'Fr';
    7: Result := 'Sa';
  end;
end;

end.
