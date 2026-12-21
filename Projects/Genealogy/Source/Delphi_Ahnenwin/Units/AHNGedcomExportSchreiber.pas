unit AHNGedcomExportSchreiber;

interface

type
  TGedcomAbsender = record
    Name, Vorname, PLZ, Ort, Telefon, Email: AnsiString;
  end;

procedure SchreibeGedcomAbsender(var ADatei: TextFile;
  const AAbsender: TGedcomAbsender; AUtf8: Boolean);
procedure SchreibeGedcomKopf(var ADatei: TextFile; const ADateiname: AnsiString;
  AAnsi, AUtf8, AUnicode: Boolean; var AAnsiFlag, AUtf8Flag, AWeiteresFlag: Integer);

implementation

uses SysUtils, AHNHelpers, AHNImportExportFormatStrings;

procedure SchreibeGedcomKopf(var ADatei: TextFile; const ADateiname: AnsiString;
  AAnsi, AUtf8, AUnicode: Boolean; var AAnsiFlag, AUtf8Flag, AWeiteresFlag: Integer);
var
  St4, St5, Tag, Monat, Jahr: AnsiString;
begin
  if AUtf8 then
    WriteLn(ADatei, #$EF#$BB#$BF + IEGedcomKopf)
  else
    WriteLn(ADatei, IEGedcomKopf);
  AAnsiFlag := 0;
  AUtf8Flag := 0;
  AWeiteresFlag := 0;
  if AAnsi then
  begin
    AAnsiFlag := 1;
    WriteLn(ADatei, IEGedcomZeichensatzANSI);
  end
  else if AUtf8 then
  begin
    AUtf8Flag := 1;
    WriteLn(ADatei, IEGedcomZeichensatzUTF8);
  end
  else if AUnicode then
  begin
    AUtf8Flag := 1;
    WriteLn(ADatei, IEGedcomZeichensatzUnicode);
  end;
  WriteLn(ADatei, IEGedcomQuelle);
  WriteLn(ADatei, IEGedcomProgrammversion);
  WriteLn(ADatei, IEGedcomZiel);
  St4 := DateToStr(Date);
  Jahr := Copy(St4, 7, 4);
  St5 := DateToStr(Date);
  Monat := Copy(St5, 4, 2);
  St4 := DateToStr(Date);
  Tag := Copy(St4, 1, 2);
  WriteLn(ADatei, IEGedcomDatum + GedcomDatum(Tag, Monat, Jahr));
  if AUtf8Flag = 1 then
    WriteLn(ADatei, IEGedcomDatei + AnsiToUtf8(ExtractFileName(ADateiname)))
  else
    WriteLn(ADatei, IEGedcomDatei + ExtractFileName(ADateiname));
  WriteLn(ADatei, IEGedcomAbsenderVerweis);
  WriteLn(ADatei, IEGedcomVersionKopf);
  WriteLn(ADatei, IEGedcomVersion);
  WriteLn(ADatei, IEGedcomForm);
  WriteLn(ADatei, IEGedcomOrtKopf);
  WriteLn(ADatei, IEGedcomOrtForm);
end;

procedure SchreibeGedcomAbsender(var ADatei: TextFile;
  const AAbsender: TGedcomAbsender; AUtf8: Boolean);

  procedure SchreibeFeld(const APraefix, AWert: AnsiString);
  begin
    if Trim(AWert) <> '' then
      if AUtf8 then
        WriteLn(ADatei, APraefix + AnsiToUtf8(AWert))
      else
        WriteLn(ADatei, APraefix + AWert);
  end;

begin
  WriteLn(ADatei, IEGedcomSprache);
  WriteLn(ADatei, IEGedcomAbsender);
  if Trim(AAbsender.Name) = '' then
    WriteLn(ADatei, IEGedcomAbsenderUnbekannt)
  else
  begin
    WriteLn(ADatei, IEGedcomAdresse);
    SchreibeFeld(IEGedcomAdresse1, AAbsender.Name);
    SchreibeFeld(IEGedcomAdresse2, AAbsender.Vorname);
    SchreibeFeld(IEGedcomPostleitzahl, AAbsender.PLZ);
    SchreibeFeld(IEGedcomOrt, AAbsender.Ort);
    SchreibeFeld(IEGedcomTelefon, AAbsender.Telefon);
    SchreibeFeld(IEGedcomEmail, AAbsender.Email);
  end;
end;

end.
