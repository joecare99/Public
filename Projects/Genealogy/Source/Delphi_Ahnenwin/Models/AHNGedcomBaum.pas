unit AHNGedcomBaum;

interface

uses SysUtils, Classes, Contnrs;

type
  TGedcomKnoten = class
  private
    FLevel: Integer;
    FTag, FKennung, FWert, FOriginal: string;
    FZeilennummer: Integer;
    FOriginalUtf8: AnsiString;
    FEltern: TGedcomKnoten;
    FKind: TObjectList;
    function KindLesen(Index: Integer): TGedcomKnoten;
    function KindAnzahlLesen: Integer;
  public
    constructor Create(AEltern: TGedcomKnoten; ALevel: Integer;
      const ATag, AKennung, AWert: string);
    destructor Destroy; override;
    function Kind(const ATag: string): TGedcomKnoten;
    function Kinder(const ATag: string): TObjectList;
    function WertVon(const ATag: string): string;
    function UnterWertVon(const ATag: string): string;
    property Level: Integer read FLevel;
    property Tag: string read FTag;
    property Kennung: string read FKennung;
    property Wert: string read FWert;
    property Eltern: TGedcomKnoten read FEltern;
    property KindAnzahl: Integer read KindAnzahlLesen;
    property Zeilennummer: Integer read FZeilennummer;
    property OriginalUtf8: AnsiString read FOriginalUtf8;
    property Original: string read FOriginal;
    property Kindelemente[Index: Integer]: TGedcomKnoten read KindLesen;
  end;

  TGedcomDokument = class
  private
    FWurzel: TGedcomKnoten;
    FAlle: TObjectList;
    FObjekte: TStringList;
    procedure ParseZeile(const AText: string; const AOriginalUtf8: AnsiString;
      AZeilenNummer: Integer;
      var AStapel: TObjectList);
  public
    constructor Create;
    destructor Destroy; override;
    procedure LadeDatei(const ADatei: string);
    function Objekt(const AKennung: string): TGedcomKnoten;
    function Objekte(const ATag: string): TObjectList;
    property Wurzel: TGedcomKnoten read FWurzel;
  end;

  EGedcomSyntax = class(Exception);

implementation

uses Windows;

{$IFNDEF UNICODE}
function Utf8NachLokal(const ADaten: AnsiString): string;
const
  UngueltigeZeichenAblehnen = $00000008;
var
  Breit: WideString;
  Lokal: AnsiString;
  Anzahl: Integer;
begin
  Result := '';
  if ADaten = '' then Exit;
  Anzahl := MultiByteToWideChar(CP_UTF8, UngueltigeZeichenAblehnen,
    PAnsiChar(ADaten), Length(ADaten), nil, 0);
  if Anzahl = 0 then raise EGedcomSyntax.Create('Ungueltige UTF-8-Kodierung.');
  SetLength(Breit, Anzahl);
  if MultiByteToWideChar(CP_UTF8, UngueltigeZeichenAblehnen, PAnsiChar(ADaten),
    Length(ADaten), PWideChar(Breit), Anzahl) = 0 then RaiseLastOSError;
  Anzahl := WideCharToMultiByte(CP_ACP, 0, PWideChar(Breit), Length(Breit),
    nil, 0, nil, nil);
  if Anzahl = 0 then RaiseLastOSError;
  SetLength(Lokal, Anzahl);
  if WideCharToMultiByte(CP_ACP, 0, PWideChar(Breit), Length(Breit),
    PAnsiChar(Lokal), Anzahl, nil, nil) = 0 then RaiseLastOSError;
  Result := string(Lokal);
end;
{$ENDIF}

function Leerzeichen(const AText: string; AStart: Integer): Integer;
begin
  Result := AStart;
  while (Result <= Length(AText)) and (AText[Result] = ' ') do
    Inc(Result);
end;

constructor TGedcomKnoten.Create(AEltern: TGedcomKnoten; ALevel: Integer;
  const ATag, AKennung, AWert: string);
begin
  inherited Create;
  FEltern := AEltern;
  FLevel := ALevel;
  FTag := ATag;
  FKennung := AKennung;
  FWert := AWert;
  FKind := TObjectList.Create(False);
  if FEltern <> nil then
    FEltern.FKind.Add(Self);
end;

destructor TGedcomKnoten.Destroy;
begin
  FKind.Free;
  inherited Destroy;
end;

