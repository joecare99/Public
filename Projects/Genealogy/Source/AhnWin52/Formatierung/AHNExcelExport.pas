unit AHNExcelExport;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHNExcelVertrag, AHNListenFortschrittVertrag;

procedure SchreibeExcelKopf(var ADatei: TextFile);
procedure SchreibeExcelPersonenfelder(var ADatei: TextFile;
  ALesen: TExcelPersonenfeldLesen);
procedure SchreibeExcelEhefelder(var ADatei: TextFile;
  ALesen: TExcelEhefeldLesen; APartnerVorhanden: TExcelPartnerVorhanden);
procedure SchreibeExcelEhen(var ADatei: TextFile; const ADaten: TExcelDatenzugriff);
procedure SchreibeExcelPersonen(var ADatei: TextFile;
  const ADaten: TExcelDatenzugriff; AFortschritt: TListenFortschritt);

implementation

procedure SchreibeExcelEhen(var ADatei: TextFile; const ADaten: TExcelDatenzugriff);
begin
  if ADaten.ErsteEhe() then
    while True do
    begin
      if ADaten.EheHatNummer() then
        SchreibeExcelEhefelder(ADatei, ADaten.EhefeldLesen, ADaten.PartnerVorhanden);
      if not ADaten.NaechsteEhe() then Break;
      Write(ADatei, #9 + ' '); Writeln(ADatei);
      SchreibeExcelPersonenfelder(ADatei, ADaten.PersonenfeldLesen);
    end;
end;

procedure SchreibeExcelPersonen(var ADatei: TextFile;
  const ADaten: TExcelDatenzugriff; AFortschritt: TListenFortschritt);
var
  I: Integer;
begin
  I := 0;
  while not ADaten.PersonAmEnde() do
  begin
    if ADaten.PersonHatNummer() then
    begin
      if Assigned(AFortschritt) then AFortschritt(I);
      SchreibeExcelPersonenfelder(ADatei, ADaten.PersonenfeldLesen);
      SchreibeExcelEhen(ADatei, ADaten);
      WriteLn(ADatei, #9 + ' ');
      Inc(I);
    end;
    ADaten.NaechstePerson;
  end;
end;

procedure SchreibeExcelEhefelder(var ADatei: TextFile;
  ALesen: TExcelEhefeldLesen; APartnerVorhanden: TExcelPartnerVorhanden);
var
  Feld: TExcelEhefeld;
begin
  Write(ADatei, #9 + ALesen(exeVerbindung)); Flush(ADatei);
  if APartnerVorhanden() then
  begin
    Write(ADatei, #9 + ALesen(exePartnerName) + ' ' +
      ALesen(exePartnerVornamen) + ' (' + ALesen(exePartnerNummer) + ')');
    Flush(ADatei);
  end;
  for Feld := exeHtag to exeSchort do
  begin
    Write(ADatei, #9 + ALesen(Feld));
    Flush(ADatei);
  end;
end;

procedure SchreibeExcelPersonenfelder(var ADatei: TextFile;
  ALesen: TExcelPersonenfeldLesen);
var
  Feld: TExcelPersonenfeld;
begin
  Write(ADatei, ALesen(expNummer)); Flush(ADatei);
  for Feld := expVater to expAlter do
  begin
    Write(ADatei, #9 + ALesen(Feld));
    Flush(ADatei);
  end;
end;

procedure SchreibeExcelKopf(var ADatei: TextFile);
begin
  Writeln(ADatei, 'Nr' + #9 + 'Vater' + #9 + 'Mutter' + #9 + 'Name' +
    #9 + 'Vornamen' + #9 + 'Rufname' + #9 + 'Geschlecht' +
    #9 + 'Religion' + #9 + 'Beruf' + #9 + 'GTag' +
    #9 + 'GMonat' + #9 + 'GJahr' + #9 + 'GOrt' +
    #9 + 'TTag' + #9 + 'TMonat' + #9 + 'TJahr' +
    #9 + 'TOrt' + #9 + 'TPat' + #9 + 'LebOrt' +
    #9 + 'STag' + #9 + 'SMonat' + #9 + 'SJahr' +
    #9 + 'SOrt' + #9 + 'TU' + #9 + 'BTag' +
    #9 + 'BMonat' + #9 + 'BJahr' + #9 + 'BOrt' +
    #9 + 'Qu' + #9 + 'GQu' + #9 + 'TQu' +
    #9 + 'SQu' + #9 + 'BQu' + #9 + 'lebt' +
    #9 + 'Schreibw' + #9 + 'ID' + #9 + 'Adopt' +
    #9 + 'Hausn' + #9 + 'Adr1' + #9 + 'Adr2' +
    #9 + 'PLZ' + #9 + 'AdrOrt' + #9 + 'AdrZus' +
    #9 + 'StAlter' + #9 + 'Verbind.' + #9 + 'Partner' +
    #9 + 'HTag k' + #9 + 'HMonat k' + #9 + 'HJahr k' +
    #9 + 'HOrt k' + #9 + 'Trauz. k' +
    #9 + 'HTag s' + #9 + 'HMonat s' + #9 + 'HJahr s' +
    #9 + 'HOrt s' + #9 + 'Trauz. s' +
    #9 + 'SchTag' + #9 + 'SchMonat' + #9 + 'SchJahr' +
    #9 + 'SchOrt');
  Writeln(ADatei, '                                ');
end;

end.
