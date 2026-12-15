unit AHNOSBKopie;

interface

uses DB;

type
  TOSBEheDatensatz = record
    Nummer, PartnerNummer: Integer;
    PartnerCode, Tag, Monat, Jahr, Ort, Trauzeuge: AnsiString;
  end;

function LeseOSBEhe(AQuelle: TDataSet; AIndex: Integer;
  out AEhe: TOSBEheDatensatz): Boolean;
procedure VerarbeiteOSBEhe(var AEhe: TOSBEheDatensatz; AOffset: Integer);
procedure SchreibeOSBEhe(AZiel: TDataSet; const AEhe: TOSBEheDatensatz);
procedure KopiereOSBEhe(AQuelle, AZiel: TDataSet; AIndex, AOffset: Integer);

implementation

uses SysUtils;

function LeseOSBEhe(AQuelle: TDataSet; AIndex: Integer;
  out AEhe: TOSBEheDatensatz): Boolean;
var
  Suffix: string;
begin
  AEhe.PartnerCode := Copy(AQuelle.FieldByName('ehen').AsString,
    (AIndex - 1) * 6 + 1, 5);
  Result := AEhe.PartnerCode > '00000';
  if not Result then Exit;

  Suffix := IntToStr(AIndex);
  AEhe.Nummer := AQuelle.FieldByName('num').AsInteger;
  AEhe.Tag := AQuelle.FieldByName('htag' + Suffix).AsString;
  AEhe.Monat := AQuelle.FieldByName('hmonat' + Suffix).AsString;
  AEhe.Jahr := AQuelle.FieldByName('hjahr' + Suffix).AsString;
  AEhe.Ort := AQuelle.FieldByName('hort' + Suffix).AsString;
  AEhe.Trauzeuge := AQuelle.FieldByName('trauz' + Suffix).AsString;
end;

procedure VerarbeiteOSBEhe(var AEhe: TOSBEheDatensatz; AOffset: Integer);
begin
  AEhe.Nummer := AEhe.Nummer + AOffset;
  AEhe.PartnerNummer := StrToInt(AEhe.PartnerCode) + AOffset;
end;

procedure SchreibeOSBEhe(AZiel: TDataSet; const AEhe: TOSBEheDatensatz);
begin
  AZiel.Append;
  AZiel.FieldByName('Nummer').AsInteger := AEhe.Nummer;
  AZiel.FieldByName('Epnum').AsInteger := AEhe.PartnerNummer;
  AZiel.FieldByName('Htag').AsString := AEhe.Tag;
  AZiel.FieldByName('Hmonat').AsString := AEhe.Monat;
  AZiel.FieldByName('Hjahr').AsString := AEhe.Jahr;
  AZiel.FieldByName('Hort').AsString := AEhe.Ort;
  AZiel.FieldByName('Hqu').AsString := '';
  AZiel.FieldByName('Trauz').AsString := AEhe.Trauzeuge;
  AZiel.FieldByName('Verbind').AsString := 'Eheschliessung';
  if AZiel.FieldByName('Hjahr').AsString <> '' then
  begin
    AZiel.FieldByName('Indj').AsString := AZiel.FieldByName('Hjahr').AsString;
    AZiel.FieldByName('Indm').AsString := AZiel.FieldByName('Hmonat').AsString;
  end
  else
  begin
    AZiel.FieldByName('Indj').AsString := AZiel.FieldByName('Sajahr').AsString;
    AZiel.FieldByName('Indm').AsString := AZiel.FieldByName('Samonat').AsString;
  end;
  try
    AZiel.Post;
  except
  end;
end;

procedure KopiereOSBEhe(AQuelle, AZiel: TDataSet; AIndex, AOffset: Integer);
var
  Ehe: TOSBEheDatensatz;
begin
  if LeseOSBEhe(AQuelle, AIndex, Ehe) then
  begin
    VerarbeiteOSBEhe(Ehe, AOffset);
    SchreibeOSBEhe(AZiel, Ehe);
  end;
end;

end.
