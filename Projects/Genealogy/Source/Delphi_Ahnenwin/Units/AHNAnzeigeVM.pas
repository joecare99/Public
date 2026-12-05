unit AHNAnzeigeVM;

{-------------------------------------------------------------------------------
  AHNAnzeigeVM (formerly Unit1) - ViewModel der Personenanzeige (TForm1).

  Die Funktionen dieser Unit bereiten die Sichtdaten der Personenanzeige auf:
  Auswahl der Aktionen, Kommentar-Markierung, Verbindungstexte, Elternzeile,
  Geburts-/Sterbe-Marker und das Alter bei der Eheschliessung. Sie sind rein,
  enthalten keine Forms und keine BDE-Zugriffe und sind darum ohne UI per
  DUnit testbar (Tests\TestAnzeige.pas).

  Die View bleibt in AHNHauptfenster.pas: TForm1.anzeigen (005D42BC) und die
  von ihr gerufenen Teilschritte setzen die Ergebnisse in die Controls. Das
  Model bleibt DataModule2; die fachliche Altersrechnung liegt bereits im
  Service AHNHelpers (005D3A70). Historische Adressen und Besonderheiten
  werden nicht veraendert.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, AHNViewModel, AHNHelpers;

type
  TAnzeigeViewModel = class(TViewModelBase)
  public
    { 005D42EC/005D42FC: neu1 und schen1 nur bei ausgewaehlter Person. }
    class function IstPersonAusgewaehlt(ANummer: Integer): Boolean; static;
    { Ein Kommentar wird in Label20 mit "T" markiert. }
    class function KommentarMarker(const AKommentar: AnsiString): AnsiString; static;
    { Label6 der Verbindungsliste. }
    class function VerbindungenText(ANAnzahl: Integer): AnsiString; static;
    { "o-o" bzw. "oo" bei Ehes - die im Original korrigierte Invertierung. }
    class function VerbindungsKennung(const AVerbind: AnsiString): AnsiString; static;
    { Spalte 3 der Verbindungsliste: Geburts- oder Taufjahr. }
    class function GeburtsMarker(const AGebjahr, ATaufjahr: AnsiString): AnsiString; static;
    { Spalte 4 der Verbindungsliste: Sterbe- oder Beerdigungsjahr. }
    class function TodesMarker(const ASttag, ASmonat, ASjahr,
      ABegtag, ABegmonat, ABegjahr: AnsiString): AnsiString; static;
    { Edit1/Edit2 der Eltern: Nummer sechsstellig rechtsbuendig. }
    class function ElternZeile(ANummer: Integer; const AName,
      AVornamen: AnsiString): AnsiString; static;
    { 005D3A70: Alter bei der Eheschliessung, delegiert an den Service. }
    class function PersonenAlter(const AGebtag, AGebmonat, AGebjahr,
      AStjahr, AStmonat, ASttag, ATaufjahr, ATaufmonat,
      ATauftag: AnsiString): AnsiString; static;
  end;

implementation

class function TAnzeigeViewModel.IstPersonAusgewaehlt(ANummer: Integer): Boolean;
begin
  Result := ANummer > 0;
end;

class function TAnzeigeViewModel.KommentarMarker(
  const AKommentar: AnsiString): AnsiString;
begin
  if Trim(AKommentar) <> '' then
    Result := 'T'
  else
    Result := '';
end;

class function TAnzeigeViewModel.VerbindungenText(ANAnzahl: Integer): AnsiString;
begin
  if ANAnzahl = 0 then
    Result := 'Keine Verbindung'
  else if ANAnzahl = 1 then
    Result := '1 Verbindung'
  else
    Result := IntToStr(ANAnzahl) + ' Verbindungen';
end;

class function TAnzeigeViewModel.VerbindungsKennung(
  const AVerbind: AnsiString): AnsiString;
begin
  if Pos('Ehes', AVerbind) > 0 then
    Result := 'oo'
  else
    Result := 'o-o';
end;

class function TAnzeigeViewModel.GeburtsMarker(const AGebjahr,
  ATaufjahr: AnsiString): AnsiString;
begin
  if Trim(AGebjahr) <> '' then
    Result := '* ' + AGebjahr
  else if Trim(ATaufjahr) <> '' then
    Result := '~ ' + ATaufjahr
  else
    Result := '';
end;

class function TAnzeigeViewModel.TodesMarker(const ASttag, ASmonat, ASjahr,
  ABegtag, ABegmonat, ABegjahr: AnsiString): AnsiString;
begin
  if Trim(ASttag + ' ' + ASmonat + ' ' + ASjahr) <> '' then
    Result := ASjahr + '+ '
  else if Trim(ABegtag + ' ' + ABegmonat + ' ' + ABegjahr) <> '' then
    Result := '# ' + ABegjahr
  else
    Result := '';
end;

class function TAnzeigeViewModel.ElternZeile(ANummer: Integer;
  const AName, AVornamen: AnsiString): AnsiString;
begin
  Result := Format('%6s', [IntToStr(ANummer)]) + ' ' + AName + ' ' + AVornamen;
end;

class function TAnzeigeViewModel.PersonenAlter(const AGebtag, AGebmonat,
  AGebjahr, AStjahr, AStmonat, ASttag, ATaufjahr, ATaufmonat,
  ATauftag: AnsiString): AnsiString;
begin
  Result := AHNHelpers.AltersText(AGebtag, AGebmonat, AGebjahr,
    AStjahr, AStmonat, ASttag, ATaufjahr, ATaufmonat, ATauftag);
end;

end.
