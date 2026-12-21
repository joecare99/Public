unit AHNAltImportDaten;

interface

uses DBTables;

function OeffneOSBImportQuelle(ATabelle: TTable; const ADatei: string): Integer;
procedure OeffneAhnenDOSImportQuelle(ATabelle: TTable; const ADatei: string);

implementation

uses AHNImportExportFormatStrings;

function OeffneOSBImportQuelle(ATabelle: TTable; const ADatei: string): Integer;
begin
  ATabelle.Close;
  ATabelle.DatabaseName := Copy(ADatei, 1, Length(ADatei) - Length(IEOSBDatei));
  ATabelle.TableName := IEOSBDatei;
  ATabelle.Open;
  ATabelle.Last;
  Result := ATabelle.FieldByName(IEAltImportNummer).AsInteger;
  ATabelle.First;
end;

procedure OeffneAhnenDOSImportQuelle(ATabelle: TTable; const ADatei: string);
begin
  ATabelle.Close;
  ATabelle.DatabaseName := Copy(ADatei, 1, Length(ADatei) - Length(IEAhnenDOSDatei));
  ATabelle.TableName := IEAhnenDOSDatei;
  ATabelle.Open;
  ATabelle.First;
end;

end.
