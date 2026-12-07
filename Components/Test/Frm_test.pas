unit Frm_test;

{$IFDEF FPC}
{$mode delphi}
{$ENDIF}

interface

uses
  {$IFNDEF FPC}
  Windows, Messages,
  {$ENDIF}
  SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Frm_Aboutbox, StdCtrls, ValEdit, Grids;

type

  { TForm1 }

  TForm1 = class(TForm)
    btn_About: TButton;
    btn_TestPath: TButton;
    lbl_TestPath: TLabel;
    lbl_Version: TLabel;
    ValueListEditor1: TValueListEditor;
    Button1: TButton;
    AboutBox1: TAboutBox;
    procedure btn_AboutClick(Sender: TObject);
    procedure btn_TestPathClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

var
  Form1: TForm1;

implementation

uses Unt_FileProcs, Unt_cdate;

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.dfm}
const LineEnding=#10#13;
{$ENDIF}

procedure TForm1.btn_AboutClick(Sender: TObject);
begin
  AboutBox1.Show;
end;

procedure TForm1.btn_TestPathClick(Sender: TObject);
begin
  lbl_TestPath.Caption := GetDefaultDataDir(gdda_group,gddt_Dok);
  if DirectoryExists (lbl_TestPath.Caption) then
    lbl_TestPath.Caption := lbl_TestPath.Caption +' - OK';
end;

Function FillVE(Name,Value : AnsiString; {%H-}Hash : Longint; {%H-}arg:pointer) : AnsiString;register;

begin
  Form1.ValueListEditor1.Values[Name]:=Value;
  result := '';
end;

procedure TForm1.FormCreate(Sender: TObject);

begin
  lbl_Version.Caption:=format('Compiled:   %s'+LineEnding+#9'on: %s',[ADate,CName]);
  {$ifdef FPC}
  SetResourceStrings(FillVE,nil);
  {$endif}
end;

 function EnumRCDataProc(hModule: HMODULE; lpszType, lpszName: PChar; lParam:
    NativeInt): boolean; stdcall;
begin
TStrings(lParam).Add('-----');
  TStrings(lParam).Add(lpszName);
  Result := True;
end;

procedure TForm1.Button1Click(Sender: TObject);
var k: NativeInt;
    L: TStringList;
    H: HMODULE;
begin
  H := HInstance;// SafeLoadLibrary(paramstr(0));
  L := TStringList.Create;
  try
    EnumResourceNames(H, Pchar(6) {RT_STRING}, @EnumRCDataProc, NativeInt(L));
    ShowMessage(L.Text);
  finally
    L.Free;
  end;
end;

end.
