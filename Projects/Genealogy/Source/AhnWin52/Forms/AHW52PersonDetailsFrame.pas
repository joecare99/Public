unit AHW52PersonDetailsFrame;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, DB,
  GenealogyDataModuleAccess;

type
  TPersonDetailsDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TAHW52PersonDetailsFrame = class(TFrame)
  published
    Label35: TLabel;
    Label41: TLabel;
    Label63: TLabel;
    Label29: TLabel;
    Label30: TLabel;
    Label31: TLabel;
    Label32: TLabel;
    Label52: TLabel;
    Label33: TLabel;
    Label34: TLabel;
    Label39: TLabel;
    Label40: TLabel;
    Label42: TLabel;
    Label43: TLabel;
    Label60: TLabel;
    Label59: TLabel;
    Label58: TLabel;
    Label57: TLabel;
    Label50: TLabel;
    Label44: TLabel;
    Label45: TLabel;
    Label46: TLabel;
    Label47: TLabel;
    Label49: TLabel;
    Label48: TLabel;
    Shape4: TShape;
    Shape5: TShape;
    DBText2: TDBText;
    Label68: TLabel;
    Label53: TLabel;
    Label99: TLabel;
    Edit32: TEdit;
    DBEdit25: TDBEdit;
    DBEdit57: TDBEdit;
    DBEdit56: TDBEdit;
    DBEdit55: TDBEdit;
    DBEdit60: TDBEdit;
    DBEdit52: TDBEdit;
    DBEdit51: TDBEdit;
    DBEdit50: TDBEdit;
    DBEdit59: TDBEdit;
    DBEdit49: TDBEdit;
    DBEdit48: TDBEdit;
    DBEdit47: TDBEdit;
    DBEdit44: TDBEdit;
    DBEdit43: TDBEdit;
    DBEdit42: TDBEdit;
    DBEdit26: TDBEdit;
    DBEdit40: TDBEdit;
    DBComboBox7: TDBComboBox;
    DBCheckBox2: TDBCheckBox;
    DBEdit31: TDBEdit;
    Edit4: TEdit;
    Edit30: TEdit;
    Edit15: TEdit;
    Panel1: TPanel;
    Label64: TLabel;
    ComboBox5: TComboBox;
    DBEdit32: TDBEdit;
    DBEdit33: TDBEdit;
    ComboBox1: TComboBox;
    ComboBox10: TComboBox;
    ComboBox11: TComboBox;
    ComboBox12: TComboBox;
    ComboBox13: TComboBox;
    ComboBox14: TComboBox;
    ComboBox15: TComboBox;
    ComboBox16: TComboBox;
    ComboBox17: TComboBox;
    ComboBox18: TComboBox;
    ComboBox19: TComboBox;
    DBEdit19: TDBEdit;
    procedure TabSheet3Enter(Sender: TObject);
    procedure TabSheet3Exit(Sender: TObject);
    procedure DBEdit55Exit(Sender: TObject);
    procedure DBEdit52Exit(Sender: TObject);
    procedure DBEdit47Exit(Sender: TObject);
    procedure DBEdit44Exit(Sender: TObject);
    procedure DBEdit40Exit(Sender: TObject);
    procedure DBComboBox7Exit(Sender: TObject);
    procedure ComboBox5Change(Sender: TObject);
    procedure ComboBox5Exit(Sender: TObject);
    procedure DBEdit32Exit(Sender: TObject);
    procedure DBEdit33Exit(Sender: TObject);
    procedure ComboBox1Exit(Sender: TObject);
    procedure ComboBox1KeyPress(Sender: TObject; var Key: Char);
    procedure ComboBox10Exit(Sender: TObject);
    procedure ComboBox11Exit(Sender: TObject);
    procedure ComboBox12Exit(Sender: TObject);
    procedure ComboBox13Exit(Sender: TObject);
    procedure ComboBox14Exit(Sender: TObject);
    procedure ComboBox15Exit(Sender: TObject);
    procedure ComboBox16Exit(Sender: TObject);
    procedure ComboBox17Exit(Sender: TObject);
    procedure ComboBox18Exit(Sender: TObject);
    procedure ComboBox19Exit(Sender: TObject);
    procedure DBEdit19Exit(Sender: TObject);
  private
    FReadOnlyDetails: TMemo;
    FDetailsLink: TPersonDetailsDataLink;
    procedure UpdateReadOnlyDetails(Sender: TObject);
  public
    destructor Destroy; override;
    procedure BindReadOnlySelection(ASource: TDataSource);
  end;

implementation

{$R *.lfm}

procedure TPersonDetailsDataLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TPersonDetailsDataLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

destructor TAHW52PersonDetailsFrame.Destroy;
begin
  FreeAndNil(FDetailsLink);
  inherited Destroy;
end;

procedure TAHW52PersonDetailsFrame.BindReadOnlySelection(ASource: TDataSource);
var
  I: Integer;
