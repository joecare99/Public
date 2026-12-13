unit AHNZentralerBericht;

{-------------------------------------------------------------------------------
  AHNZentralerBericht (formerly Unit15) - TForm15, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit15.pas and the original resource
  Source\Projects_AhnenWin\Form15.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, QuickRpt, QRCtrls, Forms, Controls, Grids, DB;

type
  TForm15 = class(TForm)
  published
    QuickRep1: TQuickRep; //2F0
    QRBand1: TQRBand; //2F4
    QRLabel1: TQRLabel; //2F8
    QRLabel2: TQRLabel; //2FC
    QRShape1: TQRShape; //300
    QRShape3: TQRShape; //304
    QRBand3: TQRBand; //308
    QRDBText3: TQRDBText; //30C
    QRMemo1: TQRMemo; //310
    QRImage1: TQRImage; //314
    QRImage2: TQRImage; //318
    QRDBText4: TQRDBText; //31C
    QRDBText5: TQRDBText; //320
    QRDBText6: TQRDBText; //324
    QRDBText7: TQRDBText; //328
    QRDBText8: TQRDBText; //32C
    QRDBText9: TQRDBText; //330
    QRDBText10: TQRDBText; //334
    QRDBText11: TQRDBText; //338
    QRDBText12: TQRDBText; //33C
    QRDBText13: TQRDBText; //340
    QRDBText14: TQRDBText; //344
    QRDBText15: TQRDBText; //348
    QRImage3: TQRImage; //34C
    QRDBText1: TQRDBText; //350
    QRDBText2: TQRDBText; //354
    QRBand4: TQRBand; //358
    QRSysData1: TQRSysData; //35C
    QRSysData2: TQRSysData; //360
    QRShape2: TQRShape; //364
    QRLabel3: TQRLabel; //368
    QRImage4: TQRImage; //36C
  public
    procedure SetzeBerichtstandard;
    procedure RichteListenberichtEin(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure BereiteGeschachtelteNachfahrenVor(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure RichteGlobaleSucheEin(ADataSet: TDataSet);
    procedure SetzeGlobaleSucheKopf(const ATitel, AUntertitel: string);
    procedure SetzeQuellenlisteSpalten(ASpalten: Integer);
    procedure BereiteFamilienblattVor(const ATitel, AUntertitel: string);
    procedure FinalisiereFamilienblattLayout(AMemoBreite: Integer);
    procedure LadeFamilienblattBilder(const ADatenPfad, AVater, AMutter,
      AKind: string; ASuffix: Char);
  end;

var
  Form15: TForm15;

implementation

uses Graphics, Printers;

{$R ..\Forms\ZentralerBericht.DFM}

procedure TForm15.SetzeBerichtstandard;
begin
  QuickRep1.Page.Orientation := poPortrait;
  QRLabel1.Font.Style := [fsBold];
  QRLabel2.Font.Style := [fsBold];
  QRDBText1.Visible := True;
  QRDBText2.Visible := True;
  QRDBText3.Visible := False;
  QRDBText4.Visible := False;
  QRDBText5.Visible := False;
  QRDBText6.Visible := False;
  QRDBText7.Visible := False;
  QRDBText8.Visible := False;
  QRDBText9.Visible := False;
  QRDBText10.Visible := False;
  QRDBText11.Visible := False;
  QRDBText12.Visible := False;
  QRDBText13.Visible := False;
  QRDBText14.Visible := False;
  QRDBText15.Visible := False;
  QRLabel2.Caption := '';
end;

procedure TForm15.RichteListenberichtEin(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  QRMemo1.Lines.Clear;
  QRDBText1.DataField := '';
  QRDBText2.DataField := '';
  QuickRep1.DataSet := ADataSet;
  QRDBText1.DataSet := ADataSet;
  QRDBText1.DataField := 'zeile';
  QRDBText1.Transparent := False;
  QRDBText2.Transparent := True;
  QRDBText1.Font.Size := 10;
  QRDBText1.AutoStretch := True;
  QRDBText2.DataSet := nil;
  QRDBText1.Left := 10;
  QRDBText1.Width := 600;
  QRDBText2.Left := 0;
  QRDBText2.Width := 0;
  QRLabel1.Caption := ATitel;
  QRLabel3.Caption := ATitel;
  if AUntertitel <> '' then
    QRLabel2.Caption := AUntertitel;
  QRBand1.Height := 30;
  QRShape3.AutoSize := True;
  { Die QuickReport-Kompatibilitaetsschicht implementiert keine Vorschau. }
end;

procedure TForm15.BereiteGeschachtelteNachfahrenVor(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  QRMemo1.Lines.Clear;
  QRDBText2.DataField := '';
  QuickRep1.DataSet := ADataSet;
  QRDBText1.DataSet := ADataSet;
  QRDBText1.DataField := 'zeile';
  QRDBText1.Enabled := True;
  QRDBText2.Enabled := False;
  QRDBText1.Font.Name := 'Arial';
  QRDBText2.Font.Name := 'Arial';
  QRDBText1.Font.Size := 10;
  PByte(Integer(QRDBText1) + $0E0)^ := 0;
  QRDBText1.Enabled := True;
  QRDBText2.Enabled := False;
  QRDBText1.Left := 10;
  QRDBText1.Width := 600;
  QRLabel1.Caption := ATitel;
  QRLabel3.Caption := 'Nachfahren';
end;

procedure TForm15.BereiteFamilienblattVor(const ATitel, AUntertitel: string);
begin
  QRBand1.Height := 55;
  QRBand3.Height := 20;
  QRBand4.Height := 24;
  QRShape1.AutoSize := True;
  QRShape2.AutoSize := True;
  QRDBText1.AutoSize := False;
  QRDBText2.AutoSize := False;
  QRLabel1.Caption := ATitel;
  QRLabel1.Visible := True;
  QRLabel2.AutoSize := True;
  QRLabel2.Visible := True;
  QRLabel3.Visible := True;
  if Trim(AUntertitel) <> '' then
    QRLabel2.Caption := AUntertitel;
  QRLabel3.Caption := 'Familienblatt';
  QuickRep1.Page.Columns := 1;
end;

procedure TForm15.FinalisiereFamilienblattLayout(AMemoBreite: Integer);
begin
  QRShape1.Width := QRBand1.Width - 10;
  QRShape2.Width := QRBand1.Width - 10;
  QRShape3.Width := QRBand1.Width - 10;
  QRSysData2.Left := QRShape3.Width - QRSysData2.Width;
  QRDBText1.Width := QRBand3.Width - QRDBText1.Left;
  QRMemo1.Width := AMemoBreite;
  QRImage1.Picture := nil;
  QRImage2.Picture := nil;
  QRImage3.Picture := nil;
end;

procedure TForm15.LadeFamilienblattBilder(const ADatenPfad, AVater,
  AMutter, AKind: string; ASuffix: Char);
var
  dateiname: string;
begin
  dateiname := ADatenPfad + 'bilder\b' + Trim(AVater) + ASuffix + '.jpg';
  if FileExists(dateiname) then
  begin
    QRImage1.Picture.LoadFromFile(dateiname);
    QRImage1.Left := 673 - QRImage1.Width;
  end;

  dateiname := ADatenPfad + 'bilder\b' + Trim(AMutter) + ASuffix + '.jpg';
  if FileExists(dateiname) then
  begin
    QRImage2.Picture.LoadFromFile(dateiname);
    QRImage2.Top := QRImage1.Height * 9;
    QRImage2.Left := 673 - QRImage2.Width;
  end;

  dateiname := ADatenPfad + 'bilder\b' + Trim(AKind) + ASuffix + '.jpg';
  if FileExists(dateiname) then
  begin
    QRImage3.Picture.LoadFromFile(dateiname);
    QRImage3.Top := QRImage2.Height * 2 * 9;
    QRImage3.Left := 673 - QRImage3.Width;
  end;
end;

procedure TForm15.RichteGlobaleSucheEin(ADataSet: TDataSet);
begin
  QuickRep1.DataSet := ADataSet;
  QuickRep1.Page.Orientation := poLandscape;
  QuickRep1.Page.Columns := 1;
  QRMemo1.Lines.Clear;
  QRLabel2.Font.Style := [];
  QRDBText3.Enabled := True;
  QRDBText4.Enabled := True;
  QRDBText5.Enabled := True;
  QRDBText6.Enabled := True;
  QRDBText7.Enabled := True;
  QRDBText8.Enabled := True;
  QRDBText9.Enabled := True;
  QRDBText10.Enabled := True;
  QRDBText11.Enabled := True;
  QRDBText12.Enabled := True;
  QRDBText13.Enabled := True;
  QRDBText14.Enabled := True;
  QRDBText15.Enabled := True;
  QRShape1.Width := 980;
  QRShape2.Width := 980;
  QRShape3.Enabled := True;
  QRShape3.Width := 980;
  QRLabel3.Caption := 'Globale Suche';
  QRDBText1.DataSet := ADataSet;
  QRDBText2.DataSet := ADataSet;
  QRDBText3.DataSet := ADataSet;
  QRDBText4.DataSet := ADataSet;
  QRDBText5.DataSet := ADataSet;
  QRDBText6.DataSet := ADataSet;
  QRDBText7.DataSet := ADataSet;
  QRDBText8.DataSet := ADataSet;
  QRDBText9.DataSet := ADataSet;
  QRDBText10.DataSet := ADataSet;
  QRDBText11.DataSet := ADataSet;
  QRDBText12.DataSet := ADataSet;
  QRDBText13.DataSet := ADataSet;
  QRDBText14.DataSet := ADataSet;
  QRDBText15.DataSet := ADataSet;

  QRDBText1.DataField := 'name';
  QRDBText2.DataField := 'nummer';
  QRDBText3.DataField := 'gebtag';
  QRDBText4.DataField := 'gebmonat';
  QRDBText5.DataField := 'gebjahr';
  QRDBText6.DataField := 'gebort';
  QRDBText7.DataField := 'sttag';
  QRDBText8.DataField := 'stmonat';
  QRDBText9.DataField := 'stjahr';
  QRDBText10.DataField := 'stort';
  QRDBText11.DataField := 'htag';
  QRDBText12.DataField := 'hmonat';
  QRDBText13.DataField := 'hjahr';
  QRDBText14.DataField := 'hort';
  QRDBText15.DataField := 'hname';

  QRDBText1.Font.Size := 8;
  QRDBText2.Font.Size := 8;
  QRDBText3.Font.Size := 8;
  QRDBText4.Font.Size := 8;
  QRDBText5.Font.Size := 8;
  QRDBText6.Font.Size := 8;
  QRDBText7.Font.Size := 8;
  QRDBText8.Font.Size := 8;
  QRDBText9.Font.Size := 8;
  QRDBText10.Font.Size := 8;
  QRDBText11.Font.Size := 8;
  QRDBText12.Font.Size := 8;
  QRDBText13.Font.Size := 8;
  QRDBText14.Font.Size := 8;
  QRDBText15.Font.Size := 8;

  QRDBText1.Top := 0;
  QRDBText2.Top := 0;
  QRDBText2.Left := 10;
  QRDBText2.Width := 35;
  QRDBText1.Left := 51;
  QRDBText1.Width := 150;
  QRDBText3.Left := 210;
  QRDBText3.Width := 21;
  QRDBText4.Left := 231;
  QRDBText4.Width := 16;
  QRDBText5.Left := 247;
  QRDBText5.Width := 32;
  QRDBText6.Left := 279;
  QRDBText6.Width := 120;
  QRDBText7.Left := 400;
  QRDBText7.Width := 21;
  QRDBText8.Left := 421;
  QRDBText8.Width := 16;
  QRDBText9.Left := 437;
  QRDBText9.Width := 32;
  QRDBText10.Left := 469;
  QRDBText10.Width := 120;
  QRDBText11.Left := 590;
  QRDBText11.Width := 39;
  QRDBText12.Left := 628;
  QRDBText12.Width := 19;
  QRDBText13.Left := 647;
  QRDBText13.Width := 23;
  QRDBText14.Left := 668;
  QRDBText14.Width := 123;
  QRDBText15.Left := 796;
  QRDBText15.Width := 175;
end;

procedure TForm15.SetzeGlobaleSucheKopf(const ATitel, AUntertitel: string);
begin
  QRLabel1.Caption := ATitel;
  if Length(AUntertitel) > 0 then
  begin
    QRLabel2.Caption := AUntertitel;
    QRBand1.Height := 55;
  end;
  QRBand3.Height := 19;
  QRShape1.Left := QRShape1.Width - 75;
end;

procedure TForm15.SetzeQuellenlisteSpalten(ASpalten: Integer);
begin
  QuickRep1.Page.Columns := ASpalten;
end;

end.
