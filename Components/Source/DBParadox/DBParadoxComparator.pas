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
    procedure RegisterComparator(const AComparator: IComparator);
    { Names are matched exactly; unknown names are not substituted. }
    function GetComparator(const AName: string): IComparator;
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

procedure TDBParadoxComparatorFactory.RegisterComparator(
  const AComparator: IComparator);
var
  Name: string;
  Index: SizeInt;
begin
  if AComparator = nil then
    raise EDBParadoxComparatorError.Create('Cannot register a nil comparator.');
  Name := AComparator.GetCompName;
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
