unit AHNUeber;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNUeber (formerly Unit9) - TForm9, the "about" / start dialog of AHNENWIN 5.1.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit9.pas and the original resource
  Source\Projects_AhnenWin\Form9.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.

  Method addresses (original binary):
    005C6C1C  FormClick
    005C6C28  FormMouseDown
    005C6C3C  Timer1Timer
    005C6C48  FormKeyDown
    005C6C60  FormActivate
    005C6D74  FormShow
    005C6D80  FormCreate
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, ExtCtrls, Forms, Controls, Grids, DB, Windows,
  AHNAnimation;

type
  TForm9 = class(TForm)
  published
    lblProgrammname: TLabel; //2F0
    imgPersonenbild: TImage; //2F4
    lblCopyright: TLabel; //2F8
    lblAutor: TLabel; //2FC
    lblStrasse: TLabel; //300
    lblOrt: TLabel; //304
    lblEmail: TLabel; //308
    imgGalerie: TImage; //30C
    lblWert9: TLabel; //310
    lblWert10: TLabel; //314
    shpWert1: TShape; //318
    lblAusgabev03112000: TLabel; //31C
    tmrWert1: TTimer; //320
    procedure FormActivate(Sender: TObject); //005C6C60
    procedure FormShow(Sender: TObject); //005C6D74
    procedure FormHide(Sender: TObject);
    procedure FormCreate(Sender: TObject); //005C6D80
    procedure FormKeyDown(sender:tobject;var key:word;shift:tshiftstate); //005C6C48
    procedure FormClick(Sender: TObject); //005C6C1C
    procedure FormMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X: Integer; Y: Integer); //005C6C28
    procedure tmrWert1Timer(Sender: TObject); //005C6C3C
  private
    FAnim: TAHNAnimation;
  public
    destructor Destroy; override;
  end;

var
  Form9: TForm9;

implementation

uses
  AHNGlobals, AHNProgrammUIStrings, AHNZeichenHelfer;

{$R ..\Forms\Ueber.DFM}
{$R ..\Ressourcen\AHNUeberAnimation.res}

// 005C6C1C
procedure TForm9.FormClick(Sender: TObject);
begin
  { The listing closes the form through the global instance
    (mov eax,[gFormInstanz]; call TCustomForm.Hide). The global instance
    and Self are the same object, so Hide is the equivalent expression. }
  Hide;
end;

// 005C6C28
procedure TForm9.FormMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X: Integer; Y: Integer);
begin
  { A mouse click anywhere on the dialog closes it. }
  Close;
end;

// 005C6C3C
procedure TForm9.tmrWert1Timer(Sender: TObject);
begin
  { The timer closes the dialog again - it is the fallback for the case
    that the user does not react to the mouse click. }
  Close;
end;

// 005C6C48
procedure TForm9.FormKeyDown(sender:tobject;var key:word;shift:tshiftstate);
begin
  { The listing compares the low word of the Key parameter with $1B (= 27
    = VK_ESCAPE) and closes the dialog in that case. }
  if Key = VK_ESCAPE then
    Close;
end;

// 005C6C60
procedure TForm9.FormActivate(Sender: TObject);
begin
  lblCopyright.Caption := MaskiereTastenkurzzeichen(ProgrammCopyright);

  { The date of the output and the date of the last change are taken from
    the two global doubles at $02536924 and $0253691C. A value of 0 means
    that the file in question was not found - the program then shows no
    date at all, instead of the date of the epoch. }
  if gObjWert12 > 0 then
    lblAusgabev03112000.Caption := '(Ausgabe vom ' + DateToStr(gObjWert12) + ')'
  else
    lblAusgabev03112000.Caption := '(Ausgabe vom )';

  if gObjWert1 > 0 then
    lblWert9.Caption := 'Letzte Bearbeitung am ' + DateToStr(gObjWert1)
  else
    lblWert9.Caption := 'Letzte Bearbeitung am ';
end;

// 005C6D74
procedure TForm9.FormShow(Sender: TObject);
begin
  { The listing only refreshes the form. }
  Refresh;
  if FAnim <> nil then
    FAnim.Start;
end;

procedure TForm9.FormHide(Sender: TObject);
begin
  if FAnim <> nil then
    FAnim.Stop;
end;

// 005C6D80
procedure TForm9.FormCreate(Sender: TObject);
begin
  Caption := ProgrammName;
  lblProgrammname.Caption := MaskiereTastenkurzzeichen(ProgrammName);
  lblCopyright.Caption := MaskiereTastenkurzzeichen(ProgrammCopyright);
  lblAutor.Caption := MaskiereTastenkurzzeichen(Format(ProgrammAutorTitel, [ProgrammAutor]));
  lblStrasse.Caption := MaskiereTastenkurzzeichen(ProgrammStrasse);
  lblOrt.Caption := MaskiereTastenkurzzeichen(ProgrammOrt);
  lblEmail.Caption := MaskiereTastenkurzzeichen(ProgrammEmail);
  if FAnim = nil then
  begin
    FAnim := TAHNAnimation.Create('AHN_INFO_ANIM');
    FAnim.Loop := False;
  end;
  FAnim.TargetImage := imgPersonenbild;
  OnHide := FormHide;
  { The client width and height of the form are remembered in the two
    global integers at $02536884 and $02536888 - the listing reads them
    from the form and stores them in the globals. }
  gIntWert9 := ClientWidth;
  gIntWert92 := ClientHeight;
end;

destructor TForm9.Destroy;
begin
  if FAnim <> nil then
  begin
    FAnim.Stop;
    FAnim.Free;
    FAnim := nil;
  end;
  inherited Destroy;
end;

end.
