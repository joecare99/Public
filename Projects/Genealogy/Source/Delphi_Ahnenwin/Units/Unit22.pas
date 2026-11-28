unit Unit22;

{-------------------------------------------------------------------------------
  Unit22 - TOKBottomDlg, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit22.pas and the original resource
  Source\Projects_AhnenWin\OKBottomDlg.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls, Grids, DB;

type
  TOKBottomDlg = class(TForm)
  published
    Bevel2: TBevel; //2F0
    Label1: TLabel; //2F4
    Label2: TLabel; //2F8
    Label3: TLabel; //2FC
    Label4: TLabel; //300
    Label5: TLabel; //304
    Label6: TLabel; //308
    Label7: TLabel; //30C
    Label8: TLabel; //310
    Label9: TLabel; //314
    Label10: TLabel; //318
    Label11: TLabel; //31C
    Label12: TLabel; //320
    Label13: TLabel; //324
    Label14: TLabel; //328
    Edit1: TEdit; //32C
    Edit2: TEdit; //330
    Edit3: TEdit; //334
    Edit4: TEdit; //338
    Edit5: TEdit; //33C
    Edit6: TEdit; //340
    Edit7: TEdit; //344
    Edit8: TEdit; //348
    Edit9: TEdit; //34C
    Edit10: TEdit; //350
    Edit11: TEdit; //354
    Edit12: TEdit; //358
    Edit13: TEdit; //35C
    Edit14: TEdit; //360
    SpeedButton1: TSpeedButton; //364
    SpeedButton2: TSpeedButton; //368
    procedure SpeedButton2Click(Sender: TObject); //0054F568
    procedure SpeedButton1Click(Sender: TObject); //0054E0D4
  end;

var
  Form22: TOKBottomDlg;

implementation

{$R ..\Forms\OKBottomDlg.DFM}

uses
  Unit2;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TOKBottomDlg.SpeedButton2Click(Sender: TObject);
begin
  Close;
end;

procedure TOKBottomDlg.SpeedButton1Click(Sender: TObject);
var
  flag: Integer;                     //[ebp-1C] = 1 (Initialisierung)
  idx: Integer;                      //[ebp-20]/ESI = 0 (Zaehler)
  sMax, sMin: AnsiString;            //[ebp-0C] '9999' / [ebp-10] '0000'
  sA, sB: AnsiString;                //[ebp-14]/[ebp-18] geleert
begin
  { (0054E0D4) OK-Schalter des Dialogs: die eingegebenen Orts-/Namens-
    zeilen aus Edit1..EditN werden als 'N ' bzw. 'A '
    in die (vorher geleerte) Table14 geschrieben. Der Rest der
    Methode verarbeitet die angelegten Zeilen weiter (Teil 2+). }
  //0054E0D7-0054E0F3: mov ecx,25 = 37 -> 75 Slots [ebp-4]..[ebp-128]
  //Nullschleife, push ecx/ebx/esi, Self nach EBX; SEH-Frame
  //(push 54F431), Handler 54F431 -> @HandleFinally.
  try
    //0054E0F6-0054E100: flag ([ebp-1C]) := 1, idx ([ebp-20]) := 0.
    flag := 1;                                         //0054E0F6
    idx := 0;                                          //0054E100
    //0054E102-0054E14A: Table14 [0E0] Open/Close/EmptyTable/Open;
    //Table15 [0E8].Open.
    DataModule2.Table14.Open;                          //0054E10F
    DataModule2.Table14.Close;                         //0054E121
    DataModule2.Table14.EmptyTable;                    //0054E133
    DataModule2.Table14.Open;                          //0054E145
    DataModule2.Table15.Open;                          //0054E157
    //0054E15C-0054E167: Screen.Cursor := crHourGlass (dx=0FFF5).
    Screen.Cursor := crHourGlass;
    //0054E16C-0054E177: INNERER Exception-Frame (push 54F001,
    //Handler 54F001 -> @HandleFinally); der Quelltext-try beginnt
    //erst danach.
    try
      //0054E17A-0054E1A4: sMax := '9999' (54F44C), sMin := '0000'
      //(54F45C), sA/sB := '' und ESI := 0.
      sMax := '9999';                                  //0054E182
      sMin := '0000';                                  //0054E18F
      sA := '';                                        //0054E197
      sB := '';                                        //0054E19F
      idx := 0;                                        //0054E1A4 (ESI)
      //0054E1A6-0054E222: Edit1 (32C): wenn Trim(Text) <> '',
      //Table14.Append, Zeile (1E8) := 'N ' (54F46C) + Text, Post.
      if Trim(Edit1.Text) <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E1D2
        DataModule2.Table14Zeile.AsString := 'N ' + Edit1.Text; //0054E1F0 (@LStrCat3)
        DataModule2.Table14.Post;                      //0054E21C
      end;
      //0054E222-0054E293: Edit2 (330) mit 'A ' (54F478).
      if Edit2.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E243
        DataModule2.Table14Zeile.AsString := 'A ' + Edit2.Text; //0054E261
        DataModule2.Table14.Post;                      //0054E28D
      end;
      //0054E293-0054E304: Edit3 (334) mit 'A '.
      if Edit3.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E2B4
        DataModule2.Table14Zeile.AsString := 'A ' + Edit3.Text; //0054E2D2
        DataModule2.Table14.Post;                      //0054E2FE
      end;
      //0054E304-0054E375: Edit4 (338) mit 'A '.
      if Edit4.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E325
        DataModule2.Table14Zeile.AsString := 'A ' + Edit4.Text; //0054E343
        DataModule2.Table14.Post;                      //0054E36F
      end;
      { TODO: Listing fehlt noch - Teil 2 ab 0054E375 (Edit5..Edit14) }
    finally
      { Der innere Finally-Koerper wird in Teil 2/3 dokumentiert. }
    end;
  finally
    //0054F41E-0054F440: aeusserer Frame-Abbau; der aeussere
    //Finally-Koerper raeumt nur verwaltete Slots - wird mit dem
    //letzten Teil dokumentiert (KONVENTION: leerer finally).
  end;
end;


end.