begin
  if (ASource <> nil) and
     ((ASource.DataSet = nil) or not ASource.DataSet.Active or
      ASource.AutoEdit or ASource.DataSet.CanModify) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FReadOnlyDetails = nil then
  begin
    for I := 0 to ControlCount - 1 do
      Controls[I].Visible := False;
    FReadOnlyDetails := TMemo.Create(Self);
    FReadOnlyDetails.Name := 'ReadOnlyPersonDetails';
    FReadOnlyDetails.Parent := Self;
    FReadOnlyDetails.Font.Assign(Screen.MenuFont);
    FReadOnlyDetails.Align := alClient;
    FReadOnlyDetails.BorderSpacing.Around := 12;
    FReadOnlyDetails.ReadOnly := True;
    FReadOnlyDetails.ScrollBars := ssAutoVertical;
    FDetailsLink := TPersonDetailsDataLink.Create;
    FDetailsLink.ReadOnly := True;
    FDetailsLink.OnChange := @UpdateReadOnlyDetails;
  end;
  FDetailsLink.DataSource := ASource;
  UpdateReadOnlyDetails(Self);
end;

procedure TAHW52PersonDetailsFrame.UpdateReadOnlyDetails(Sender: TObject);
const
  Names: array[0..15] of string =
    ('Nummer', 'Name', 'Vornamen', 'Beruf', 'Lebensort',
     'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort',
     'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort',
     'Sttag', 'Stmonat', 'Stjahr');
  Captions: array[0..15] of string =
    ('Nummer', 'Name', 'Vornamen', 'Beruf', 'Wohnort',
     'Geburtstag', 'Geburtsmonat', 'Geburtsjahr', 'Geburtsort',
     'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort',
     'Sterbetag', 'Sterbemonat', 'Sterbejahr');
var
  Data: TDataSet;
  Field: TField;
  Value: string;
  I, J: Integer;
begin
  if FReadOnlyDetails = nil then Exit;
  FReadOnlyDetails.Lines.BeginUpdate;
  try
    FReadOnlyDetails.Clear;
    if (FDetailsLink = nil) or not FDetailsLink.Active or
       (FDetailsLink.DataSet = nil) then
    begin
      FReadOnlyDetails.Lines.Add('Keine Person ausgewählt.');
      Exit;
    end;
    Data := FDetailsLink.DataSet;
    try
      if Data.IsEmpty then
      begin
        FReadOnlyDetails.Lines.Add('Keine Person ausgewählt.');
        Exit;
      end;
      FReadOnlyDetails.Lines.Add('Personendetails (nur Lesen)');
      for I := Low(Names) to High(Names) do
      begin
        Field := Data.FindField(Names[I]);
        if Field = nil then Value := '(Feld nicht verfügbar)'
        else if Field.IsNull then Value := '(nicht eingetragen)'
        else
        begin
          Value := TrimRight(Field.AsString);
          if Value = '' then Value := '(nicht eingetragen)'
          else if (Field is TStringField) and
                  (TStringField(Field).CodePage <> CP_UTF8) then
            for J := 1 to Length(Value) do
              if Ord(Value[J]) > 127 then
              begin
                Value := '(Zeichenkodierung nicht unterstützt)';
                Break;
              end;
        end;
        FReadOnlyDetails.Lines.Add(Captions[I] + ': ' + Value);
      end;
    except
      FReadOnlyDetails.Clear;
      FReadOnlyDetails.Lines.Add('Personendetails konnten nicht gelesen werden.');
    end;
  finally
    FReadOnlyDetails.Lines.EndUpdate;
  end;
end;

procedure TAHW52PersonDetailsFrame.TabSheet3Enter(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.TabSheet3Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.DBEdit55Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.DBEdit52Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.DBEdit47Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.DBEdit44Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.DBEdit40Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.DBComboBox7Exit(Sender: TObject);
begin
  if Trim(DBComboBox7.Text) <> '' then
    RequireGenealogyDataModule.Table1Religion.AsString := DBComboBox7.Text;
end;

procedure TAHW52PersonDetailsFrame.ComboBox5Change(Sender: TObject);
var
  parentForm: TCustomForm;
begin
  parentForm := GetParentForm(Self);
  if parentForm = nil then
    raise EInvalidOperation.Create(
      'The details frame must belong to a form before changing focus.');
  parentForm.ActiveControl := Edit4;
end;

procedure TAHW52PersonDetailsFrame.ComboBox5Exit(Sender: TObject);
begin
  if Pos('heschl', ComboBox5.Text) > 0 then
    ComboBox5.Text := 'Eheschliessung';

  if Pos('dere Bez', ComboBox5.Text) > 0 then
    ComboBox5.Text := 'andere Beziehung';
end;

procedure TAHW52PersonDetailsFrame.DBEdit32Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.DBEdit33Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox1Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox1KeyPress(Sender: TObject;
  var Key: Char);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox10Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox11Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox12Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox13Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox14Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox15Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox16Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox17Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox18Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.ComboBox19Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonDetailsFrame.DBEdit19Exit(Sender: TObject);
begin
end;

end.
