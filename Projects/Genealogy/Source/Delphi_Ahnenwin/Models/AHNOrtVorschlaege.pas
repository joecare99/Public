unit AHNOrtVorschlaege;

interface

uses
  Classes, SysUtils;

type
  TOrtVorschlaege = class
  private
    FOrte: TStringList;
    procedure FuegeHinzu(const AOrt: string; AZaehlen: Boolean);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Leeren;
    procedure Erfasse(const AOrt: string);
    procedure Merke(const AOrt: string);
    procedure Snapshot(const AFilter: string; AVerwendeteOrte, AErgebnis: TStrings;
      AGrenze: Integer);
  end;

function NormalisiereOrtsfilter(const AText: string): string;

implementation

uses AHNOrtTechnischeStrings;

type
  TOrtEintrag = class
    Name: string;
    Suchwert: string;
    Anzahl: Integer;
  end;

function NormalisiereOrtsfilter(const AText: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(AText) do
    case AText[I] of
      #$C4, #$E4: Result := Result + 'ae';
      #$D6, #$F6: Result := Result + 'oe';
      #$DC, #$FC: Result := Result + 'ue';
      #$DF: Result := Result + 'ss';
    else
      Result := Result + AnsiLowerCase(AText[I]);
    end;
end;

constructor TOrtVorschlaege.Create;
begin
  inherited Create;
  FOrte := TStringList.Create;
  FOrte.CaseSensitive := True;
  FOrte.Sorted := True;
  FOrte.Duplicates := dupError;
end;

destructor TOrtVorschlaege.Destroy;
begin
  Leeren;
  FOrte.Free;
  inherited Destroy;
end;

procedure TOrtVorschlaege.Leeren;
var
  I: Integer;
begin
  for I := 0 to FOrte.Count - 1 do
    FOrte.Objects[I].Free;
  FOrte.Clear;
end;

procedure TOrtVorschlaege.Erfasse(const AOrt: string);
begin
  FuegeHinzu(AOrt, True);
end;

procedure TOrtVorschlaege.Merke(const AOrt: string);
begin
  FuegeHinzu(AOrt, False);
end;

procedure TOrtVorschlaege.FuegeHinzu(const AOrt: string; AZaehlen: Boolean);
var
  Name: string;
  I: Integer;
  Eintrag: TOrtEintrag;
begin
  Name := Trim(AOrt);
  if Name = '' then Exit;
  if FOrte.Find(Name, I) then
  begin
    if AZaehlen then Inc(TOrtEintrag(FOrte.Objects[I]).Anzahl);
  end
  else
  begin
    Eintrag := TOrtEintrag.Create;
    try
      Eintrag.Name := Name;
      Eintrag.Suchwert := NormalisiereOrtsfilter(Name);
      if AZaehlen then Eintrag.Anzahl := 1
      else Eintrag.Anzahl := 0;
      FOrte.AddObject(Name, Eintrag);
    except
      Eintrag.Free;
      raise;
    end;
  end;
end;

procedure TOrtVorschlaege.Snapshot(const AFilter: string;
  AVerwendeteOrte, AErgebnis: TStrings; AGrenze: Integer);
var
  Beste: TList;
  I, J: Integer;
  Filter, Ort: string;
  Eintrag, Vergleich: TOrtEintrag;
begin
  if AErgebnis = nil then
    raise Exception.Create(OrtErgebnislisteFehlt);
  if AVerwendeteOrte = AErgebnis then
    raise Exception.Create(OrtErgebnislisteMussUnabhaengigSein);
  AErgebnis.Clear;
  if AGrenze < 0 then AGrenze := 0;
  Filter := NormalisiereOrtsfilter(Trim(AFilter));
  Beste := TList.Create;
  try
    for I := 0 to FOrte.Count - 1 do
    begin
      Eintrag := TOrtEintrag(FOrte.Objects[I]);
      if (Filter <> '') and (Pos(Filter, Eintrag.Suchwert) = 0) then
        Continue;
      J := 0;
      while J < Beste.Count do
      begin
        Vergleich := TOrtEintrag(Beste[J]);
        if (Eintrag.Anzahl > Vergleich.Anzahl) or
          ((Eintrag.Anzahl = Vergleich.Anzahl) and
           (CompareStr(Eintrag.Name, Vergleich.Name) < 0)) then Break;
        Inc(J);
      end;
      if J < AGrenze then
      begin
        Beste.Insert(J, Eintrag);
        if Beste.Count > AGrenze then Beste.Delete(Beste.Count - 1);
      end;
    end;
    for I := 0 to Beste.Count - 1 do
      AErgebnis.Add(TOrtEintrag(Beste[I]).Name);
    if (Filter = '') and (AVerwendeteOrte <> nil) then
      for I := 0 to AVerwendeteOrte.Count - 1 do
      begin
        Ort := Trim(AVerwendeteOrte[I]);
        if (Ort <> '') and (AErgebnis.IndexOf(Ort) < 0) then
          AErgebnis.Add(Ort);
      end;
  finally
    Beste.Free;
  end;
end;

end.
