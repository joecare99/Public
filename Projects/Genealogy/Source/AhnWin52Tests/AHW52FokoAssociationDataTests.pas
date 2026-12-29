unit AHW52FokoAssociationDataTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TAHW52FokoAssociationDataTests = class(TTestCase)
  published
    procedure ReadsTenantAssociationsWithoutWriting;
  end;

implementation

uses
  Classes, SysUtils, Forms, md5, AHNDatenmodul,
  TenantSessionContracts, ConfiguredTenantSession, AHW52FokoAssociationSource,
  AHW52ConfiguredFokoAssociationSource;

type
  TTestConfiguredSession = class(TInterfacedObject, IConfiguredTenantSession)
  private
    FModule: TDataModule2;
  public
    function ActiveModule: TDataModule2;
    function ActiveDirectory: string;
    function Capabilities: TTenantSessionCapabilities;
  end;

function TTestConfiguredSession.ActiveModule: TDataModule2;
begin
  Result := FModule;
end;

function TTestConfiguredSession.ActiveDirectory: string;
begin
  Result := FModule.ReadOnlyPersonSelectionDirectory;
end;

function TTestConfiguredSession.Capabilities: TTenantSessionCapabilities;
begin
  Result.CanRead := FModule <> nil;
  Result.CanEdit := False;
  Result.CanSwitch := False;
  Result.CanCreate := False;
end;

procedure WriteSyntheticTable(const FileName, FieldName, Value: string);
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldWidth = 40;
var
  Data: TBytes;
  Stream: TFileStream;
  Offset: Integer;
begin
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  Data[0] := FieldWidth;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 1;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := 1;
  Data[$39] := $0C;
  Data[$78] := $01;
  Data[$79] := FieldWidth;
  Offset := $78 + 6 + 4 + 261;
  Move(FieldName[1], Data[Offset], Length(FieldName));
  Inc(Offset, Length(FieldName) + 1 + SizeOf(Word));
  Move('DBWINUS0', Data[Offset], Length('DBWINUS0'));
  Move(Value[1], Data[HeaderSize + 6], Length(Value));
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure TAHW52FokoAssociationDataTests.ReadsTenantAssociationsWithoutWriting;
var
  Id: TGUID;
  Directory, PersonFile, AssociationFile: string;
  PersonHash, AssociationHash: TMD5Digest;
  Module: TDataModule2;
  SessionObject: TTestConfiguredSession;
  Session: IConfiguredTenantSession;
  Source: IAHW52FokoAssociationSource;
  Values: TStringList;
  MissingRejected: Boolean;
begin
  Application.Initialize;
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-foko-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  PersonFile := IncludeTrailingPathDelimiter(Directory) + 'AWD.DB';
  AssociationFile := IncludeTrailingPathDelimiter(Directory) + 'FKMG.DB';
  Module := nil;
  Values := TStringList.Create;
  try
    WriteSyntheticTable(PersonFile, 'Name', 'Person');
    WriteSyntheticTable(AssociationFile, 'TX', 'Verein Alpha');
    PersonHash := MD5File(PersonFile);
    AssociationHash := MD5File(AssociationFile);
    Module := TDataModule2.Create(nil);
    Module.InitializeReadOnlyPersonSelection(Directory);
    SessionObject := TTestConfiguredSession.Create;
    SessionObject.FModule := Module;
    Session := SessionObject;
    Source := CreateAHW52ConfiguredFokoAssociationSource(Session);
    Source.ReadAssociations(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Verein Alpha', Values[0]);
    Source := nil;
    Session := nil;
    FreeAndNil(Module);
    AssertEquals(MD5Print(PersonHash), MD5Print(MD5File(PersonFile)));
    AssertEquals(MD5Print(AssociationHash), MD5Print(MD5File(AssociationFile)));
    AssertTrue(DeleteFile(AssociationFile));
    Module := TDataModule2.Create(nil);
    Module.InitializeReadOnlyPersonSelection(Directory);
    MissingRejected := False;
    try
      Module.ReadConfiguredFokoAssociations(Values);
    except
      on E: EFOpenError do MissingRejected := True;
    end;
    AssertTrue('Missing FKMG must be reported.', MissingRejected);
  finally
    Source := nil;
    Session := nil;
    Module.Free;
    Values.Free;
    DeleteFile(AssociationFile);
    DeleteFile(PersonFile);
    RemoveDir(Directory);
  end;
end;

initialization
  RegisterTest(TAHW52FokoAssociationDataTests);

end.
