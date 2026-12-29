unit DBParadoxSecondaryKeyComparator;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, DBParadoxComparator;

type
  EDBParadoxSecondaryKeyError = class(Exception);

  TDBParadoxSecondaryKeyField = record
    TypeCode: Byte;
    Width: SizeInt;
  end;
  TDBParadoxSecondaryKeyFields = array of TDBParadoxSecondaryKeyField;

  TDBParadoxSecondaryKeyComparator = class
  private
    FFields: TDBParadoxSecondaryKeyFields;
    FTextComparator: IComparator;
    FCaseInsensitive: Boolean;
    FKeyLength: SizeInt;
    procedure ValidateKey(const AKey: TBytes);
    function TextAt(const AKey: TBytes; AOffset, AWidth: SizeInt):
      RawByteString;
  public
    constructor Create(const AFields: TDBParadoxSecondaryKeyFields;
      const ATextComparator: IComparator; ACaseInsensitive: Boolean);
    function Compare(const ALeft, ARight: TBytes): ShortInt;
  end;

implementation

constructor TDBParadoxSecondaryKeyComparator.Create(
  const AFields: TDBParadoxSecondaryKeyFields;
  const ATextComparator: IComparator; ACaseInsensitive: Boolean);
var
  Field: TDBParadoxSecondaryKeyField;
begin
  inherited Create;
  if Length(AFields) = 0 then
    raise EDBParadoxSecondaryKeyError.Create('A secondary key needs fields.');
  if ATextComparator = nil then
    raise EDBParadoxSecondaryKeyError.Create('A text comparator is required.');
  FKeyLength := 0;
  for Field in AFields do
  begin
    case Field.TypeCode of
      $01:
        if (Field.Width < 1) or (Field.Width > 255) then
          raise EDBParadoxSecondaryKeyError.Create('Invalid alpha key width.');
      $03:
        if Field.Width <> 2 then
          raise EDBParadoxSecondaryKeyError.Create('Invalid short key width.');
      $04, $16:
        if Field.Width <> 4 then
          raise EDBParadoxSecondaryKeyError.Create('Invalid long key width.');
    else
      raise EDBParadoxSecondaryKeyError.CreateFmt(
        'Secondary key field type 0x%.2x is not supported.', [Field.TypeCode]);
    end;
    Inc(FKeyLength, Field.Width);
  end;
  FFields := Copy(AFields, 0, Length(AFields));
  FTextComparator := ATextComparator;
  FCaseInsensitive := ACaseInsensitive;
end;

procedure TDBParadoxSecondaryKeyComparator.ValidateKey(const AKey: TBytes);
var
  Field: TDBParadoxSecondaryKeyField;
  Offset, I: SizeInt;
  Padding: Boolean;
begin
  if Length(AKey) <> FKeyLength then
    raise EDBParadoxSecondaryKeyError.Create('Invalid secondary key length.');
  Offset := 0;
  for Field in FFields do
  begin
    if Field.TypeCode = $01 then
    begin
      Padding := False;
      for I := Offset to Offset + Field.Width - 1 do
        if AKey[I] = 0 then
          Padding := True
        else if Padding then
          raise EDBParadoxSecondaryKeyError.Create(
            'Alpha key contains data after its NUL terminator.');
    end;
    Inc(Offset, Field.Width);
  end;
end;

function TDBParadoxSecondaryKeyComparator.TextAt(const AKey: TBytes;
  AOffset, AWidth: SizeInt): RawByteString;
var
  Count: SizeInt;
begin
  Count := 0;
  while (Count < AWidth) and (AKey[AOffset + Count] <> 0) do Inc(Count);
  SetLength(Result, Count);
  if Count > 0 then Move(AKey[AOffset], Result[1], Count);
end;

function TDBParadoxSecondaryKeyComparator.Compare(
  const ALeft, ARight: TBytes): ShortInt;
var
  Field: TDBParadoxSecondaryKeyField;
  Offset, I: SizeInt;
  TextOrder: ShortInt;
begin
  ValidateKey(ALeft);
  ValidateKey(ARight);
  Offset := 0;
  for Field in FFields do
  begin
    if Field.TypeCode = $01 then
    begin
      TextOrder := FTextComparator.Compare(
        TextAt(ALeft, Offset, Field.Width),
        TextAt(ARight, Offset, Field.Width), FCaseInsensitive);
      if TextOrder <> 0 then Exit(TextOrder);
    end
    else
      for I := Offset to Offset + Field.Width - 1 do
      begin
        if ALeft[I] < ARight[I] then Exit(-1);
        if ALeft[I] > ARight[I] then Exit(1);
      end;
    Inc(Offset, Field.Width);
  end;
  Result := 0;
end;

end.
