unit AHNOFBLebenslinien;

interface

uses Classes, AHNOFBOrte;

type
  TOFBLebensPerson = record
    Nummer: Integer;
    Name, Vornamen, Religion, Beruf, Hausname: AnsiString;
    Gebtag, Gebmonat, Gebjahr, Gebort: AnsiString;
    Tauftag, Taufmonat, Taufjahr, Taufort, Taufpat: AnsiString;
    Sttag, Stmonat, Stjahr, Stort: AnsiString;
  end;
  TOFBLebensOptionen = record
    MitVorname, MitGeburtsjahr, MitReligion, MitBeruf: Boolean;
    MitOrten, MitTaufpaten: Boolean;
  end;
  TOFBLebensVorbereiten = procedure of object;
  TOFBLebensLesen = procedure(ANummer: Integer;
    out APerson: TOFBLebensPerson) of object;
  TOFBVerweisLesen = function(ANummer: Integer; var AAlterIndex: AnsiString;
    out AVerweis: Integer): Boolean of object;

procedure ErzeugeOFBLebenslinien(ALine: AnsiString; ANr: Integer;
  const AOptionen: TOFBLebensOptionen; ANamen, AOrte: TStrings;
  var AAlterIndex, AOrtstext, AOrtsverweise, AErgebnis: AnsiString;
  AVorbereiten: TOFBLebensVorbereiten; APersonLesen: TOFBLebensLesen;
  AVerweisLesen: TOFBVerweisLesen; AOrtLesen: TOFBOrtLesen);

implementation

uses SysUtils, AHNHelpers, AHNOFBRegister, AHNImportExportFormatStrings;

procedure ErzeugeOFBLebenslinien(ALine: AnsiString; ANr: Integer;
  const AOptionen: TOFBLebensOptionen; ANamen, AOrte: TStrings;
  var AAlterIndex, AOrtstext, AOrtsverweise, AErgebnis: AnsiString;
  AVorbereiten: TOFBLebensVorbereiten; APersonLesen: TOFBLebensLesen;
  AVerweisLesen: TOFBVerweisLesen; AOrtLesen: TOFBOrtLesen);
var
  I, Anzahl, Nummer, Verweis: Integer;
  Person: TOFBLebensPerson;
  Text: AnsiString;

  procedure Ereignis(const AMarke, ATag, AMonat, AJahr, AOrt: AnsiString);
  var
    Datum, Ortsverweis: AnsiString;
  begin
    OFBDatumNormalisieren(ATag + '.' + AMonat + '.' + AJahr, Datum);
    AErgebnis := AErgebnis + AMarke + Datum;
    if AOptionen.MitOrten then
    begin
      if Trim(AOrt) <> '' then
      begin
        ErgaenzeOFBOrt(AOrt, AOrtstext, Ortsverweis, AOrtLesen);
        AOrtsverweise := AOrtsverweise + Ortsverweis;
      end
      else
        AErgebnis := AErgebnis + ' ' + AOrt;
    end;
    AOrte.Add(AOrt + ZahlRechts6(ANr));
  end;

begin
  AErgebnis := '';
  if Length(Trim(ALine)) = 0 then Exit;
  AVorbereiten;
  Anzahl := Round(Length(ALine) / 7);
  if Anzahl <= 0 then Exit;
  I := 1;
  while I <= Anzahl do
  begin
    Nummer := StrToInt(Copy(ALine, (I - 1) * 7 + 1, 6));
    APersonLesen(Nummer, Person);
    AErgebnis := AErgebnis + Person.Name + ' ' + Person.Vornamen;
    Text := OFBRegisterName(Person.Name, Person.Vornamen, Person.Gebjahr,
      AOptionen.MitVorname, AOptionen.MitGeburtsjahr, I);
    if Text <> '' then ANamen.Add(Text);
    if AVerweisLesen(Person.Nummer, AAlterIndex, Verweis) then
    begin
      AErgebnis := AErgebnis + ' [' + IntToStr(Verweis) + ']';
      Inc(I);
      Continue;
    end;
    if AOptionen.MitReligion and (Trim(Person.Religion) <> '') then
      AErgebnis := AErgebnis + ', ' + Person.Religion;
    if AOptionen.MitBeruf then
    begin
      if Trim(Person.Beruf) <> '' then
        AErgebnis := AErgebnis + ', ' + Person.Beruf;
      if Trim(Person.Hausname) <> '' then
        AErgebnis := AErgebnis + ' ' + Person.Hausname;
    end;
    if (Trim(Person.Gebjahr) <> '') or (Trim(Person.Gebort) <> '') then
      Ereignis(IEOFBGeburtsmarke, Person.Gebtag, Person.Gebmonat,
        Person.Gebjahr, Person.Gebort)
    else if (Trim(Person.Taufjahr) <> '') or (Trim(Person.Taufort) <> '') then
      Ereignis(IEOFBTaufmarke, Person.Tauftag, Person.Taufmonat,
        Person.Taufjahr, Person.Taufort);
    if AOptionen.MitTaufpaten and (Trim(Person.Taufpat) <> '') then
      AErgebnis := AErgebnis + IEOFBTaufpaten + Person.Taufpat + ')';
    if (Trim(Person.Stjahr) <> '') or (Trim(Person.Stort) <> '') then
      Ereignis(IEOFBSterbemarke, Person.Sttag, Person.Stmonat,
        Person.Stjahr, Person.Stort);
    Inc(I);
  end;
end;

end.