function TGedcomKnoten.KindLesen(Index: Integer): TGedcomKnoten;
begin
  Result := TGedcomKnoten(FKind[Index]);
end;

function TGedcomKnoten.KindAnzahlLesen: Integer;
begin
  Result := FKind.Count;
end;

function TGedcomKnoten.Kind(const ATag: string): TGedcomKnoten;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to KindAnzahl - 1 do
    if SameText(Kindelemente[I].Tag, ATag) then
    begin
      Result := Kindelemente[I];
      Exit;
    end;
end;

function TGedcomKnoten.Kinder(const ATag: string): TObjectList;
var
  I: Integer;
begin
  Result := TObjectList.Create(False);
  for I := 0 to KindAnzahl - 1 do
    if SameText(Kindelemente[I].Tag, ATag) then
      Result.Add(Kindelemente[I]);
end;

function TGedcomKnoten.WertVon(const ATag: string): string;
var
  K: TGedcomKnoten;
begin
  K := Kind(ATag);
  if K = nil then Result := '' else Result := K.Wert;
end;

function TGedcomKnoten.UnterWertVon(const ATag: string): string;
var
  I, J: Integer;
  K: TGedcomKnoten;
begin
  Result := '';
  for I := 0 to KindAnzahl - 1 do
  begin
    K := Kindelemente[I];
    if SameText(K.Tag, ATag) then
    begin
      Result := K.Wert;
      for J := 0 to K.KindAnzahl - 1 do
        Result := Result + K.Kindelemente[J].Wert;
      Exit;
    end;
  end;
end;

constructor TGedcomDokument.Create;
begin
  inherited Create;
  FWurzel := TGedcomKnoten.Create(nil, -1, '', '', '');
  FAlle := TObjectList.Create(True);
  FObjekte := TStringList.Create;
  FObjekte.Sorted := True;
  FObjekte.Duplicates := dupError;
end;

destructor TGedcomDokument.Destroy;
begin
  FObjekte.Free;
  FAlle.Free;
  FWurzel.Free;
  inherited Destroy;
end;

procedure TGedcomDokument.ParseZeile(const AText: string;
  const AOriginalUtf8: AnsiString;
  AZeilenNummer: Integer; var AStapel: TObjectList);
var
  P, Ende, Level, Index: Integer;
  Zahl, Token, Tag, Kennung, Wert: string;
  Knoten, Eltern: TGedcomKnoten;
begin
  P := 1;
  while (P <= Length(AText)) and (AText[P] >= '0') and
    (AText[P] <= '9') do
    Inc(P);
  if (P = 1) or (P > Length(AText)) or (AText[P] <> ' ') then
    raise EGedcomSyntax.CreateFmt('Zeile %d: GEDCOM-Level fehlt.',
      [AZeilenNummer]);
  Zahl := Copy(AText, 1, P - 1);
  if not TryStrToInt(Zahl, Level) then
    raise EGedcomSyntax.CreateFmt('Zeile %d: GEDCOM-Level ungueltig.',
      [AZeilenNummer]);
  if Level > AStapel.Count then
    raise EGedcomSyntax.CreateFmt(
      'Zeile %d: Level %d folgt auf Level %d.', [AZeilenNummer, Level,
      AStapel.Count - 1]);

  P := Leerzeichen(AText, P);
  Ende := P;
  while (Ende <= Length(AText)) and (AText[Ende] <> ' ') do Inc(Ende);
  Token := Copy(AText, P, Ende - P);
  if (Length(Token) > 1) and (Token[1] = '@') and
    (Token[Length(Token)] = '@') then
  begin
    Kennung := Token;
    P := Leerzeichen(AText, Ende);
    Ende := P;
    while (Ende <= Length(AText)) and (AText[Ende] <> ' ') do Inc(Ende);
    Tag := Copy(AText, P, Ende - P);
  end
  else
  begin
    Kennung := '';
    Tag := Token;
  end;
  if Tag = '' then
    raise EGedcomSyntax.CreateFmt('Zeile %d: GEDCOM-Tag fehlt.',
      [AZeilenNummer]);
  if (Kennung <> '') and FObjekte.Find(Kennung, Index) then
    raise EGedcomSyntax.CreateFmt('Zeile %d: Kennung %s ist doppelt.',
      [AZeilenNummer, Kennung]);
  if SameText(Tag, 'CONT') or SameText(Tag, 'CONC') then
  begin
    P := Ende;
    if (P <= Length(AText)) and (AText[P] = ' ') then Inc(P);
  end
  else
    P := Leerzeichen(AText, Ende);
  Wert := Copy(AText, P, Length(AText));

  if Level = 0 then Eltern := FWurzel else
    Eltern := TGedcomKnoten(AStapel[Level - 1]);
  Knoten := TGedcomKnoten.Create(Eltern, Level, Tag, Kennung, Wert);
  Knoten.FZeilennummer := AZeilenNummer;
  Knoten.FOriginal := AText;
  Knoten.FOriginalUtf8 := AOriginalUtf8;
  FAlle.Add(Knoten);
  while AStapel.Count > Level do
    AStapel.Delete(AStapel.Count - 1);
  AStapel.Add(Knoten);
  if Kennung <> '' then
    FObjekte.AddObject(Kennung, Knoten);
