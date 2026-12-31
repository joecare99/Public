unit AHNGedcomProtokoll;

interface

uses Windows, SysUtils, Classes, Contnrs, AHNGedcomBaum;

type
  TGedcomProtokoll = class
  private
    FEintraege: TObjectList;
    FDokument: TGedcomDokument;
    FAbbruch: string;
    procedure PruefeKnoten(AKnoten: TGedcomKnoten);
    procedure PruefeZeichen(AKnoten: TGedcomKnoten);
    procedure PruefeAnsiZeichen(AKnoten: TGedcomKnoten);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Hinweis(AKnoten: TGedcomKnoten; const AGrund: string);
    procedure PruefeDokument(ADokument: TGedcomDokument);
    procedure ZeichenverlustPruefen(ADokument: TGedcomDokument);
    procedure Abbruch(const AGrund: string);
    function Speichern(const AQuelldatei: string): string;
    property Eintraege: TObjectList read FEintraege;
  end;

implementation

uses AHNGedcomModell;

type
  TProtokollEintrag = class
    Knoten: TGedcomKnoten;
    Grund: string;
  end;

function IstEines(const ATag, AListe: string): Boolean;
begin
  Result := Pos('|' + UpperCase(ATag) + '|', '|' + AListe + '|') > 0;
end;

function IstErstesEreignisZielfeld(AQuelle, AKnoten: TGedcomKnoten): Boolean;
var
  I: Integer;
  K: TGedcomKnoten;
begin
  Result := True;
  for I := 0 to AQuelle.KindAnzahl - 1 do
  begin
    K := AQuelle.Kindelemente[I];
    if K = AKnoten then Exit;
    if SameText(EreignisZielfeld(K.Tag), EreignisZielfeld(AKnoten.Tag)) then
    begin
      Result := False;
      Exit;
    end;
  end;
end;

constructor TGedcomProtokoll.Create;
begin
  inherited Create;
  FEintraege := TObjectList.Create(True);
end;

destructor TGedcomProtokoll.Destroy;
begin
  FEintraege.Free;
  inherited Destroy;
end;

procedure TGedcomProtokoll.Hinweis(AKnoten: TGedcomKnoten; const AGrund: string);
var
  E: TProtokollEintrag;
begin
  if AKnoten = nil then Exit;
  E := TProtokollEintrag.Create;
  E.Knoten := AKnoten;
  E.Grund := AGrund;
  FEintraege.Add(E);
end;

procedure TGedcomProtokoll.PruefeKnoten(AKnoten: TGedcomKnoten);
var
  I: Integer;
  K, Ziel, Bezug: TGedcomKnoten;
  ElternTag, Tag: string;
  Bekannt, HatBezug: Boolean;
  J: Integer;
