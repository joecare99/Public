unit tst_DBParadoxFamilyLock;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestDBParadoxFamilyLock = class(TTestCase)
  published
    procedure LockExcludesAnotherWriterAndPersistsAfterRelease;
    procedure ReadOnlyMissingLockDoesNotCreateAFile;
    procedure ExistingReadLocksShareAndExcludeWriters;
    procedure ReadOnlyLockRejectsDirectory;
    procedure ExistingLockWorksInUnicodeDirectory;
    procedure EmptyTablePathIsRejected;
  end;

implementation

uses
  Classes, SysUtils, DBParadoxFamilyLock;

function NewScratchDirectory: string;
begin
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'DBParadoxFamilyLock-' + IntToHex(Random(MaxInt), 8);
  if not ForceDirectories(Result) then
    raise Exception.CreateFmt('Cannot create test directory "%s".', [Result]);
end;

procedure TTestDBParadoxFamilyLock.
  LockExcludesAnotherWriterAndPersistsAfterRelease;
var
  Directory: string;
  TableFileName: string;
  LockFileName: string;
  FirstLock: TDBParadoxFamilyLock;
  SecondLock: TDBParadoxFamilyLock;
  ContentionDetected: Boolean;
begin
  Randomize;
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  LockFileName := TableFileName + '.dbparadox.lock';
  FirstLock := nil;
  SecondLock := nil;
  try
    FirstLock := TDBParadoxFamilyLock.Create(TableFileName);
    CheckEquals(ExpandFileName(LockFileName), FirstLock.LockPath);
    CheckTrue(FileExists(LockFileName));

    ContentionDetected := False;
    try
      SecondLock := TDBParadoxFamilyLock.Create(TableFileName);
    except
      on E: EDBParadoxFamilyLockError do
        ContentionDetected := True;
    end;
    CheckTrue(ContentionDetected);
    CheckTrue(FileExists(LockFileName));

    FirstLock.Free;
    FirstLock := nil;
    SecondLock := TDBParadoxFamilyLock.Create(TableFileName);
    CheckTrue(FileExists(LockFileName));
  finally
    SecondLock.Free;
    FirstLock.Free;
    if FileExists(LockFileName) then
      DeleteFile(LockFileName);
    if DirectoryExists(Directory) then
      RemoveDir(Directory);
  end;
end;

procedure TTestDBParadoxFamilyLock.ReadOnlyMissingLockDoesNotCreateAFile;
var
  Directory, TableFileName: string;
  Lock: TDBParadoxFamilyLock;
begin
  Randomize;
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  Lock := nil;
  try
    Lock := TDBParadoxFamilyLock.Create(TableFileName, True);
    CheckFalse(Lock.Locked);
    CheckFalse(FileExists(Lock.LockPath));
  finally
    Lock.Free;
    RemoveDir(Directory);
  end;
end;

procedure TTestDBParadoxFamilyLock.ExistingReadLocksShareAndExcludeWriters;
var
  Directory, TableFileName, LockFileName: string;
  FirstReader, SecondReader, Writer: TDBParadoxFamilyLock;
  ContentionDetected: Boolean;
begin
  Randomize;
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  LockFileName := TableFileName + '.dbparadox.lock';
  FirstReader := nil;
  SecondReader := nil;
  Writer := nil;
  try
    Writer := TDBParadoxFamilyLock.Create(TableFileName);
    FreeAndNil(Writer);
    FirstReader := TDBParadoxFamilyLock.Create(TableFileName, True);
    SecondReader := TDBParadoxFamilyLock.Create(TableFileName, True);
    CheckTrue(FirstReader.Locked);
    CheckTrue(SecondReader.Locked);
    ContentionDetected := False;
    try
      Writer := TDBParadoxFamilyLock.Create(TableFileName);
    except
      on E: EDBParadoxFamilyLockError do
        ContentionDetected := True;
    end;
    CheckTrue(ContentionDetected);
    FreeAndNil(SecondReader);
    FreeAndNil(FirstReader);
    Writer := TDBParadoxFamilyLock.Create(TableFileName);
    CheckTrue(Writer.Locked);
  finally
    Writer.Free;
    SecondReader.Free;
    FirstReader.Free;
    DeleteFile(LockFileName);
    RemoveDir(Directory);
  end;
end;

procedure TTestDBParadoxFamilyLock.ReadOnlyLockRejectsDirectory;
var
  Directory, TableFileName, LockDirectory: string;
  Lock: TDBParadoxFamilyLock;
  Rejected: Boolean;
begin
  Randomize;
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  LockDirectory := TableFileName + '.dbparadox.lock';
  Lock := nil;
  try
    CheckTrue(CreateDir(LockDirectory));
    Rejected := False;
    try
      Lock := TDBParadoxFamilyLock.Create(TableFileName, True);
    except
      on E: EDBParadoxFamilyLockError do
        Rejected := True;
    end;
    CheckTrue(Rejected);
    CheckTrue(DirectoryExists(LockDirectory));
  finally
    Lock.Free;
    RemoveDir(LockDirectory);
    RemoveDir(Directory);
  end;
end;

procedure TTestDBParadoxFamilyLock.ExistingLockWorksInUnicodeDirectory;
var
  Directory, UnicodeDirectory, TableFileName, LockFileName: string;
  Writer, Reader: TDBParadoxFamilyLock;
begin
  Randomize;
  Directory := NewScratchDirectory;
  UnicodeDirectory := IncludeTrailingPathDelimiter(Directory) +
    'tenant-' + #$E4#$B8#$AD;
  TableFileName := IncludeTrailingPathDelimiter(UnicodeDirectory) +
    'Synthetic.DB';
  LockFileName := TableFileName + '.dbparadox.lock';
  Writer := nil;
  Reader := nil;
  try
    CheckTrue(CreateDir(UnicodeDirectory));
    Writer := TDBParadoxFamilyLock.Create(TableFileName);
    CheckTrue(FileExists(LockFileName));
    FreeAndNil(Writer);
    Reader := TDBParadoxFamilyLock.Create(TableFileName, True);
    CheckTrue(Reader.Locked);
  finally
    Reader.Free;
    Writer.Free;
    DeleteFile(LockFileName);
    RemoveDir(UnicodeDirectory);
    RemoveDir(Directory);
  end;
end;

procedure TTestDBParadoxFamilyLock.EmptyTablePathIsRejected;
var
  RaisedExpectedError: Boolean;
  Lock: TDBParadoxFamilyLock;
begin
  RaisedExpectedError := False;
  Lock := nil;
  try
    try
      Lock := TDBParadoxFamilyLock.Create('');
    except
      on E: EDBParadoxFamilyLockError do
        RaisedExpectedError := True;
    end;
    CheckTrue(RaisedExpectedError);
  finally
    Lock.Free;
  end;
end;

initialization
  RegisterTest(TTestDBParadoxFamilyLock);

end.
