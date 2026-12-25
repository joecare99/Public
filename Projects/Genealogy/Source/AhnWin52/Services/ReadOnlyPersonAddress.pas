unit ReadOnlyPersonAddress;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, DB;

type
  TReadOnlyAddressState = (rasMissing, rasInvalidType, rasEmpty,
    rasUnsupportedEncoding, rasValue, rasReadError);
  TReadOnlyAddressField = record
    State: TReadOnlyAddressState;
    Value: string;
  end;
  TReadOnlyAddress = array[0..7] of TReadOnlyAddressField;

function CaptureReadOnlyAddress(DataSet: TDataSet): TReadOnlyAddress;
procedure AppendReadOnlyAddress(const Address: TReadOnlyAddress; Lines: TStrings);

implementation

uses
  SysUtils;

const
  FieldNames: array[0..7] of string =
    ('Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Tel', 'Ema', 'Ur');
  Captions: array[0..7] of string =
    ('Anschrift 1', 'Anschrift 2', 'PLZ', 'Ort', 'Zusatz', 'Telefon',
     'Email', 'Web-Adresse');

function CaptureReadOnlyAddress(DataSet: TDataSet): TReadOnlyAddress;
var
  Field: TField;
  I, J: Integer;
begin
  Result := Default(TReadOnlyAddress);
  for I := Low(Result) to High(Result) do
  try
    Field := DataSet.FindField(FieldNames[I]);
    if Field = nil then
      Result[I].State := rasMissing
    else if not (Field is TStringField) or
      not (Field.DataType in [ftString, ftFixedChar]) then
      Result[I].State := rasInvalidType
    else if Field.IsNull then
      Result[I].State := rasEmpty
    else
    begin
      Result[I].Value := TrimRight(Field.AsString);
      if Result[I].Value = '' then
        Result[I].State := rasEmpty
      else
      begin
        Result[I].State := rasValue;
        if TStringField(Field).CodePage <> CP_UTF8 then
          for J := 1 to Length(Result[I].Value) do
            if Ord(Result[I].Value[J]) > 127 then
            begin
              Result[I].Value := '';
              Result[I].State := rasUnsupportedEncoding;
              Break;
            end;
      end;
    end;
  except
    Result[I].Value := '';
    Result[I].State := rasReadError;
  end;
end;

procedure AppendReadOnlyAddress(const Address: TReadOnlyAddress; Lines: TStrings);
var
  I: Integer;
  Value: string;
begin
  for I := Low(Address) to High(Address) do
  begin
    case Address[I].State of
      rasMissing: Value := '(Feld nicht verfügbar)';
      rasInvalidType: Value := '(Feldtyp nicht unterstützt)';
      rasEmpty: Value := '(nicht eingetragen)';
      rasUnsupportedEncoding: Value := '(Zeichenkodierung nicht unterstützt)';
      rasValue: Value := Address[I].Value;
      rasReadError: Value := '(Feld konnte nicht gelesen werden)';
    end;
    Lines.Add(Captions[I] + ': ' + Value);
  end;
end;

end.
