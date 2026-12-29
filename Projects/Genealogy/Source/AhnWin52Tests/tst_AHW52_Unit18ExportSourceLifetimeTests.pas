unit tst_AHW52_Unit18ExportSourceLifetimeTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52Unit18ExportSourceLifetime = class(TTestCase)
  published
    procedure ReleasedDataSetRejectsEveryOperation;
    procedure ReleasingSourceDoesNotOwnDataSet;
    procedure DataSetDestroyedDuringExportStopsIteration;
    procedure DataModuleCloseInvalidatesBoundSource;
  end;

implementation

uses
  Classes, DB, MemDS, SysUtils, Unit18DataSetExportSource,
  Unit18ExportWorkflow, AHNDatenmodul;

type
  TDestroyingWriter = class(TInterfacedObject, IUnit18TextWriter)
  public
    DataSetOwner: TComponent;
    LinesWritten: Integer;
    procedure WriteLine(const LineText: string);
    procedure Close;
  end;

procedure TDestroyingWriter.WriteLine(const LineText: string);
begin
  if LineText = '' then ;
  Inc(LinesWritten);
  FreeAndNil(DataSetOwner);
end;

procedure TDestroyingWriter.Close;
begin
end;

procedure PreserveDate(InputText: AnsiString; var OutputText: AnsiString);
begin
  OutputText := InputText;
end;

procedure TTestAHW52Unit18ExportSourceLifetime.ReleasedDataSetRejectsEveryOperation;
var
  DataSetOwner: TComponent;
  DataSet: TMemDataset;
  Source: IUnit18ExportSource;
  Operation: Integer;
  Rejected: Boolean;
begin
  DataSetOwner := TComponent.Create(nil);
  try
    DataSet := TMemDataset.Create(DataSetOwner);
    Source := TUnit18DataSetExportSource.Create(DataSet);
    FreeAndNil(DataSetOwner);
    for Operation := 0 to 3 do
    begin
      Rejected := False;
      try
        case Operation of
          0: Source.First;
          1: Source.EOF;
          2: Source.CurrentRow;
          3: Source.Next;
        end;
      except
        on E: EUnit18ExportSourceUnavailable do
          Rejected := True;
      end;
      AssertTrue('Released dataset must reject operation ' +
        IntToStr(Operation), Rejected);
    end;
  finally
    Source := nil;
    DataSetOwner.Free;
  end;
end;

procedure TTestAHW52Unit18ExportSourceLifetime.ReleasingSourceDoesNotOwnDataSet;
var
  DataSet: TMemDataset;
  Source: IUnit18ExportSource;
begin
  DataSet := TMemDataset.Create(nil);
  try
    Source := TUnit18DataSetExportSource.Create(DataSet);
    AssertTrue(Source <> nil);
    Source := nil;
    DataSet.FieldDefs.Add('Nummer', ftInteger);
    DataSet.CreateTable;
    DataSet.Open;
    AssertTrue(DataSet.Active);
  finally
    DataSet.Free;
  end;
end;

procedure TTestAHW52Unit18ExportSourceLifetime.DataSetDestroyedDuringExportStopsIteration;
var
  DataSetOwner: TComponent;
  DataSet: TMemDataset;
  Source: IUnit18ExportSource;
  Writer: TDestroyingWriter;
  WriterInterface: IUnit18TextWriter;
  Rejected: Boolean;
begin
  DataSetOwner := TComponent.Create(nil);
  Writer := nil;
  try
    DataSet := TMemDataset.Create(DataSetOwner);
    DataSet.FieldDefs.Add('Nummer', ftInteger);
    DataSet.CreateTable;
    DataSet.Open;
    Source := TUnit18DataSetExportSource.Create(DataSet);
    Writer := TDestroyingWriter.Create;
    WriterInterface := Writer;
    Writer.DataSetOwner := DataSetOwner;
    DataSetOwner := nil;
    Rejected := False;
    try
      WriteUnit18ExportFile(Source, WriterInterface, @PreserveDate);
    except
      on E: EUnit18ExportSourceUnavailable do
        Rejected := True;
    end;
    AssertTrue('An invalidated export source must stop iteration.', Rejected);
    AssertEquals(2, Writer.LinesWritten);
  finally
    if Writer <> nil then
      Writer.DataSetOwner.Free;
    WriterInterface := nil;
    Source := nil;
    DataSetOwner.Free;
  end;
end;

procedure TTestAHW52Unit18ExportSourceLifetime.DataModuleCloseInvalidatesBoundSource;
var
  DataModule: TDataModule2;
  Source: IUnit18ExportSource;
  Rejected: Boolean;
begin
  DataModule := TDataModule2.Create(nil);
  Source := nil;
  try
    AssertTrue('The data module must provide Table16.', DataModule.Table16 <> nil);
    Source := TUnit18DataSetExportSource.Create(DataModule.Table16,
      DataModule);
    DataModule.CloseDataAccess;
    Rejected := False;
    try
      Source.EOF;
    except
      on E: EUnit18ExportSourceUnavailable do
        Rejected := True;
    end;
    AssertTrue('Closing the data module must invalidate its export source.',
      Rejected);
  finally
    Source := nil;
    DataModule.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52Unit18ExportSourceLifetime);

end.
