unit AHNNamenstageHTML;

interface

uses AHNNamenstageVertrag;

procedure SchreibeNamenstageHTML(const AZiel, ADatenpfad: string;
  AVorbereiten: TNamenstageVorbereiten; ALesen: TNamenstagLesen);

implementation

uses SysUtils, AHNProgrammUIStrings, AHNProgrammAusgabe;

procedure SchreibeNamenstageHTML(const AZiel, ADatenpfad: string;
  AVorbereiten: TNamenstageVorbereiten; ALesen: TNamenstagLesen);
var
  Datei: TextFile;
  Anzahl, DrittelA, DrittelB, I: Integer;
  Eintrag: TNamenstag;
begin
  AssignFile(Datei, AZiel);
  Rewrite(Datei);
  try
    WriteLn(Datei, '<?xml version="1.0" encoding="ISO-8859-1"?>');
    WriteLn(Datei, '<?xml-StyleSheet type="text/css" href="' +
      ADatenpfad + 'style.css" ?>');
    WriteLn(Datei, ProgrammHTMLKommentar);
    WriteLn(Datei, '<tbcnt>');
    WriteLn(Datei, '<ues>Christliche Namenstage</ues>');
    WriteLn(Datei, '<strich></strich>');
    Anzahl := AVorbereiten;
    DrittelA := Round(Anzahl / 3) + 1;
    DrittelB := Round(Anzahl / 3) * 2 + 1;
    I := 1;
    while I <= Round(Anzahl / 3) do
    begin
      Eintrag := ALesen(I);
      WriteLn(Datei, '<tblcnt><tab>' + Eintrag.Name + '</tab>');
      WriteLn(Datei, '<tabcnt>' + Eintrag.Tag + '.' + Eintrag.Monat + '.</tabcnt>');
      Eintrag := ALesen(DrittelA);
      WriteLn(Datei, '<tab>' + Eintrag.Name + '</tab>');
      WriteLn(Datei, '<tabcnt>' + Eintrag.Tag + '.' + Eintrag.Monat + '.</tabcnt>');
      Eintrag := ALesen(DrittelB);
      WriteLn(Datei, '<tab>' + Eintrag.Name + '</tab>');
      WriteLn(Datei, '<tabcnt>' + Eintrag.Tag + '.' + Eintrag.Monat + '.</tabcnt></tblcnt>');
      Inc(I);
      Inc(DrittelA);
      Inc(DrittelB);
    end;
    WriteLn(Datei, '<HR></HR>');
    WriteLn(Datei, ProgrammName + ' / ' + DateToStr(Now));
    WriteLn(Datei, '</tbcnt>');
  finally
    CloseFile(Datei);
  end;
end;

end.
