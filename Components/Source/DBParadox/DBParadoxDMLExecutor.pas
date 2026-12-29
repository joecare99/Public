unit DBParadoxDMLExecutor;

{$mode objfpc}{$H+}

interface

uses
  DB, DBParadoxRecordEncoder, DBParadoxSQLParser, DBParadoxMemo, SysUtils;

type
  EDBParadoxDMLValidationError = class(Exception);

  TDBParadoxPreparedDML = record
    Values: TDBParadoxRecordValues;
    PrimaryKey: TBytes;
  end;

procedure ValidateDBParadoxDMLPlan(const Plan: TDBParadoxDMLPlan;
  const Fields: TDBParadoxRecordFields; PrimaryKeyFieldIndex: SizeInt;
  Params: TParams; AllowMemo: Boolean = False; AlphaCodePage: Word = 0);

function PrepareDBParadoxDML(const Plan: TDBParadoxDMLPlan;
  const Fields: TDBParadoxRecordFields; PrimaryKeyFieldIndex: SizeInt;
  Params: TParams; const ExistingValues: TDBParadoxRecordValues;
  AllowMemo: Boolean = False; AlphaCodePage: Word = 0): TDBParadoxPreparedDML;

implementation

const
  ParadoxAlpha = $01;
  ParadoxLong = $04;
  ParadoxMemo = $0C;
  ParadoxBlob = $0D;
  ParadoxFormattedMemo = $0E;
  ParadoxShort = $03;
  ParadoxDate = $02;
  ParadoxNumber = $06;
  ParadoxBcd = $17;
  ParadoxLogical = $09;
  ParadoxAutoIncrement = $16;
  ParadoxOle = $0F;
  ParadoxGraphic = $10;

function FindField(const Fields: TDBParadoxRecordFields;
  const FieldName: string): SizeInt;
var
  Index: SizeInt;
begin
  for Index := 0 to High(Fields) do
    if SameText(Fields[Index].Name, FieldName) then
      Exit(Index);
  Result := -1;
end;

function FindParameter(Params: TParams;
  const ParameterName: string): TParam;
begin
  if not Assigned(Params) then
    raise EDBParadoxDMLValidationError.CreateFmt(
      'Parameter "%s" was not supplied.', [ParameterName]);
  Result := Params.FindParam(ParameterName);
  if not Assigned(Result) then
    raise EDBParadoxDMLValidationError.CreateFmt(
      'Parameter "%s" was not supplied.', [ParameterName]);
end;

function ValueFromParameter(Param: TParam;
  const Field: TDBParadoxRecordField; AlphaCodePage: Word): UnicodeString;
var
  Index: SizeInt;
  IntegerValue: Int64;