begin
  for I := 0 to AKnoten.KindAnzahl - 1 do
  begin
    K := AKnoten.Kindelemente[I];
    Tag := UpperCase(K.Tag);
    ElternTag := UpperCase(AKnoten.Tag);
    Bekannt := True;
    if K.Level = 0 then
    begin
      if IstEines(Tag, 'HEAD|SOUR|NOTE|_LOC') then
        Hinweis(K, 'Dieser Datensatz wird nur auszugsweise ausgewertet.')
      else if not IstEines(Tag, 'INDI|FAM|TRLR') then
        Hinweis(K, 'Dieser Datensatz wird nicht importiert.');
      if not IstEines(Tag, 'INDI|FAM') then Continue;
    end
    else if (K.Level = 1) and (ElternTag = 'INDI') then
    begin
      Bekannt := IstEreignis(Tag) or IstEines(Tag,
        'NAME|SEX|FAMC|FAMS|ALIA|AKA|SOUR|NOTE|ADDR|UID|_UID|CHAN|TITL|PROP|REFN|RELI|_RUFNAME|ASSO|NCHI|NMR');
      if (Tag = 'ADDR') or (IstEreignis(Tag) and
        not IstEines(Tag, 'BIRT|BAPM|BAP|CHR|DEAT|BURI|CREM|RESI|OCCU|ADOP')) then
        Hinweis(K, 'Angabe wird als Text und nicht vollstaendig in Tabellenfeldern abgelegt.');
      if (Tag = 'RESI') and ((K.Kind('DATE') <> nil) or (K.Kind('ADDR') <> nil)) then
        Hinweis(K, 'Zeitraum oder Adresse des Wohnorts wird als Text abgelegt.');
      if (Tag = 'SEX') and not IstEines(UpperCase(Trim(K.Wert)), 'M|F|W|U|X') then
        Hinweis(K, 'Geschlechtsangabe ist nicht eindeutig abbildbar.');
      if (Tag = 'NAME') and (K = AKnoten.Kind('NAME')) and
        (K.WertVon('SURN') = '') and (Pos('/', K.Wert) = 0) then
        Hinweis(K, 'Name ohne SURN oder Schraegstriche wird moeglicherweise nicht uebernommen.');
      if (Tag = 'FAMC') and (K <> AKnoten.Kind(Tag)) then
      begin
        Hinweis(K, 'Mehrfache Angabe kann ein zuvor gefuelltes Feld ersetzen.');
      end
      else if IstEines(Tag, 'BIRT|BAPM|BAP|CHR|DEAT|BURI|CREM|RESI|OCCU') and
        not IstErstesEreignisZielfeld(AKnoten, K) then
      begin
        Hinweis(K, 'Erste nichtleere Angabe bleibt im Personenfeld; weitere ' +
          'Ereignisangaben werden im Kommentar erhalten.');
      end;
      if IstEines(Tag, 'BIRT|BAPM|BAP|CHR|DEAT|BURI|CREM|RESI') and
        (Trim(K.Wert) <> '') and not SameText(Trim(K.Wert), 'Y') then
        Hinweis(K, 'Der Ereigniswert wird nicht ins Fachfeld, aber in den ' +
          'sichtbaren Kommentar uebernommen.');
      if IstEines(Tag, 'BIRT|BAPM|BAP|CHR|DEAT|BURI|CREM') and
        SameText(Trim(K.Wert), 'Y') and (K.Kind('DATE') = nil) and
        (K.Kind('PLAC') = nil) then
        Hinweis(K, 'Ereignis ohne Datum oder Ort wird nicht im Personenfeld abgebildet.');
      if (Tag = 'ADOP') and (K.Kind('FAMC') = nil) then
        Hinweis(K, 'Adoptionsereignis ohne Familienverweis wird nicht zugeordnet.');
      if IstEines(Tag, 'NCHI|NMR') then
        Hinweis(K, 'Angabe bleibt im sichtbaren Kommentar; kein Personenfeld.');
      if Tag = 'ASSO' then
      begin
        Ziel := FDokument.Objekt(K.Wert);
        if (Ziel <> nil) and SameText(Ziel.Tag, 'INDI') and
          (Ziel.Kind('NAME') <> nil) then
          Hinweis(K, 'Bezugsperson und Beziehungstext werden im sichtbaren ' +
            'Kommentar erhalten; keine Datenbankbeziehung.')
        else
          Hinweis(K, 'Personenverweis nicht aufloesbar oder nicht als Person ' +
            'darstellbar; siehe Originalzeile im Protokoll.');
      end;
    end
    else if (K.Level = 1) and (ElternTag = 'FAM') then
    begin
      Bekannt := IstEines(Tag, 'HUSB|WIFE|CHIL|SOUR|NOTE|ADDR|MARR|DIV|DIVF|RESI');
      if IstEreignis(Tag) and not Bekannt then
      begin
        Hinweis(K, 'Familienereignis wird nur teilweise ausgewertet.');
        Continue;
      end;
      if IstEines(Tag, 'RESI|ADDR') then
        Hinweis(K, 'Familienangabe wird als Text bei aufloesbaren Partnern abgelegt.');
      if IstEines(Tag, 'MARR|DIV|DIVF') and (K <> AKnoten.Kind(Tag)) then
        Hinweis(K, 'Mehrfache Partnerschaftsangabe kann ein Feld ersetzen.');
      if IstEines(Tag, 'MARR|DIV|DIVF') and
        ((FDokument.Objekt(AKnoten.WertVon('HUSB')) = nil) or
         (FDokument.Objekt(AKnoten.WertVon('WIFE')) = nil)) then
        Hinweis(K, 'Partnerschaftsangaben erfordern zwei aufloesbare Partner.');
    end
    else if IstEreignis(ElternTag) then
    begin
      Bekannt := IstEines(Tag, 'TYPE|DATE|PLAC|RELI|NOTE|SOUR|FAMC') or
        ((Tag = 'ADDR') and (ElternTag = 'RESI')) or
        ((Tag = 'CAUS') and (ElternTag = 'DEAT') and
         (AKnoten.Level = 1) and (AKnoten.Eltern <> nil) and
         SameText(AKnoten.Eltern.Tag, 'INDI'));
      if (Tag = 'TYPE') and (IstEines(ElternTag,
        'BIRT|BAPM|BAP|CHR|DEAT|BURI|CREM|RESI|OCCU|DIV|DIVF') or
        ((ElternTag = 'MARR') and not SameText(Trim(K.Wert), 'CIVIL'))) then
        Hinweis(K, 'Ereignistyp wird nicht vollstaendig als Fachfeld gespeichert.');
    end
    else if ElternTag = 'NAME' then
      Bekannt := IstEines(Tag, 'TYPE|SURN|GIVN|NPFX|SPFX|NSFX|NOTE|SOUR|CONT|CONC') or
        (IstEines(Tag, '_RUFNAME|NICK') and (AKnoten.Level = 1) and
         (AKnoten.Eltern <> nil) and SameText(AKnoten.Eltern.Tag, 'INDI'))
    else if ElternTag = 'PLAC' then
      Bekannt := IstEines(Tag, 'FORM|_LOC|_GOV|MAP|NOTE|SOUR')
    else if ElternTag = 'MAP' then
      Bekannt := IstEines(Tag, 'LATI|LONG')
    else if ElternTag = 'ADDR' then
      Bekannt := IstEines(Tag, 'CONT|CONC|ADR1|ADR2|ADR3|POST|CITY|STAE|CTRY')
    else if ElternTag = 'SOUR' then
      Bekannt := IstEines(Tag, 'PAGE|CONT|CONC')
    else if ElternTag = 'FAMC' then
      Bekannt := IstEines(Tag, 'PEDI|ADOP|NOTE|SOUR')
    else if ElternTag = 'ASSO' then
      Bekannt := IstEines(Tag, 'RELA|NOTE')
    else if IstEines(ElternTag, 'NCHI|NMR') then
      Bekannt := IstEines(Tag, 'NOTE|SOUR|CONT|CONC|DATE|PLAC')
    else if ElternTag = 'CHAN' then
      Bekannt := IstEines(Tag, 'DATE|TIME|CONT|CONC')
    else if ElternTag = 'DATE' then
      Bekannt := IstEines(Tag, 'TIME|CONT|CONC')
    else if IstEines(ElternTag, 'NICK|_RUFNAME|CAUS') then
      Bekannt := IstEines(Tag, 'CONT|CONC|NOTE|SOUR')
    else if IstEines(ElternTag, 'NOTE|PAGE|ADR1|ADR2|ADR3|POST|CITY|STAE|CTRY') then
      Bekannt := IstEines(Tag, 'CONT|CONC')
    else if IstEines(ElternTag, 'UID|_UID|TITL|PROP|REFN|RELI') then
      Bekannt := IstEines(Tag, 'CONT|CONC')
    else
      Bekannt := False;
    if not Bekannt then
    begin
      Hinweis(K, 'Tag oder Unterstruktur wird nicht vollstaendig uebernommen.');
      Continue;
    end;
    if (K <> AKnoten.Kind(Tag)) and
      (((ElternTag = 'INDI') and (Tag = 'SEX')) or
       ((ElternTag = 'FAM') and IstEines(Tag, 'HUSB|WIFE')) or
       (IstEreignis(ElternTag) and IstEines(Tag, 'TYPE|DATE|PLAC|RELI|FAMC|ADDR')) or
       ((ElternTag = 'NAME') and IstEines(Tag, 'SURN|GIVN')) or
       ((ElternTag = 'PLAC') and IstEines(Tag, 'FORM|_LOC|_GOV|MAP')) or
       ((ElternTag = 'ADDR') and IstEines(Tag, 'ADR1|ADR2|ADR3|POST|CITY|STAE|CTRY')) or
       ((ElternTag = 'CHAN') and IstEines(Tag, 'DATE|TIME'))) then
      Hinweis(K, 'Mehrfache Unterstruktur wird nur einmal ausgewertet.');
    if (ElternTag = 'NAME') and IstEines(Tag, 'SURN|GIVN') and
      (AKnoten.Eltern <> nil) and (AKnoten.Eltern.Tag = 'INDI') and
      (AKnoten <> AKnoten.Eltern.Kind('NAME')) then
      Hinweis(K, 'Unterfeld eines weiteren Namens wird nicht gesondert uebernommen.');
    if IstEines(Tag, 'FAMC|FAMS|HUSB|WIFE|CHIL|ALIA') and
      (Length(K.Wert) > 2) and (K.Wert[1] = '@') then
    begin
      Ziel := FDokument.Objekt(K.Wert);
      if (Ziel = nil) or
        (IstEines(Tag, 'FAMC|FAMS') and not SameText(Ziel.Tag, 'FAM')) or
        (IstEines(Tag, 'HUSB|WIFE|CHIL|ALIA') and not SameText(Ziel.Tag, 'INDI')) then
        Hinweis(K, 'Verweis kann nicht aufgeloest werden.')
      else if (Tag = 'CHIL') and (ElternTag = 'FAM') then
      begin
        HatBezug := False;
        for J := 0 to Ziel.KindAnzahl - 1 do
        begin
          Bezug := Ziel.Kindelemente[J];
          if SameText(Bezug.Tag, 'FAMC') and
            SameText(Bezug.Wert, AKnoten.Kennung) then HatBezug := True;
        end;
        if not HatBezug then
          Hinweis(K, 'Kindverweis ohne passenden FAMC-Verweis wird nicht zugeordnet.');
      end
      else if (Tag = 'FAMS') and (ElternTag = 'INDI') and
        not SameText(Ziel.WertVon('HUSB'), AKnoten.Kennung) and
        not SameText(Ziel.WertVon('WIFE'), AKnoten.Kennung) then
        Hinweis(K, 'Partnerverweis ohne passenden HUSB- oder WIFE-Eintrag wird nicht zugeordnet.')
      else if (Tag = 'FAMC') and (ElternTag = 'INDI') and
        (K.WertVon('PEDI') <> '') and
        not IstEines(UpperCase(K.WertVon('PEDI')), 'BIRTH|ADOPTED|ADOPTION') then
      begin
        Hinweis(K.Kind('PEDI'), 'Beziehungsart wird wie leibliche Abstammung behandelt.');
      end;
    end;
    PruefeKnoten(K);
  end;
