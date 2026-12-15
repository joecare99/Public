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
  SysUtils, Classes, QuickRpt, QRCtrls, Forms, Controls, Grids, DB, Graphics;

type
  TOFBTextgroessenModus = (otmKeinAutoStretch, otmKeinAutoSize);
  TRegisterBerichtsart = (rbaNamen, rbaOrte);

  TForm15 = class(TForm)
  published
    qrpWert1: TQuickRep; //2F0
    qrbWert1: TQRBand; //2F4
    qrlWert1: TQRLabel; //2F8
    qrlWert2: TQRLabel; //2FC
    qrsWert1: TQRShape; //300
    qrsWert3: TQRShape; //304
    qrbWert3: TQRBand; //308
    qrtWert3: TQRDBText; //30C
    qrmWert1: TQRMemo; //310
    QRImage1: TQRImage; //314
    QRImage2: TQRImage; //318
    qrtWert4: TQRDBText; //31C
    qrtWert5: TQRDBText; //320
    qrtWert6: TQRDBText; //324
    qrtWert7: TQRDBText; //328
    qrtWert8: TQRDBText; //32C
    qrtWert9: TQRDBText; //330
    qrtWert10: TQRDBText; //334
    qrtWert11: TQRDBText; //338
    qrtWert12: TQRDBText; //33C
    qrtWert13: TQRDBText; //340
    qrtWert14: TQRDBText; //344
    qrtWert15: TQRDBText; //348
    QRImage3: TQRImage; //34C
    qrtWert1: TQRDBText; //350
    qrtWert2: TQRDBText; //354
    qrbWert4: TQRBand; //358
    QRSysData1: TQRSysData; //35C
    QRSysData2: TQRSysData; //360
    qrsWert2: TQRShape; //364
    qrlWert3: TQRLabel; //368
    QRImage4: TQRImage; //36C
  public
    procedure SetzeBerichtstandard;
    procedure SetzeUebersichtsschrift(AFont: TFont);
    procedure VersteckeOFBBerichtsmemo;
    procedure BereiteOFBBerichtskopfVor(const ATitel, AUeberschrift: string);
    procedure BindeOFBBerichtsdaten(ADataSet: TDataSet;
      ATextgroessenModus: TOFBTextgroessenModus);
    procedure BereiteSpitzbasisBerichtVor(ADataSet: TDataSet;
      const ATitel, AUntertitel: string; ABasisAhnen: Boolean);
    procedure FinalisiereSpitzbasisBericht;
    procedure BindeRegisterdaten(ADataSet: TDataSet);
    procedure RichteRegisterberichtEin(AArt: TRegisterBerichtsart;
      const ABezug: string);
    procedure BereiteNachfahrenlistenMemoVor(AMemoBreite, ASchriftgroesse: Integer);
    procedure RichteNachfahrenlisteEin(ADataSet: TDataSet;
      const AUeberschrift, ATitel, AUntertitel: string);
    procedure RichteVorfahrenlisteEin(const AUeberschrift, ATitel,
      AUntertitel: string);
    procedure RichteListenberichtEin(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure RichteMehrfacheintraegeBerichtEin(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure BereiteTinyTafelBerichtVor(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure BereiteGeschachtelteNachfahrenVor(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure RichteGlobaleSucheEin(ADataSet: TDataSet);
    procedure SetzeGlobaleSucheKopf(const ATitel, AUntertitel: string);
    procedure SetzeQuellenlisteSpalten(ASpalten: Integer);
    procedure BereiteFamilienblattVor(const ATitel, AUntertitel: string);
    procedure BereiteFamilienblattTextmemoVor(AMemoBreite, ASchriftgroesse: Integer);
    procedure FuegeFamilienblattTextzeilenHinzu(AZeilen: TStrings);
    procedure RichteFamilienblattTextberichtEin(const ATitel, AUntertitel: string);
    procedure FinalisiereFamilienblattLayout(AMemoBreite: Integer);
    procedure LadeFamilienblattBilder(const ADatenPfad, AVater, AMutter,
      AKind: string; ASuffix: Char);
  end;

var
  Form15: TForm15;

implementation

uses Printers;

{$R ..\Forms\ZentralerBericht.DFM}

procedure TForm15.SetzeUebersichtsschrift(AFont: TFont);
var
  band: Integer;
begin
  qrbWert4.Height := 6 + Round(AFont.Size * AFont.PixelsPerInch / 72);
  band := Round(qrbWert1.Height / 2) and $FF;
  qrbWert3.Top := band;
  qrbWert1.Height := 3 + band;
  qrbWert3.Top := qrbWert1.Height - 3;
  qrmWert1.Font := AFont;
  qrlWert1.Font := AFont;
  qrlWert2.Font := AFont;
  qrsWert1.Font := AFont;
  qrlWert1.Font.Size := 8;
  qrlWert1.Font.Style := [];
  qrlWert2.Font.Style := [];
  qrsWert1.Font := AFont;
  qrtWert1.Font := AFont;
  qrtWert2.Font := AFont;
  qrtWert3.Font := AFont;
  QRSysData1.Font := AFont;
  QRSysData1.Font.Size := 8;
  QRSysData2.Font := AFont;
  QRSysData2.Font.Size := 8;
end;

procedure TForm15.BereiteOFBBerichtskopfVor(const ATitel,
  AUeberschrift: string);
begin
  qrlWert1.Caption := ATitel;
  qrpWert1.Page.Columns := 1;
  qrlWert2.Visible := False;
  qrlWert2.Enabled := False;
  qrsWert3.Visible := False;
  qrsWert3.Enabled := False;
  qrbWert1.Height := 30;
  qrlWert3.Caption := AUeberschrift;
  qrtWert4.Visible := False;
  qrtWert5.Visible := False;
  qrtWert6.Visible := False;
  qrtWert7.Visible := False;
  qrtWert8.Visible := False;
  qrtWert9.Visible := False;
  qrtWert10.Visible := False;
  qrtWert11.Visible := False;
  qrtWert12.Visible := False;
end;

procedure TForm15.VersteckeOFBBerichtsmemo;
begin
  qrmWert1.Visible := False;
  qrmWert1.Enabled := False;
end;

procedure TForm15.BindeOFBBerichtsdaten(ADataSet: TDataSet;
  ATextgroessenModus: TOFBTextgroessenModus);
begin
  qrpWert1.DataSet := ADataSet;
  qrtWert1.DataSet := ADataSet;
  qrtWert1.DataField := 'zeile';
  qrtWert2.DataSet := ADataSet;
  qrtWert2.DataField := 'nm';
  qrtWert1.Visible := True;
  qrtWert2.Visible := True;
  qrtWert1.Enabled := True;
  qrtWert2.Enabled := True;
  qrtWert1.Left := 60;
  qrtWert1.Width := 610;
  qrtWert2.Left := 8;
  qrtWert2.Width := 40;
  PByte(Integer(qrtWert1) + $242)^ := 0;
  PByte(Integer(qrtWert2) + $242)^ := 0;
  case ATextgroessenModus of
    otmKeinAutoStretch: qrtWert2.AutoStretch := False;
    otmKeinAutoSize: qrtWert2.AutoSize := False;
  end;
  qrtWert1.Font.Size := 9;
  qrtWert2.Font.Size := 9;
  PByte(Integer(qrtWert1) + $0E0)^ := 0;
  qrtWert2.Enabled := True;
end;

procedure TForm15.BereiteSpitzbasisBerichtVor(ADataSet: TDataSet;
  const ATitel, AUntertitel: string; ABasisAhnen: Boolean);
begin
  qrmWert1.Lines.Clear;
  qrpWert1.DataSet := ADataSet;
  qrtWert1.DataSet := ADataSet;
  qrtWert2.DataSet := ADataSet;
  qrtWert1.DataField := 'namvorn';
  qrtWert2.DataField := 'kn';
  qrtWert1.Alignment := taLeftJustify;
  qrtWert2.Alignment := taRightJustify;
  qrtWert1.AutoSize := True;
  qrtWert1.Font.Size := 8;
  qrtWert2.Font.Size := 8;
  qrtWert1.Left := 55;
  qrtWert1.Width := 700;
  qrtWert2.Left := 10;
  qrtWert2.Width := 40;
  qrlWert1.Caption := ATitel;
  qrbWert1.Height := 32;
  if ABasisAhnen then
    qrlWert3.Caption := 'Basis-Ahnen'
  else
    qrlWert3.Caption := 'Spitzen-Ahnen';
  if AUntertitel <> '' then
    qrlWert2.Caption := AUntertitel;
  qrpWert1.Page.Columns := 1;
end;

procedure TForm15.FinalisiereSpitzbasisBericht;
begin
  qrtWert1.Font.Size := 10;
  qrtWert2.Font.Size := 10;
end;

procedure TForm15.BindeRegisterdaten(ADataSet: TDataSet);
begin
  qrpWert1.DataSet := ADataSet;
  qrtWert1.DataSet := ADataSet;
  qrtWert2.DataSet := ADataSet;
  qrtWert1.DataField := 'zus';
  qrtWert2.DataField := 'no';
end;

procedure TForm15.RichteRegisterberichtEin(AArt: TRegisterBerichtsart;
  const ABezug: string);
begin
  qrbWert1.Height := 37;
  qrbWert3.Height := 14;
  qrbWert4.Height := 18;
  qrsWert1.Visible := True;
  qrsWert3.Visible := True;
  qrlWert2.Visible := True;
  if AArt = rbaNamen then
    qrlWert3.Caption := 'Namens-Register'
  else
    qrlWert3.Caption := 'Orts-Register';
  if Pos('fahren von', ABezug) = 0 then
  begin
    qrlWert2.Visible := False;
    qrsWert3.Visible := False;
    qrbWert1.Height := 30;
  end;
  qrtWert1.Font.Size := 9;
  qrtWert2.Font.Size := 9;
  qrtWert1.AutoStretch := False;
  qrtWert2.AutoStretch := False;
  qrtWert2.AutoStretch := True;
  qrtWert1.Visible := True;
  if AArt = rbaNamen then
  begin
    qrtWert1.Left := 235;
    qrtWert1.Width := 46;
  end
  else
  begin
    qrtWert1.Left := 155;
    qrtWert1.Width := 150;
  end;
  qrtWert2.Visible := True;
  qrtWert2.Left := 1;
  if AArt = rbaNamen then
    qrtWert2.Width := 230
  else
    qrtWert2.Width := 150;
  qrpWert1.Page.Columns := 2;
end;

procedure TForm15.BereiteNachfahrenlistenMemoVor(AMemoBreite,
  ASchriftgroesse: Integer);
begin
  qrmWert1.Enabled := True;
  qrmWert1.Left := 5;
  qrmWert1.Width := AMemoBreite;
  qrmWert1.Font.Size := ASchriftgroesse;
  qrmWert1.Lines.Clear;
end;

procedure TForm15.RichteNachfahrenlisteEin(ADataSet: TDataSet;
  const AUeberschrift, ATitel, AUntertitel: string);
begin
  qrbWert1.Height := $37;
  qrbWert3.Height := $14;
  qrbWert4.Height := $18;
  qrsWert1.Enabled := True;
  qrsWert3.Enabled := True;
  qrlWert2.Visible := True;
  qrlWert2.Enabled := True;
  qrsWert3.Visible := True;
  qrlWert3.Caption := AUeberschrift;
  qrtWert1.DataSet := ADataSet;
  qrtWert2.DataSet := ADataSet;
  qrtWert1.DataField := 'zeile';
  qrtWert2.DataField := 'nm';
  qrtWert1.Font.Size := 10;
  qrtWert2.Font.Size := 10;
  qrtWert1.Alignment := taLeftJustify;
  qrtWert2.Alignment := taLeftJustify;
  qrtWert1.Left := $41;
  qrtWert1.Width := $280;
  qrtWert1.Enabled := True;
  qrtWert2.Enabled := True;
  qrtWert2.Left := 10;
  qrtWert2.Width := 50;
  qrmWert1.Lines.Clear;
  qrlWert1.Caption := ATitel;
  if Trim(AUntertitel) <> '' then
    qrlWert2.Caption := AUntertitel;
end;

procedure TForm15.SetzeBerichtstandard;
begin
  qrpWert1.Page.Orientation := poPortrait;
  qrlWert1.Font.Style := [fsBold];
  qrlWert2.Font.Style := [fsBold];
  qrtWert1.Visible := True;
  qrtWert2.Visible := True;
  qrtWert3.Visible := False;
  qrtWert4.Visible := False;
  qrtWert5.Visible := False;
  qrtWert6.Visible := False;
  qrtWert7.Visible := False;
  qrtWert8.Visible := False;
  qrtWert9.Visible := False;
  qrtWert10.Visible := False;
  qrtWert11.Visible := False;
  qrtWert12.Visible := False;
  qrtWert13.Visible := False;
  qrtWert14.Visible := False;
  qrtWert15.Visible := False;
  qrlWert2.Caption := '';
end;

procedure TForm15.RichteVorfahrenlisteEin(const AUeberschrift, ATitel,
  AUntertitel: string);
begin
  qrlWert1.Height := 55;                            //0060BB66
  qrlWert3.Height := 20;                            //0060BB7D
  qrbWert1.Height := 24;                            //0060BB94
  qrtWert1.AutoStretch := True;                     //0060BBA8
  qrtWert2.AutoStretch := True;                     //0060BBBE
  qrlWert2.Visible := True;                         //0060BBD0
  qrlWert2.AutoStretch := True;                      //0060BBE6
  qrtWert2.Visible := True;                         //0060BBF8
  qrlWert3.Caption := AUeberschrift;                //0060BC24
  qrlWert1.Caption := ATitel;                       //0060BE78
  if Trim(AUntertitel) <> '' then
    qrlWert2.Caption := AUntertitel;                //0060BE27
end;

procedure TForm15.RichteListenberichtEin(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  qrmWert1.Lines.Clear;
  qrtWert1.DataField := '';
  qrtWert2.DataField := '';
  qrpWert1.DataSet := ADataSet;
  qrtWert1.DataSet := ADataSet;
  qrtWert1.DataField := 'zeile';
  qrtWert1.Transparent := False;
  qrtWert2.Transparent := True;
  qrtWert1.Font.Size := 10;
  qrtWert1.AutoStretch := True;
  qrtWert2.DataSet := nil;
  qrtWert1.Left := 10;
  qrtWert1.Width := 600;
  qrtWert2.Left := 0;
  qrtWert2.Width := 0;
  qrlWert1.Caption := ATitel;
  qrlWert3.Caption := ATitel;
  if AUntertitel <> '' then
    qrlWert2.Caption := AUntertitel;
  qrbWert1.Height := 30;
  qrsWert3.AutoSize := True;
  { Die QuickReport-Kompatibilitaetsschicht implementiert keine Vorschau. }
end;

procedure TForm15.RichteMehrfacheintraegeBerichtEin(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  RichteListenberichtEin(ADataSet, ATitel, AUntertitel);
  qrpWert1.Page.Columns := 1;
  qrlWert2.Caption := AUntertitel;
  qrtWert1.Font.Name := 'Arial';
  qrtWert2.Font.Name := 'Arial';
  qrtWert1.Font.Size := 10;
  qrtWert2.DataSet := nil;
  qrtWert1.Left := 10;
  qrtWert1.Width := 258;
  qrtWert2.Left := 0;
  qrtWert2.Width := 0;
end;

procedure TForm15.BereiteTinyTafelBerichtVor(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  qrpWert1.DataSet := ADataSet;                     //0054F09B
  qrtWert1.DataSet := ADataSet;                     //0054F0B4
  PByte(Integer(qrtWert1) + $0E0)^ := 0;           //0054F0CC
  qrmWert1.Lines.Clear;                             //0054F0F8
  qrtWert1.DataField := 'zeile';                    //0054F10D
  qrtWert1.Font.Size := 10;                         //0054F127
  qrtWert2.DataSet := nil;                          //0054F13B
  qrtWert1.Left := 10;                              //0054F152
  qrtWert1.Width := 258;                            //0054F169
  qrtWert1.Enabled := True;                        //0054F17F
  qrtWert2.Left := 0;                               //0054F191
  qrtWert2.Width := 0;                              //0054F1A5
  qrlWert1.Caption := ATitel;                       //0054F1BF
  qrlWert3.Caption := 'Tiny-Tafel';                 //0054F1D6
  qrbWert1.Height := 20;                            //0054F1ED
  if AUntertitel <> '' then                         //0054F1FA
    qrlWert2.Caption := AUntertitel;                //0054F211
end;

procedure TForm15.BereiteGeschachtelteNachfahrenVor(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  qrmWert1.Lines.Clear;
  qrtWert2.DataField := '';
  qrpWert1.DataSet := ADataSet;
  qrtWert1.DataSet := ADataSet;
  qrtWert1.DataField := 'zeile';
  qrtWert1.Enabled := True;
  qrtWert2.Enabled := False;
  qrtWert1.Font.Name := 'Arial';
  qrtWert2.Font.Name := 'Arial';
  qrtWert1.Font.Size := 10;
  PByte(Integer(qrtWert1) + $0E0)^ := 0;
  qrtWert1.Enabled := True;
  qrtWert2.Enabled := False;
  qrtWert1.Left := 10;
  qrtWert1.Width := 600;
  qrlWert1.Caption := ATitel;
  qrlWert3.Caption := 'Nachfahren';
end;

procedure TForm15.BereiteFamilienblattVor(const ATitel, AUntertitel: string);
begin
  qrbWert1.Height := 55;
  qrbWert3.Height := 20;
  qrbWert4.Height := 24;
  qrsWert1.AutoSize := True;
  qrsWert2.AutoSize := True;
  qrtWert1.AutoSize := False;
  qrtWert2.AutoSize := False;
  qrlWert1.Caption := ATitel;
  qrlWert1.Visible := True;
  qrlWert2.AutoSize := True;
  qrlWert2.Visible := True;
  qrlWert3.Visible := True;
  if Trim(AUntertitel) <> '' then
    qrlWert2.Caption := AUntertitel;
  qrlWert3.Caption := 'Familienblatt';
  qrpWert1.Page.Columns := 1;
end;

procedure TForm15.BereiteFamilienblattTextmemoVor(AMemoBreite,
  ASchriftgroesse: Integer);
begin
  qrmWert1.Visible := True;                         { 00544796 }
  qrmWert1.Left := 5;                               { 005447AB }
  qrmWert1.Width := AMemoBreite;                    { 005447CD }
  qrmWert1.Font.Size := ASchriftgroesse;            { 005447F9 }
  qrmWert1.Lines.Clear;                             { 00544813 }
end;

procedure TForm15.FuegeFamilienblattTextzeilenHinzu(AZeilen: TStrings);
var
  i: Integer;
begin
  for i := 0 to AZeilen.Count - 1 do
    qrmWert1.Lines.Add(AZeilen[i]);
end;

procedure TForm15.RichteFamilienblattTextberichtEin(const ATitel,
  AUntertitel: string);
begin
  qrpWert1.DataSet := nil;                         { 005448C0 }
  qrbWert1.Height := 55;                           { 005448D7 }
  qrbWert3.Height := 20;                           { 005448EE }
  qrbWert4.Height := 24;                           { 00544905 }
  qrsWert1.Visible := True;                        { 0054491B }
  qrsWert3.Visible := True;                        { 0054492F }
  qrtWert1.Visible := False;                       { 00544943 }
  qrtWert2.Visible := False;                       { 00544957 }
  qrlWert1.Caption := ATitel;                      { 0054496F }
  qrlWert1.Show;                                   { 00544981 }
  qrlWert2.Show;                                   { 00544993 }
  if Trim(AUntertitel) <> '' then                  { 0054499E..449B1 }
    qrlWert2.Caption := AUntertitel;               { 005449C8 }
end;

procedure TForm15.FinalisiereFamilienblattLayout(AMemoBreite: Integer);
begin
  qrsWert1.Width := qrbWert1.Width - 10;
  qrsWert2.Width := qrbWert1.Width - 10;
  qrsWert3.Width := qrbWert1.Width - 10;
  QRSysData2.Left := qrsWert3.Width - QRSysData2.Width;
  qrtWert1.Width := qrbWert3.Width - qrtWert1.Left;
  qrmWert1.Width := AMemoBreite;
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
  qrpWert1.DataSet := ADataSet;
  qrpWert1.Page.Orientation := poLandscape;
  qrpWert1.Page.Columns := 1;
  qrmWert1.Lines.Clear;
  qrlWert2.Font.Style := [];
  qrtWert3.Enabled := True;
  qrtWert4.Enabled := True;
  qrtWert5.Enabled := True;
  qrtWert6.Enabled := True;
  qrtWert7.Enabled := True;
  qrtWert8.Enabled := True;
  qrtWert9.Enabled := True;
  qrtWert10.Enabled := True;
  qrtWert11.Enabled := True;
  qrtWert12.Enabled := True;
  qrtWert13.Enabled := True;
  qrtWert14.Enabled := True;
  qrtWert15.Enabled := True;
  qrsWert1.Width := 980;
  qrsWert2.Width := 980;
  qrsWert3.Enabled := True;
  qrsWert3.Width := 980;
  qrlWert3.Caption := 'Globale Suche';
  qrtWert1.DataSet := ADataSet;
  qrtWert2.DataSet := ADataSet;
  qrtWert3.DataSet := ADataSet;
  qrtWert4.DataSet := ADataSet;
  qrtWert5.DataSet := ADataSet;
  qrtWert6.DataSet := ADataSet;
  qrtWert7.DataSet := ADataSet;
  qrtWert8.DataSet := ADataSet;
  qrtWert9.DataSet := ADataSet;
  qrtWert10.DataSet := ADataSet;
  qrtWert11.DataSet := ADataSet;
  qrtWert12.DataSet := ADataSet;
  qrtWert13.DataSet := ADataSet;
  qrtWert14.DataSet := ADataSet;
  qrtWert15.DataSet := ADataSet;

  qrtWert1.DataField := 'name';
  qrtWert2.DataField := 'nummer';
  qrtWert3.DataField := 'gebtag';
  qrtWert4.DataField := 'gebmonat';
  qrtWert5.DataField := 'gebjahr';
  qrtWert6.DataField := 'gebort';
  qrtWert7.DataField := 'sttag';
  qrtWert8.DataField := 'stmonat';
  qrtWert9.DataField := 'stjahr';
  qrtWert10.DataField := 'stort';
  qrtWert11.DataField := 'htag';
  qrtWert12.DataField := 'hmonat';
  qrtWert13.DataField := 'hjahr';
  qrtWert14.DataField := 'hort';
  qrtWert15.DataField := 'hname';

  qrtWert1.Font.Size := 8;
  qrtWert2.Font.Size := 8;
  qrtWert3.Font.Size := 8;
  qrtWert4.Font.Size := 8;
  qrtWert5.Font.Size := 8;
  qrtWert6.Font.Size := 8;
  qrtWert7.Font.Size := 8;
  qrtWert8.Font.Size := 8;
  qrtWert9.Font.Size := 8;
  qrtWert10.Font.Size := 8;
  qrtWert11.Font.Size := 8;
  qrtWert12.Font.Size := 8;
  qrtWert13.Font.Size := 8;
  qrtWert14.Font.Size := 8;
  qrtWert15.Font.Size := 8;

  qrtWert1.Top := 0;
  qrtWert2.Top := 0;
  qrtWert2.Left := 10;
  qrtWert2.Width := 35;
  qrtWert1.Left := 51;
  qrtWert1.Width := 150;
  qrtWert3.Left := 210;
  qrtWert3.Width := 21;
  qrtWert4.Left := 231;
  qrtWert4.Width := 16;
  qrtWert5.Left := 247;
  qrtWert5.Width := 32;
  qrtWert6.Left := 279;
  qrtWert6.Width := 120;
  qrtWert7.Left := 400;
  qrtWert7.Width := 21;
  qrtWert8.Left := 421;
  qrtWert8.Width := 16;
  qrtWert9.Left := 437;
  qrtWert9.Width := 32;
  qrtWert10.Left := 469;
  qrtWert10.Width := 120;
  qrtWert11.Left := 590;
  qrtWert11.Width := 39;
  qrtWert12.Left := 628;
  qrtWert12.Width := 19;
  qrtWert13.Left := 647;
  qrtWert13.Width := 23;
  qrtWert14.Left := 668;
  qrtWert14.Width := 123;
  qrtWert15.Left := 796;
  qrtWert15.Width := 175;
end;

procedure TForm15.SetzeGlobaleSucheKopf(const ATitel, AUntertitel: string);
begin
  qrlWert1.Caption := ATitel;
  if Length(AUntertitel) > 0 then
  begin
    qrlWert2.Caption := AUntertitel;
    qrbWert1.Height := 55;
  end;
  qrbWert3.Height := 19;
  qrsWert1.Left := qrsWert1.Width - 75;
end;

procedure TForm15.SetzeQuellenlisteSpalten(ASpalten: Integer);
begin
  qrpWert1.Page.Columns := ASpalten;
end;

end.