begin
  if Param.IsNull then
    Exit('');
  case Field.TypeCode of
    ParadoxAlpha:
      begin
        if not (Param.DataType in [ftString, ftFixedChar, ftWideString,
          ftFixedWideChar]) then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" must be text for field "%s".',
            [Param.Name, Field.Name]);
        Result := Param.AsUnicodeString;
        if Length(Result) > Field.Length then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" exceeds the physical width of field "%s".',
            [Param.Name, Field.Name]);
        if (Length(Result) > 0) and (Result[Length(Result)] = ' ') then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" ends with spaces and cannot be round-tripped.',
            [Param.Name]);
        if AlphaCodePage = 0 then
        begin
          for Index := 1 to Length(Result) do
            if (Ord(Result[Index]) = 0) or (Ord(Result[Index]) > $7F) then
              raise EDBParadoxDMLValidationError.CreateFmt(
                'Parameter "%s" contains text that is not verified for the table code page.',
                [Param.Name]);
        end
        else
          try
            EncodeDBParadoxRecord([Field], [Result], nil, AlphaCodePage);
          except
            on E: EDBParadoxRecordEncodingError do
              raise EDBParadoxDMLValidationError.CreateFmt(
                'Parameter "%s" cannot be encoded: %s', [Param.Name, E.Message]);
          end;
      end;
    ParadoxShort, ParadoxLong, ParadoxAutoIncrement:
      begin
        if not (Param.DataType in
          [ftSmallint, ftInteger, ftWord, ftLargeInt]) then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" must be an integer for field "%s".',
            [Param.Name, Field.Name]);
        IntegerValue := Param.AsLargeInt;
        if Field.TypeCode = ParadoxShort then
        begin
          if (IntegerValue <= Low(SmallInt)) or
            (IntegerValue > High(SmallInt)) then
            raise EDBParadoxDMLValidationError.CreateFmt(
              'Parameter "%s" is outside the supported Short range.', [Param.Name]);
        end
        else if (IntegerValue > High(LongInt)) or
          ((Field.TypeCode = ParadoxAutoIncrement) and
           (IntegerValue <= 0)) or
          ((Field.TypeCode <> ParadoxAutoIncrement) and
           (IntegerValue <= Low(LongInt))) then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" is outside the supported non-NULL Long range.',
            [Param.Name]);
        Result := UnicodeString(IntToStr(IntegerValue));
      end;
    ParadoxDate:
      begin
        if not (Param.DataType in [ftDate, ftDateTime]) then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" must be a date for field "%s".',
            [Param.Name, Field.Name]);
        Result := UnicodeString(FloatToStr(Param.AsFloat));
      end;
    ParadoxNumber:
      begin
        if not (Param.DataType in [ftFloat, ftBCD, ftCurrency, ftFMTBcd]) then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" must be numeric for field "%s".',
            [Param.Name, Field.Name]);
        Result := UnicodeString(FloatToStr(Param.AsFloat));
      end;
    ParadoxLogical:
      begin
        if Param.DataType <> ftBoolean then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" must be boolean for field "%s".',
            [Param.Name, Field.Name]);
        if Param.AsBoolean then Result := 'TRUE' else Result := 'FALSE';
      end;
    ParadoxMemo, ParadoxFormattedMemo:
      begin
        if not (Param.DataType in [ftMemo, ftFmtMemo, ftWideMemo,
          ftWideString, ftFixedWideChar, ftString, ftFixedChar]) then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" must be text for memo field "%s".',
            [Param.Name, Field.Name]);
        Result := Param.AsUnicodeString;
      end;
    ParadoxBlob, ParadoxOle, ParadoxGraphic:
      begin
        if not (Param.DataType in [ftBlob, ftGraphic, ftParadoxOle,
          ftTypedBinary, ftBytes, ftVarBytes]) then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Parameter "%s" must be binary for field "%s".',
            [Param.Name, Field.Name]);
        Result := EncodeDBParadoxBinaryValue(Param.AsBlob);
      end;
  else
    raise EDBParadoxDMLValidationError.CreateFmt(
      'Field "%s" is not supported for DML.', [Field.Name]);
  end;
end;

procedure CheckNoUnusedParams(Params: TParams;
  const Plan: TDBParadoxDMLPlan);
var
  ParamIndex, ItemIndex: SizeInt;
  Used: Boolean;
begin
  if not Assigned(Params) then
    Exit;
  for ParamIndex := 0 to Params.Count - 1 do
  begin
    Used := False;
    case Plan.StatementType of
      dpdInsert:
        for ItemIndex := 0 to High(Plan.InsertParameters) do
          if SameText(Params[ParamIndex].Name,
            Plan.InsertParameters[ItemIndex]) then
            Used := True;
      dpdUpdate:
        begin
          for ItemIndex := 0 to High(Plan.Assignments) do
            if SameText(Params[ParamIndex].Name,
              Plan.Assignments[ItemIndex].ParameterName) then
              Used := True;
          if SameText(Params[ParamIndex].Name, Plan.WhereParameter) then
            Used := True;
        end;
      dpdDelete:
        Used := SameText(Params[ParamIndex].Name, Plan.WhereParameter);
    end;
    if not Used then
      raise EDBParadoxDMLValidationError.CreateFmt(
        'Parameter "%s" is not used by the supported statement.',
        [Params[ParamIndex].Name]);
  end;
end;

procedure ValidateDBParadoxDMLPlan(const Plan: TDBParadoxDMLPlan;
  const Fields: TDBParadoxRecordFields; PrimaryKeyFieldIndex: SizeInt;
  Params: TParams; AllowMemo: Boolean; AlphaCodePage: Word);
var
  FieldIndex, Index, OtherIndex: SizeInt;
  Param: TParam;
  UsedFields: array of Boolean;
