unit DBParadoxComparator;

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

type
  EDBParadoxComparatorError = class(Exception);
  EDBParadoxComparatorNotFound = class(EDBParadoxComparatorError);

  IComparator = interface
    ['{E56DB6E5-7B7B-4A77-9B9E-96296122DAE4}']
    { Inputs use GetEncoding's code page; the result must be -1, 0 or 1. }
    function Compare(const ALeft, ARight: RawByteString;
      ACaseInsensitive: Boolean): ShortInt;
    function GetEncoding: Word;
    function GetCompName: string;
  end;

  TDBParadoxComparatorFactory = class
  private type
    TRegistration = record
      Name: string;
      Comparator: IComparator;
    end;
  private
    FRegistrations: array of TRegistration;
    FLock: TRTLCriticalSection;
  public
    constructor Create;
    destructor Destroy; override;
    function Clone: TDBParadoxComparatorFactory;
    procedure RegisterComparator(const AComparator: IComparator);
    procedure RegisterComparatorForSortOrder(const ASortOrder: string;
      const AComparator: IComparator);
    { Names are matched exactly; unknown names are not substituted. }
    function GetComparator(const AName: string): IComparator;
    function GetComparatorForSortOrder(const ASortOrder: string): IComparator;
  end;

implementation

constructor TDBParadoxComparatorFactory.Create;
begin
  inherited Create;
  InitCriticalSection(FLock);
end;

destructor TDBParadoxComparatorFactory.Destroy;
begin
  SetLength(FRegistrations, 0);
  DoneCriticalSection(FLock);
  inherited Destroy;
end;

function TDBParadoxComparatorFactory.Clone: TDBParadoxComparatorFactory;
begin
  Result := TDBParadoxComparatorFactory.Create;
  try
    EnterCriticalSection(FLock);
    try
      Result.FRegistrations := Copy(FRegistrations, 0, Length(FRegistrations));
    finally
      LeaveCriticalSection(FLock);
    end;
  except
    Result.Free;
    raise;
  end;
end;

procedure TDBParadoxComparatorFactory.RegisterComparator(
  const AComparator: IComparator);
begin
  if AComparator = nil then
    raise EDBParadoxComparatorError.Create('Cannot register a nil comparator.');
  RegisterComparatorForSortOrder(AComparator.GetCompName, AComparator);
end;

procedure TDBParadoxComparatorFactory.RegisterComparatorForSortOrder(
  const ASortOrder: string; const AComparator: IComparator);
var
  Name: string;
  Index: SizeInt;
begin
  if AComparator = nil then
    raise EDBParadoxComparatorError.Create('Cannot register a nil comparator.');
  Name := ASortOrder;
  if (Name = '') or (Trim(Name) <> Name) then
    raise EDBParadoxComparatorError.Create('The comparator name is invalid.');
  if AComparator.GetEncoding = 0 then
    raise EDBParadoxComparatorError.Create('The comparator encoding is unspecified.');

  EnterCriticalSection(FLock);
  try
    for Index := 0 to High(FRegistrations) do
      if FRegistrations[Index].Name = Name then
        raise EDBParadoxComparatorError.CreateFmt(
          'Comparator "%s" is already registered.', [Name]);
    Index := Length(FRegistrations);
    SetLength(FRegistrations, Index + 1);
    FRegistrations[Index].Name := Name;
    FRegistrations[Index].Comparator := AComparator;
  finally
    LeaveCriticalSection(FLock);
  end;
end;

function TDBParadoxComparatorFactory.GetComparatorForSortOrder(
  const ASortOrder: string): IComparator;
var
  Index: SizeInt;
begin
  Result := nil;
  EnterCriticalSection(FLock);
  try
    for Index := 0 to High(FRegistrations) do
      if SameText(FRegistrations[Index].Name, ASortOrder) then
      begin
        if Result <> nil then
          raise EDBParadoxComparatorError.CreateFmt(
            'Sort order "%s" has ambiguous comparator registrations.', [ASortOrder]);
        Result := FRegistrations[Index].Comparator;
      end;
  finally
    LeaveCriticalSection(FLock);
  end;
  if Result = nil then
    raise EDBParadoxComparatorNotFound.CreateFmt(
      'No comparator is registered for sort order "%s".', [ASortOrder]);
end;

function TDBParadoxComparatorFactory.GetComparator(
  const AName: string): IComparator;
var
  Index: SizeInt;
begin
  EnterCriticalSection(FLock);
  try
    for Index := 0 to High(FRegistrations) do
      if FRegistrations[Index].Name = AName then
        Exit(FRegistrations[Index].Comparator);
  finally
    LeaveCriticalSection(FLock);
  end;
  raise EDBParadoxComparatorNotFound.CreateFmt(
    'Comparator "%s" is not registered.', [AName]);
end;

end.