end;

procedure TGedcomProtokoll.PruefeDokument(ADokument: TGedcomDokument);
begin
  FDokument := ADokument;
  PruefeKnoten(ADokument.Wurzel);
  PruefeAnsiZeichen(ADokument.Wurzel);
end;

procedure TGedcomProtokoll.PruefeAnsiZeichen(AKnoten: TGedcomKnoten);
var
  I: Integer;
  Verlust: Boolean;
  {$IFDEF UNICODE}
  Ersatz: BOOL;
  {$ENDIF}
begin
  Verlust := False;
  if AKnoten.Zeilennummer > 0 then
  begin
    {$IFDEF UNICODE}
    Ersatz := False;
    Verlust := (AKnoten.Original <> '') and
      ((WideCharToMultiByte(GetACP, WC_NO_BEST_FIT_CHARS,
        PWideChar(AKnoten.Original), Length(AKnoten.Original),
        nil, 0, nil, @Ersatz) = 0) or Ersatz);
    {$ELSE}
    Verlust := UTF8Encode(WideString(AKnoten.Original)) <> AKnoten.OriginalUtf8;
    {$ENDIF}
  end;
  if Verlust then
    Hinweis(AKnoten, 'Zeichen koennen nicht in der lokalen Windows-Codepage dargestellt werden.');
  for I := 0 to AKnoten.KindAnzahl - 1 do
    PruefeAnsiZeichen(AKnoten.Kindelemente[I]);
