unit AHW52FokoEditorFormTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TAHW52FokoEditorFormTests = class(TTestCase)
  published
    procedure StreamsReferenceFinishButton;
    procedure DisplaysRowsReadOnly;
    procedure ReportsEmptyFokoFile;
    procedure RejectsWritableDataSet;
  end;

implementation

uses
  Classes, SysUtils, DB, BufDataset, Forms, Buttons,
  AHNFokoBearbeiten, AHW52FokoEditorRepository, AHW52BufDataset;
type
  TTestRepository = class(TInterfacedObject, IAHW52FokoEditorRepository)
  private
    FDataSet: TBufDataset;
  public
    constructor Create(ADataSet: TBufDataset);
    destructor Destroy; override;
    function OpenRows: TBufDataset;
  end;

constructor TTestRepository.Create(ADataSet: TBufDataset);
begin
  inherited Create;
  FDataSet := ADataSet;
end;

destructor TTestRepository.Destroy;
begin
  FDataSet.Free;
  inherited Destroy;
end;

function TTestRepository.OpenRows: TBufDataset;
begin
  Result := FDataSet;
  FDataSet := nil;
end;

function CreateRows(const AAddRecord: Boolean): TBufDataset;
const
  FieldNames: array[0..13] of string = (
    'GV', 'MNR', 'NAME', 'BEKENN', 'STAAT', 'PLZ_KZ', 'ORT',
    'TER', 'MK', 'VON', 'BIS', 'ZTRL', 'KORRDAT', 'STD');
var
  Index: Integer;
begin
  Result := TAHW52BufDataset.Create(nil);
  for Index := Low(FieldNames) to High(FieldNames) do
    Result.FieldDefs.Add(FieldNames[Index], ftString, 32);
  Result.CreateDataset;
  Result.Open;
  if AAddRecord then
  begin
    Result.Append;
    Result.FieldByName('NAME').AsString := 'Musterverein';
    Result.FieldByName('ORT').AsString := 'Musterort';
    Result.Post;
  end;
  Result.ReadOnly := True;
end;

procedure TAHW52FokoEditorFormTests.StreamsReferenceFinishButton;
var
  Form: TForm21;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  try
    AssertTrue(Form.FindComponent('sbtFertig') is TSpeedButton);
    AssertTrue(Assigned(Form.sbtFertig.OnClick));
  finally
    Form.Free;
  end;
end;

procedure TAHW52FokoEditorFormTests.DisplaysRowsReadOnly;
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  Repository := TTestRepository.Create(CreateRows(True));
  try
    Form.SetRepository(Repository);
    AssertTrue(Form.dbgFoko.ReadOnly);
    AssertTrue((Form.dbgFoko.DataSource.DataSet as TBufDataset).ReadOnly);
    AssertEquals('1 Eintrag (nur Lesen).', Form.lblStatus.Caption);
    AssertEquals('Musterverein',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);
  finally
    Form.Free;
    Repository := nil;
  end;
end;

procedure TAHW52FokoEditorFormTests.ReportsEmptyFokoFile;
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  Repository := TTestRepository.Create(CreateRows(False));
  try
    Form.SetRepository(Repository);
    AssertEquals('Die FOKO-Datei enthält keine Einträge.',
      Form.lblStatus.Caption);
  finally
    Form.Free;
    Repository := nil;
  end;
end;

procedure TAHW52FokoEditorFormTests.RejectsWritableDataSet;
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
  DataSet: TBufDataset;
  Raised: Boolean;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  DataSet := CreateRows(False);
  DataSet.ReadOnly := False;
  Repository := TTestRepository.Create(DataSet);
  Raised := False;
  try
    try
      Form.SetRepository(Repository);
    except
      on E: EDatabaseError do Raised := True;
    end;
    AssertTrue('Writable FOKO data must not be bound to the editor.', Raised);
  finally
    Form.Free;
    Repository := nil;
  end;
end;

initialization
  RegisterTest(TAHW52FokoEditorFormTests);

end.
