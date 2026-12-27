unit AHW52ConfiguredGraphicSnapshot;

{$mode objfpc}{$H+}

interface

uses DB, GenealogyDataModule, AHW52GraphicSnapshot;

function LoadConfiguredGraphicSnapshot(AModule: TGenealogyDataModule;
  ASource: TDataSource): IAHW52GraphicSnapshot;

implementation

uses SysUtils, Generics.Collections;

type
  TIntList = specialize TList<Integer>;
  TPersonIndex = specialize TDictionary<LongInt, Integer>;
  TMarriageIndex = specialize TDictionary<LongInt, TIntList>;
  TOwnedIndexLists = specialize TObjectList<TIntList>;

  TConfiguredGraphicSnapshot = class(TInterfacedObject, IAHW52GraphicSnapshot)
  private
    FPeople: TAHW52GraphicPeople;
    FMarriages: TAHW52GraphicMarriages;
    FPersonIndexes: TPersonIndex;
    FMarriageIndexes: TMarriageIndex;
    FChildrenByFather, FChildrenByMother: TMarriageIndex;
    FOwnedIndexes: TOwnedIndexLists;
    procedure AddChild(AIndex: Integer; AParent: LongInt; AAsFather: Boolean);
    function ChildIndexes(ANumber: LongInt;
      AAsFather: Boolean): TIntList;
  public
    constructor Create(const APeople: TAHW52GraphicPeople;
      const AMarriages: TAHW52GraphicMarriages);
    destructor Destroy; override;
    function PersonByNumber(ANumber: LongInt;
      out APerson: TAHW52GraphicPerson): Boolean;
    function PersonCount: Integer;
    function PersonAt(AIndex: Integer): TAHW52GraphicPerson;
    function MarriagesFor(ANumber: LongInt): TAHW52GraphicMarriages;
    function ChildrenFor(ANumber: LongInt;
      AAsFather: Boolean): TAHW52GraphicNumbers;
  end;

constructor TConfiguredGraphicSnapshot.Create(
  const APeople: TAHW52GraphicPeople;
  const AMarriages: TAHW52GraphicMarriages);
var
  I: Integer;
  List: TIntList;
begin
  inherited Create;
  FPeople := APeople;
  FMarriages := AMarriages;
  FPersonIndexes := TPersonIndex.Create;
  FMarriageIndexes := TMarriageIndex.Create;
  FChildrenByFather := TMarriageIndex.Create;
  FChildrenByMother := TMarriageIndex.Create;
  FOwnedIndexes := TOwnedIndexLists.Create(True);
  for I := 0 to High(FPeople) do
  begin
    FPersonIndexes.Add(FPeople[I].Number, I);
    AddChild(I, FPeople[I].Father, True);
    AddChild(I, FPeople[I].Mother, False);
  end;
  for I := 0 to High(FMarriages) do
  begin
    if not FMarriageIndexes.TryGetValue(FMarriages[I].OwnerNumber, List) then
    begin
      List := TIntList.Create;
      FOwnedIndexes.Add(List);
      FMarriageIndexes.Add(FMarriages[I].OwnerNumber, List);
    end;
    List.Add(I);
  end;
end;

destructor TConfiguredGraphicSnapshot.Destroy;
begin
  FOwnedIndexes.Free;
  FChildrenByMother.Free;
  FChildrenByFather.Free;
  FMarriageIndexes.Free;
  FPersonIndexes.Free;
  inherited Destroy;
end;

procedure TConfiguredGraphicSnapshot.AddChild(AIndex: Integer;
  AParent: LongInt; AAsFather: Boolean);
var
  Index: TMarriageIndex;
  List: TIntList;
begin
  if AParent <= 0 then Exit;
  if AAsFather then Index := FChildrenByFather
  else Index := FChildrenByMother;
  if not Index.TryGetValue(AParent, List) then
  begin
    List := TIntList.Create;
    FOwnedIndexes.Add(List);
    Index.Add(AParent, List);
  end;
  List.Add(AIndex);
end;

function TConfiguredGraphicSnapshot.ChildIndexes(ANumber: LongInt;
  AAsFather: Boolean): TIntList;
var
  Index: TMarriageIndex;
begin
  if AAsFather then Index := FChildrenByFather
  else Index := FChildrenByMother;
  if not Index.TryGetValue(ANumber, Result) then Result := nil;
end;

function TConfiguredGraphicSnapshot.PersonByNumber(ANumber: LongInt;
  out APerson: TAHW52GraphicPerson): Boolean;
var
  Index: Integer;
begin
  Result := FPersonIndexes.TryGetValue(ANumber, Index);
  if Result then APerson := FPeople[Index]
  else APerson := Default(TAHW52GraphicPerson);
end;

function TConfiguredGraphicSnapshot.PersonCount: Integer;
begin
  Result := Length(FPeople);
end;

function TConfiguredGraphicSnapshot.PersonAt(AIndex: Integer): TAHW52GraphicPerson;
begin
  if (AIndex < 0) or (AIndex >= Length(FPeople)) then
    raise EArgumentOutOfRangeException.Create('AIndex');
  Result := FPeople[AIndex];
end;

function TConfiguredGraphicSnapshot.MarriagesFor(ANumber: LongInt):
  TAHW52GraphicMarriages;
var
  List: TIntList;
  I: Integer;
begin
  if not FMarriageIndexes.TryGetValue(ANumber, List) then Exit(nil);
  SetLength(Result, List.Count);
  for I := 0 to List.Count - 1 do Result[I] := FMarriages[List[I]];
end;

function TConfiguredGraphicSnapshot.ChildrenFor(ANumber: LongInt;
  AAsFather: Boolean): TAHW52GraphicNumbers;
var
  List: TIntList;
  I: Integer;
begin
  List := ChildIndexes(ANumber, AAsFather);
  if List = nil then Exit(nil);
  SetLength(Result, List.Count);
  for I := 0 to List.Count - 1 do Result[I] := FPeople[List[I]].Number;
end;

function LoadConfiguredGraphicSnapshot(AModule: TGenealogyDataModule;
  ASource: TDataSource): IAHW52GraphicSnapshot;
var
  People: TAHW52GraphicPeople;
  Marriages: TAHW52GraphicMarriages;
begin
  if AModule = nil then
    raise EArgumentNilException.Create('AModule');
  AModule.ReadConfiguredGraphicSnapshot(ASource, People, Marriages);
  Result := TConfiguredGraphicSnapshot.Create(People, Marriages);
end;

end.
