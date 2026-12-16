unit AHNFokoBericht;

{-------------------------------------------------------------------------------
  AHNFokoBericht (formerly Unit23) - TForm23, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit23.pas and the original resource
  Source\Projects_AhnenWin\Form23.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, QuickRpt, QRCtrls, Forms, Controls, Grids, DB;

type
  TForm23 = class(TForm)
  published
    qrpWert1: TQuickRep; //2F0
    qrbWert1: TQRBand; //2F4
    qrlWert1: TQRLabel; //2F8
    qrlWert2: TQRLabel; //2FC
    qrsWert1: TQRShape; //300
    qrsWert3: TQRShape; //304
    qrbWert3: TQRBand; //308
    qrtWert3: TQRDBText; //30C
    QRImage1: TQRImage; //310
    QRImage2: TQRImage; //314
    qrtWert4: TQRDBText; //318
    qrtWert5: TQRDBText; //31C
    qrtWert6: TQRDBText; //320
    qrtWert7: TQRDBText; //324
    qrtWert8: TQRDBText; //328
    qrtWert9: TQRDBText; //32C
    QRImage3: TQRImage; //330
    qrtWert1: TQRDBText; //334
    qrtWert2: TQRDBText; //338
    qrbWert4: TQRBand; //33C
    QRSysData1: TQRSysData; //340
    QRSysData2: TQRSysData; //344
    qrsWert2: TQRShape; //348
    qrlWert3: TQRLabel; //34C
    qrlWert4: TQRLabel; //350
    qrlWert5: TQRLabel; //354
    qrlWert6: TQRLabel; //358
    qrlWert7: TQRLabel; //35C
    qrlWert8: TQRLabel; //360
    qrlWert9: TQRLabel; //364
    qrlWert10: TQRLabel; //368
    qrlWert11: TQRLabel; //36C
  public
    procedure SetzeFokoSpaltenbeschriftungen;
  end;

var
  Form23: TForm23;

implementation

{$R ..\Forms\FokoBericht.DFM}

procedure TForm23.SetzeFokoSpaltenbeschriftungen;
begin
  qrlWert1.Caption := 'FOKO-Datei:';
  qrlWert2.Caption := 'Name';
  qrlWert4.Caption := 'Bek.';
  qrlWert5.Caption := 'Staat';
  qrlWert6.Caption := 'PLZ';
  qrlWert7.Caption := 'Ort';
  qrlWert8.Caption := 'Terr.';
  qrlWert9.Caption := 'MK';
  qrlWert10.Caption := 'von';
  qrlWert11.Caption := 'bis';
  qrlWert3.Caption := 'FOKO-Datei';
end;

end.