end;

procedure TGedcomDokument.LadeDatei(const ADatei: string);
var
  Stream: TFileStream;
  Daten: AnsiString;
  Text: string;
  Stapel: TObjectList;
  Anfang, Offset, RohAnfang, RohOffset, Size, Zeilennummer: Integer;
  RohZeile: AnsiString;
  IstUtf8: Boolean;
begin
  Stream := TFileStream.Create(ADatei, fmOpenRead or fmShareDenyNone);
  try
    Size := Stream.Size;
    if Size = 0 then
      raise EGedcomSyntax.Create('GEDCOM-Datei ist leer.');
    SetLength(Daten, Size);
    Stream.ReadBuffer(Pointer(Daten)^, Size);
  finally
    Stream.Free;
  end;
  IstUtf8 := (Size >= 3) and (Ord(Daten[1]) = $EF) and
    (Ord(Daten[2]) = $BB) and (Ord(Daten[3]) = $BF);
  if IstUtf8 then
    Daten := Copy(Daten, 4, Length(Daten));
  IstUtf8 := IstUtf8 or (Pos('1 CHAR UTF-8', Daten) > 0);
  if IstUtf8 then
    {$IFDEF UNICODE}
    Text := UTF8ToString(Daten)
    {$ELSE}
    Text := Utf8NachLokal(Daten)
    {$ENDIF}
  else
    Text := string(Daten);

  Stapel := TObjectList.Create(False);
  try
    Anfang := 1;
    Offset := 1;
    RohAnfang := 1;
    RohOffset := 1;
    Zeilennummer := 1;
    while (Offset <= Length(Text)) or (RohOffset <= Length(Daten)) do
    begin
      while (Offset <= Length(Text)) and not (Text[Offset] in [#10, #13]) do
        Inc(Offset);
      while (RohOffset <= Length(Daten)) and
        not (Daten[RohOffset] in [#10, #13]) do Inc(RohOffset);
      if Offset > Anfang then
      begin
        RohZeile := Copy(Daten, RohAnfang, RohOffset - RohAnfang);
        if not IstUtf8 then RohZeile := UTF8Encode(WideString(string(RohZeile)));
        ParseZeile(Copy(Text, Anfang, Offset - Anfang), RohZeile,
          Zeilennummer, Stapel);
      end
      else if RohOffset > RohAnfang then
        raise EGedcomSyntax.CreateFmt('Zeile %d: Zeichenkodierung ungueltig.',
          [Zeilennummer]);
      if (Offset <= Length(Text)) and (Text[Offset] = #13) then Inc(Offset);
      if (Offset <= Length(Text)) and (Text[Offset] = #10) then Inc(Offset);
      if (RohOffset <= Length(Daten)) and (Daten[RohOffset] = #13) then Inc(RohOffset);
      if (RohOffset <= Length(Daten)) and (Daten[RohOffset] = #10) then Inc(RohOffset);
      Anfang := Offset;
      RohAnfang := RohOffset;
      Inc(Zeilennummer);
    end;
  finally
    Stapel.Free;
  end;
end;

function TGedcomDokument.Objekt(const AKennung: string): TGedcomKnoten;
var
  I: Integer;
begin
  Result := nil;
  if FObjekte.Find(AKennung, I) then
    Result := TGedcomKnoten(FObjekte.Objects[I]);
end;

function TGedcomDokument.Objekte(const ATag: string): TObjectList;
var
  I: Integer;
begin
  Result := TObjectList.Create(False);
  for I := 0 to FWurzel.KindAnzahl - 1 do
    if SameText(FWurzel.Kindelemente[I].Tag, ATag) then
      Result.Add(FWurzel.Kindelemente[I]);
end;

end.