begin
  if (PrimaryKeyFieldIndex < 0) or
    (PrimaryKeyFieldIndex >= Length(Fields)) then
    raise EDBParadoxDMLValidationError.Create(
      'The table does not have a supported single-field primary key.');
  if Fields[PrimaryKeyFieldIndex].TypeCode = ParadoxLong then
  begin
    if (Fields[PrimaryKeyFieldIndex].Length <> 4) then
      raise EDBParadoxDMLValidationError.Create(
        'The Long primary key does not have its supported four-byte width.');
  end
  else if Fields[PrimaryKeyFieldIndex].TypeCode = ParadoxAutoIncrement then
  begin
    if Fields[PrimaryKeyFieldIndex].Length <> 4 then
      raise EDBParadoxDMLValidationError.Create(
        'The autoincrement primary key must have a four-byte width.');
  end
  else if Fields[PrimaryKeyFieldIndex].TypeCode = ParadoxAlpha then
  begin
    if (Fields[PrimaryKeyFieldIndex].Length <= 0) or
      (Fields[PrimaryKeyFieldIndex].Length > High(Byte)) then
      raise EDBParadoxDMLValidationError.Create(
        'The Alpha primary key has an unsupported width.');
  end
  else
    raise EDBParadoxDMLValidationError.Create(
      'The primary key must be an Alpha or Long field.');

  for Index := 0 to High(Fields) do
    case Fields[Index].TypeCode of
      ParadoxMemo, ParadoxFormattedMemo, ParadoxBlob, ParadoxOle, ParadoxGraphic:
        begin
          if not AllowMemo then
            raise EDBParadoxDMLValidationError.CreateFmt(
              'Memo/blob field "%s" is not writable without a family memo writer.',
              [Fields[Index].Name]);
          if Fields[Index].Length < 10 then
            raise EDBParadoxDMLValidationError.CreateFmt(
              'Memo/blob field "%s" is shorter than its reference header.',
              [Fields[Index].Name]);
        end;
      ParadoxAlpha:
        if (Fields[Index].Length <= 0) or
          (Fields[Index].Length > High(Byte)) then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Alpha field "%s" has an unsupported width.',
            [Fields[Index].Name]);
      ParadoxShort:
        if Fields[Index].Length <> 2 then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Short field "%s" must be two bytes.', [Fields[Index].Name]);
      ParadoxLong, ParadoxAutoIncrement:
        if Fields[Index].Length <> 4 then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Long field "%s" must be four bytes.', [Fields[Index].Name]);
      ParadoxDate:
        if Fields[Index].Length <> 4 then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Date field "%s" must be four bytes.', [Fields[Index].Name]);
      ParadoxNumber:
        if Fields[Index].Length <> 8 then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Number field "%s" must be eight bytes.', [Fields[Index].Name]);
      ParadoxBcd:
        if Fields[Index].Length <> 17 then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'BCD field "%s" must be 17 bytes.', [Fields[Index].Name]);
      ParadoxLogical:
        if Fields[Index].Length <> 1 then
          raise EDBParadoxDMLValidationError.CreateFmt(
            'Logical field "%s" must be one byte.', [Fields[Index].Name]);
    else
      raise EDBParadoxDMLValidationError.CreateFmt(
        'Field "%s" is not supported for DML.', [Fields[Index].Name]);
    end;

  SetLength(UsedFields, Length(Fields));
  if Length(UsedFields) > 0 then
    FillChar(UsedFields[0], Length(UsedFields) * SizeOf(Boolean), 0);
  case Plan.StatementType of
    dpdInsert:
      begin
        if Length(Plan.InsertFields) > Length(Fields) then
          raise EDBParadoxDMLValidationError.Create(
            'INSERT specifies more fields than the table contains.');
        if Length(Plan.InsertParameters) <> Length(Plan.InsertFields) then
          raise EDBParadoxDMLValidationError.Create(
            'INSERT must provide one value for each listed field.');
        for Index := 0 to High(Plan.InsertFields) do
        begin
          FieldIndex := FindField(Fields, Plan.InsertFields[Index]);
          if FieldIndex < 0 then
            raise EDBParadoxDMLValidationError.CreateFmt(
              'INSERT field "%s" does not exist.',
              [Plan.InsertFields[Index]]);
          if UsedFields[FieldIndex] then
            raise EDBParadoxDMLValidationError.CreateFmt(
              'INSERT field "%s" is specified more than once.',
              [Plan.InsertFields[Index]]);
          if Fields[FieldIndex].TypeCode = ParadoxAutoIncrement then
            raise EDBParadoxDMLValidationError.CreateFmt(
              'INSERT cannot provide autoincrement field "%s".', [Fields[FieldIndex].Name]);
          UsedFields[FieldIndex] := True;
          Param := FindParameter(Params, Plan.InsertParameters[Index]);
          ValueFromParameter(Param, Fields[FieldIndex], AlphaCodePage);
        end;
      end;
    dpdUpdate:
      begin
        if Length(Plan.Assignments) = 0 then
          raise EDBParadoxDMLValidationError.Create(
            'UPDATE must assign at least one field.');
        for Index := 0 to High(Plan.Assignments) do
        begin
          FieldIndex := FindField(Fields, Plan.Assignments[Index].FieldName);
          if FieldIndex < 0 then
            raise EDBParadoxDMLValidationError.CreateFmt(
              'UPDATE field "%s" does not exist.',
              [Plan.Assignments[Index].FieldName]);
          if FieldIndex = PrimaryKeyFieldIndex then
            raise EDBParadoxDMLValidationError.Create(
              'Updating the primary key is not supported.');
          for OtherIndex := 0 to Index - 1 do
            if SameText(Plan.Assignments[Index].FieldName,
              Plan.Assignments[OtherIndex].FieldName) then
              raise EDBParadoxDMLValidationError.CreateFmt(
                'UPDATE field "%s" is assigned more than once.',
                [Plan.Assignments[Index].FieldName]);
          Param := FindParameter(Params,
            Plan.Assignments[Index].ParameterName);
          ValueFromParameter(Param, Fields[FieldIndex], AlphaCodePage);
        end;
        if FindField(Fields, Plan.WhereField) <> PrimaryKeyFieldIndex then
          raise EDBParadoxDMLValidationError.Create(
            'UPDATE must target the complete primary key.');
        Param := FindParameter(Params, Plan.WhereParameter);
        if Param.IsNull then
          raise EDBParadoxDMLValidationError.Create(
            'The primary-key parameter cannot be NULL.');
        if ValueFromParameter(Param, Fields[PrimaryKeyFieldIndex], AlphaCodePage) = '' then
          raise EDBParadoxDMLValidationError.Create(
            'The primary-key parameter cannot be empty.');
      end;
    dpdDelete:
      begin
        if FindField(Fields, Plan.WhereField) <> PrimaryKeyFieldIndex then
          raise EDBParadoxDMLValidationError.Create(
            'DELETE must target the complete primary key.');
        Param := FindParameter(Params, Plan.WhereParameter);
        if Param.IsNull then
          raise EDBParadoxDMLValidationError.Create(
            'The primary-key parameter cannot be NULL.');
        if ValueFromParameter(Param, Fields[PrimaryKeyFieldIndex], AlphaCodePage) = '' then
          raise EDBParadoxDMLValidationError.Create(
            'The primary-key parameter cannot be empty.');
      end;
  end;
  CheckNoUnusedParams(Params, Plan);
