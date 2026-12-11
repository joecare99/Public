program DBParadoxBDETemplateGenerator;

{$APPTYPE CONSOLE}

uses
  SysUtils, DB, DBTables;

var
  OutputDirectory: string;
  Database: TDatabase;
  Table: TTable;
begin
  Database := nil;
  Table := nil;
  try
    if ParamCount <> 1 then
      raise Exception.Create(
        'Usage: DBParadoxBDETemplateGenerator <output-directory>');
    OutputDirectory := ExpandFileName(ParamStr(1));
    if not ForceDirectories(OutputDirectory) then
      raise Exception.Create('Cannot create template directory');

    Session.PrivateDir := IncludeTrailingPathDelimiter(OutputDirectory) + 'private';
    Session.NetFileDir := Session.PrivateDir;
    if not ForceDirectories(Session.PrivateDir) then
      raise Exception.Create('Cannot create isolated BDE private directory');

    Database := TDatabase.Create(nil);
    Table := TTable.Create(nil);
    Database.DatabaseName := 'ParadoxTemplateGenerator';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := OutputDirectory;
    Database.Connected := True;

    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, True);
    Table.FieldDefs.Add('Label', ftString, 8, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    WriteLn('TEMPLATE_DATABASE=', IncludeTrailingPathDelimiter(OutputDirectory) +
      'Synthetic.DB');
    WriteLn('TEMPLATE_PRIMARY_INDEX=', IncludeTrailingPathDelimiter(OutputDirectory) +
      'Synthetic.PX');
    WriteLn('RESULT=CREATED');
  except
    on E: Exception do
    begin
      WriteLn(ErrOutput, 'ERROR=', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
  Table.Free;
  Database.Free;
end.