end;

procedure TGedcomProtokoll.PruefeZeichen(AKnoten: TGedcomKnoten);
var I: Integer;
begin
  for I := 1 to Length(AKnoten.OriginalUtf8) do
    if Ord(AKnoten.OriginalUtf8[I]) >= 128 then
    begin
      Hinweis(AKnoten, 'Zeichen koennen durch die BDE-Tabellenkonvertierung veraendert sein.');
      Break;
    end;
  for I := 0 to AKnoten.KindAnzahl - 1 do PruefeZeichen(AKnoten.Kindelemente[I]);
end;

procedure TGedcomProtokoll.ZeichenverlustPruefen(ADokument: TGedcomDokument);
begin
  PruefeZeichen(ADokument.Wurzel);
end;

procedure TGedcomProtokoll.Abbruch(const AGrund: string);
begin
  FAbbruch := AGrund;
end;

function TGedcomProtokoll.Speichern(const AQuelldatei: string): string;
var
  Ordner, Name: string;
  Handle: THandle;
  Stream: THandleStream;
  I, N: Integer;
  E: TProtokollEintrag;

  procedure Bytes(const S: AnsiString);
  begin
    if Length(S) > 0 then Stream.WriteBuffer(S[1], Length(S));
  end;
  procedure Zeile(const S: string);
  begin
    Bytes(UTF8Encode(WideString(S)) + #13#10);
  end;
  procedure Original(AKnoten: TGedcomKnoten);
  var J: Integer;
  begin
    Bytes(AnsiString(IntToStr(AKnoten.Zeilennummer) + ': ') +
      AKnoten.OriginalUtf8 + #13#10);
    for J := 0 to AKnoten.KindAnzahl - 1 do Original(AKnoten.Kindelemente[J]);
  end;
  procedure GesamteQuelle;
  var
    Datei: TFileStream;
    Daten, S: AnsiString;
    Anfang, P, Nummer, J: Integer;
    Sicher: AnsiString;
    Utf8: Boolean;
  begin
    Datei := TFileStream.Create(AQuelldatei, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Daten, Datei.Size);
      if Length(Daten) > 0 then Datei.ReadBuffer(Daten[1], Length(Daten));
    finally
      Datei.Free;
    end;
    Utf8 := (Copy(Daten, 1, 3) = #$EF#$BB#$BF) or
      (Pos('1 CHAR UTF-8', Daten) > 0);
    if Copy(Daten, 1, 3) = #$EF#$BB#$BF then Delete(Daten, 1, 3);
    Anfang := 1;
    P := 1;
    Nummer := 1;
    while P <= Length(Daten) do
    begin
      while (P <= Length(Daten)) and not (Daten[P] in [#13, #10]) do Inc(P);
      S := Copy(Daten, Anfang, P - Anfang);
      if not Utf8 then
        S := UTF8Encode(WideString(string(S)))
      else if (S <> '') and
        (MultiByteToWideChar(CP_UTF8, $00000008, PAnsiChar(S),
          Length(S), nil, 0) = 0) then
      begin
        Sicher := '';
        for J := 1 to Length(S) do
          if Ord(S[J]) < 128 then Sicher := Sicher + S[J]
          else Sicher := Sicher + AnsiString('\x' + IntToHex(Ord(S[J]), 2));
        S := Sicher;
      end;
      Bytes(AnsiString(IntToStr(Nummer) + ': ') + S + #13#10);
      if (P <= Length(Daten)) and (Daten[P] = #13) then Inc(P);
      if (P <= Length(Daten)) and (Daten[P] = #10) then Inc(P);
      Anfang := P;
      Inc(Nummer);
    end;
  end;
  function Kontext(AKnoten: TGedcomKnoten): string;
  begin
    while (AKnoten.Eltern <> nil) and (AKnoten.Level > 0) do
      AKnoten := AKnoten.Eltern;
    Result := AKnoten.Tag;
    if AKnoten.Kennung <> '' then Result := Result + ' ' + AKnoten.Kennung;
  end;
begin
  Ordner := GetEnvironmentVariable('LOCALAPPDATA');
  if Ordner = '' then Ordner := GetEnvironmentVariable('TEMP');
  if Ordner = '' then raise Exception.Create('Kein Protokollverzeichnis verfuegbar.');
  Ordner := IncludeTrailingPathDelimiter(Ordner) + 'Ahnenwin\Importprotokolle';
  if not ForceDirectories(Ordner) then
    raise Exception.Create('Protokollverzeichnis kann nicht angelegt werden: ' + Ordner);
  Name := ChangeFileExt(ExtractFileName(AQuelldatei), '') + '_Import_' +
    FormatDateTime('yyyymmdd_hhnnss', Now);
  for N := 0 to 999 do
  begin
    Result := IncludeTrailingPathDelimiter(Ordner) + Name;
    if N > 0 then Result := Result + '_' + IntToStr(N);
    Result := Result + '.txt';
    Handle := CreateFile(PChar(Result), GENERIC_WRITE, FILE_SHARE_READ, nil,
      CREATE_NEW, FILE_ATTRIBUTE_NORMAL, 0);
    if Handle <> INVALID_HANDLE_VALUE then Break;
    if (GetLastError <> ERROR_FILE_EXISTS) and
      (GetLastError <> ERROR_ALREADY_EXISTS) then RaiseLastOSError;
  end;
  if Handle = INVALID_HANDLE_VALUE then
    raise Exception.Create('Keine freie Protokolldatei verfuegbar.');
  Stream := THandleStream.Create(Handle);
  try
    Bytes(#$EF#$BB#$BF);
    Zeile('GEDCOM-Importprotokoll');
    Zeile('Datei: ' + AQuelldatei);
    Zeile('Erstellt: ' + DateTimeToStr(Now));
    Zeile('Hinweise: ' + IntToStr(FEintraege.Count));
    Zeile('Originalzeilen mit Zeilennummern; auch teilweise uebernommene Angaben pruefen.');
    if FAbbruch <> '' then
    begin
      Zeile('');
      Zeile('IMPORT ABGEBROCHEN: ' + FAbbruch);
      Zeile('Der Import kann bereits Daten veraendert haben. Vollstaendige Quelle zur Kontrolle:');
      GesamteQuelle;
    end;
    for I := 0 to FEintraege.Count - 1 do
    begin
      E := TProtokollEintrag(FEintraege[I]);
      Zeile('');
      Zeile('[' + Kontext(E.Knoten) + ', Zeile ' +
        IntToStr(E.Knoten.Zeilennummer) + '] ' + E.Grund);
      Original(E.Knoten);
    end;
  finally
    Stream.Free;
    CloseHandle(Handle);
  end;
end;

end.