end;

function PrepareDBParadoxDML(const Plan: TDBParadoxDMLPlan;
  const Fields: TDBParadoxRecordFields; PrimaryKeyFieldIndex: SizeInt;
  Params: TParams; const ExistingValues: TDBParadoxRecordValues;
  AllowMemo: Boolean; AlphaCodePage: Word): TDBParadoxPreparedDML;
var
  Index, FieldIndex: SizeInt;
  Param: TParam;
  KeyField: TDBParadoxRecordField;
  KeyValues: TDBParadoxRecordValues;
begin
  ValidateDBParadoxDMLPlan(Plan, Fields, PrimaryKeyFieldIndex, Params,
    AllowMemo, AlphaCodePage);
  Result.Values := nil;
  Result.PrimaryKey := nil;

  case Plan.StatementType of
    dpdInsert:
      begin
        SetLength(Result.Values, Length(Fields));
        for Index := 0 to High(Plan.InsertFields) do
        begin
          FieldIndex := FindField(Fields, Plan.InsertFields[Index]);
          Param := FindParameter(Params, Plan.InsertParameters[Index]);
          Result.Values[FieldIndex] :=
            ValueFromParameter(Param, Fields[FieldIndex], AlphaCodePage);
        end;
      end;
    dpdUpdate:
      begin
        if Length(ExistingValues) <> Length(Fields) then
          raise EDBParadoxDMLValidationError.Create(
            'The existing row does not match the table schema.');
        Result.Values := Copy(ExistingValues, 0, Length(ExistingValues));
        for Index := 0 to High(Plan.Assignments) do
        begin
          FieldIndex := FindField(Fields, Plan.Assignments[Index].FieldName);
          Param := FindParameter(Params, Plan.Assignments[Index].ParameterName);
          Result.Values[FieldIndex] := ValueFromParameter(Param, Fields[FieldIndex], AlphaCodePage);
        end;
      end;
    dpdDelete:
      if Length(ExistingValues) <> 0 then
        raise EDBParadoxDMLValidationError.Create(
          'DELETE does not accept row-value assignments.');
  end;

  if Plan.StatementType <> dpdInsert then
  begin
    Param := FindParameter(Params, Plan.WhereParameter);
    KeyField := Fields[PrimaryKeyFieldIndex];
    KeyValues := [ValueFromParameter(Param, KeyField, AlphaCodePage)];
    Result.PrimaryKey := EncodeDBParadoxRecord([KeyField], KeyValues, nil, AlphaCodePage);
  end
  else
  begin
    Result.PrimaryKey := EncodeDBParadoxRecord([Fields[PrimaryKeyFieldIndex]],
      [Result.Values[PrimaryKeyFieldIndex]], nil, AlphaCodePage);
  end;
end;

end.
