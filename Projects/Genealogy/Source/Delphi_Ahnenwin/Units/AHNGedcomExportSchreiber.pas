unit AHNGedcomExportSchreiber;

interface

type
  TGedcomAbsender = record
    Name, Vorname, PLZ, Ort, Telefon, Email: AnsiString;
  end;

procedure SchreibeGedcomAbsender(var ADatei: TextFile;
  const AAbsender: TGedcomAbsender; AUtf8: Boolean);

implementation

uses SysUtils, AHNImportExportFormatStrings;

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
