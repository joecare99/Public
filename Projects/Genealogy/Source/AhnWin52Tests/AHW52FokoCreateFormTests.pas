unit AHW52FokoCreateFormTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TAHW52FokoCreateFormTests = class(TTestCase)
  published
    procedure LoadsAssociationsAndKeepsCreationDisabled;
    procedure ClearsStaleAssociationsOnFailure;
    procedure CancelClosesWithoutCreating;
  end;

implementation

uses
  Classes, SysUtils, Forms, Controls, AHNFokoErstellen,
  AHW52FokoAssociationSource;

type
  TTestSource = class(TInterfacedObject, IAHW52FokoAssociationSource)
  public
    Fail: Boolean;
    procedure ReadAssociations(AValues: TStrings);
  end;

procedure TTestSource.ReadAssociations(AValues: TStrings);
begin
  AValues.Add('Verein Alpha');
  if Fail then raise Exception.Create('Testfehler');
  AValues.Add('Verein Beta');
end;

procedure TAHW52FokoCreateFormTests.LoadsAssociationsAndKeepsCreationDisabled;
var
  Form: TForm20;
  Source: IAHW52FokoAssociationSource;
begin
  Application.Initialize;
  Form := TForm20.Create(nil);
  Source := TTestSource.Create;
  try
    Form.SetAssociationSource(Source);
    AssertEquals('FOKO-Datei erstellen', Form.Caption);
    AssertEquals(2, Form.lkcVerein.Items.Count);
    AssertEquals('Verein Alpha', Form.lkcVerein.Items[0]);
    AssertTrue(Form.lkcVerein.Enabled);
    AssertFalse(Form.bbtFertig.Enabled);
    AssertTrue(Pos('noch nicht verfügbar', Form.lblStatus.Caption) > 0);
    Form.lkcVerein.ItemIndex := 1;
    Form.edtMitgliedsnummer.Text := '123';
    AssertFalse(Form.bbtFertig.Enabled);
  finally
    Form.Free;
    Source := nil;
  end;
end;

procedure TAHW52FokoCreateFormTests.ClearsStaleAssociationsOnFailure;
var
  Form: TForm20;
  SourceObject: TTestSource;
  Source: IAHW52FokoAssociationSource;
begin
  Application.Initialize;
  Form := TForm20.Create(nil);
  SourceObject := TTestSource.Create;
  Source := SourceObject;
  try
    Form.SetAssociationSource(Source);
    SourceObject.Fail := True;
    Form.SetAssociationSource(Source);
    AssertEquals(0, Form.lkcVerein.Items.Count);
    AssertFalse(Form.lkcVerein.Enabled);
    AssertFalse(Form.bbtFertig.Enabled);
    AssertTrue(Pos('Testfehler', Form.lblStatus.Caption) > 0);
    Form.SetAssociationSource(nil);
    AssertEquals(0, Form.lkcVerein.Items.Count);
    AssertFalse(Form.lkcVerein.Enabled);
    AssertFalse(Form.bbtFertig.Enabled);
  finally
    Form.Free;
    Source := nil;
  end;
end;

procedure TAHW52FokoCreateFormTests.CancelClosesWithoutCreating;
var
  Form: TForm20;
begin
  Application.Initialize;
  Form := TForm20.Create(nil);
  try
    AssertFalse(Form.bbtFertig.Enabled);
    Form.bbtAbbruchClick(Form.bbtAbbruch);
    AssertEquals(mrCancel, Form.ModalResult);
  finally
    Form.Free;
  end;
end;

initialization
  RegisterTest(TAHW52FokoCreateFormTests);

end.
