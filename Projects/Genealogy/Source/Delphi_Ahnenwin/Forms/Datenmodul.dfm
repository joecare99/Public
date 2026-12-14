object DataModule2: TDataModule2
  OldCreateOrder = False
  Left = 172
  Top = 107
  Height = 547
  Width = 784
  object dscPersonen: TDataSource
    DataSet = tblPersonen
    Left = 32
    Top = 16
  end
  object tblPersonen: TTable
    AutoRefresh = True
    FilterOptions = [foCaseInsensitive]
    TableName = 'AWD.DB'
    Left = 64
    Top = 16
    object tblPersonenNummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblPersonenVater: TIntegerField
      FieldName = 'Vater'
    end
    object tblPersonenMutter: TIntegerField
      FieldName = 'Mutter'
    end
    object tblPersonenName: TStringField
      FieldName = 'Name'
      Size = 45
    end
    object tblPersonenVornamen: TStringField
      FieldName = 'Vornamen'
      Size = 45
    end
    object tblPersonenGeschlecht: TStringField
      FieldName = 'Geschlecht'
      Size = 1
    end
    object tblPersonenReligion: TStringField
      FieldName = 'Religion'
      Size = 2
    end
    object tblPersonenBeruf: TStringField
      FieldName = 'Beruf'
      Size = 70
    end
    object tblPersonenGebtag: TStringField
      FieldName = 'Gebtag'
      Size = 2
    end
    object tblPersonenGebmonat: TStringField
      FieldName = 'Gebmonat'
      Size = 2
    end
    object tblPersonenGebjahr: TStringField
      FieldName = 'Gebjahr'
      Size = 4
    end
    object tblPersonenGebort: TStringField
      FieldName = 'Gebort'
      Size = 40
    end
    object tblPersonenTauftag: TStringField
      FieldName = 'Tauftag'
      Size = 2
    end
    object tblPersonenTaufmonat: TStringField
      FieldName = 'Taufmonat'
      Size = 2
    end
    object tblPersonenTaufjahr: TStringField
      FieldName = 'Taufjahr'
      Size = 4
    end
    object tblPersonenTaufort: TStringField
      FieldName = 'Taufort'
      Size = 40
    end
    object tblPersonenTaufpat: TStringField
      FieldName = 'Taufpat'
      Size = 120
    end
    object tblPersonenLebensort: TStringField
      FieldName = 'Lebensort'
      Size = 80
    end
    object tblPersonenSttag: TStringField
      FieldName = 'Sttag'
      Size = 2
    end
    object tblPersonenStmonat: TStringField
      FieldName = 'Stmonat'
      Size = 2
    end
    object tblPersonenStjahr: TStringField
      FieldName = 'Stjahr'
      Size = 4
    end
    object tblPersonenStort: TStringField
      FieldName = 'Stort'
      Size = 40
    end
    object tblPersonenTodesurs: TStringField
      FieldName = 'Todesurs'
      Size = 40
    end
    object tblPersonenBegtag: TStringField
      FieldName = 'Begtag'
      Size = 2
    end
    object tblPersonenBegmonat: TStringField
      FieldName = 'Begmonat'
      Size = 2
    end
    object tblPersonenBegjahr: TStringField
      FieldName = 'Begjahr'
      Size = 4
    end
    object tblPersonenBegort: TStringField
      FieldName = 'Begort'
      Size = 40
    end
    object tblPersonenQuelleg: TStringField
      FieldName = 'Quelleg'
      Size = 150
    end
    object tblPersonenQuellet: TStringField
      FieldName = 'Quellet'
      Size = 150
    end
    object tblPersonenQuelles: TStringField
      FieldName = 'Quelles'
      Size = 150
    end
    object tblPersonenQuelleb: TStringField
      FieldName = 'Quelleb'
      Size = 150
    end
    object tblPersonenKommentar: TMemoField
      FieldName = 'Kommentar'
      BlobType = ftMemo
      Size = 10
    end
    object tblPersonenLebt: TStringField
      FieldName = 'Lebt'
      Size = 1
    end
    object tblPersonenBild: TGraphicField
      FieldName = 'Bild'
      BlobType = ftGraphic
    end
    object tblPersonenNamex: TStringField
      FieldName = 'Namex'
      Size = 60
    end
    object tblPersonenIDNR: TStringField
      FieldName = 'IDNR'
      Size = 10
    end
    object tblPersonenKistat: TStringField
      FieldName = 'Kistat'
      Size = 2
    end
    object tblPersonenHausname: TStringField
      FieldName = 'Hausname'
      Size = 70
    end
    object tblPersonenAdr1: TStringField
      FieldName = 'Adr1'
      Size = 30
    end
    object tblPersonenAdr2: TStringField
      FieldName = 'Adr2'
      Size = 30
    end
    object tblPersonenPLZ: TStringField
      FieldName = 'PLZ'
      Size = 30
    end
    object tblPersonenOrt: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblPersonenAdrzus: TStringField
      FieldName = 'Adrzus'
      Size = 30
    end
    object tblPersonenIndj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblPersonenIndm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
    object tblPersonenIndt: TStringField
      FieldName = 'Indt'
      Size = 2
    end
    object tblPersonenAlter: TStringField
      FieldName = 'Alter'
      Size = 15
    end
    object tblPersonenTel: TStringField
      FieldName = 'Tel'
      Size = 25
    end
    object tblPersonenEma: TStringField
      FieldName = 'Ema'
      Size = 50
    end
    object tblPersonenUr: TStringField
      FieldName = 'Ur'
      Size = 50
    end
    object tblPersonenQuelle: TStringField
      FieldName = 'Quelle'
      Size = 150
    end
    object tblPersonenRufname: TStringField
      FieldName = 'Rufname'
      Size = 40
    end
  end
  object tblOrtAbkuerzungen: TTable
    IndexName = 'lo'
    TableName = 'lc.db'
    Left = 152
    Top = 16
    object tblOrtAbkuerzungenOrt: TStringField
      FieldName = 'Ort'
      Size = 40
    end
  end
  object dscOrtAbkuerzungen: TDataSource
    DataSet = tblOrtAbkuerzungen
    Left = 120
    Top = 16
  end
  object dscPersonen2: TDataSource
    DataSet = tblPersonen2
    Left = 208
    Top = 16
  end
  object tblPersonen2: TTable
    TableName = 'AWD.DB'
    Left = 240
    Top = 16
    object tblPersonen2Nummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblPersonen2Vater: TIntegerField
      FieldName = 'Vater'
    end
    object tblPersonen2Mutter: TIntegerField
      FieldName = 'Mutter'
    end
    object tblPersonen2Name: TStringField
      FieldName = 'Name'
      Size = 45
    end
    object tblPersonen2Vornamen: TStringField
      FieldName = 'Vornamen'
      Size = 45
    end
    object tblPersonen2Geschlecht: TStringField
      FieldName = 'Geschlecht'
      Size = 1
    end
    object tblPersonen2Religion: TStringField
      FieldName = 'Religion'
      Size = 2
    end
    object tblPersonen2Beruf: TStringField
      FieldName = 'Beruf'
      Size = 70
    end
    object tblPersonen2Gebtag: TStringField
      FieldName = 'Gebtag'
      Size = 2
    end
    object tblPersonen2Gebmonat: TStringField
      FieldName = 'Gebmonat'
      Size = 2
    end
    object tblPersonen2Gebjahr: TStringField
      FieldName = 'Gebjahr'
      Size = 4
    end
    object tblPersonen2Gebort: TStringField
      FieldName = 'Gebort'
      Size = 40
    end
    object tblPersonen2Tauftag: TStringField
      FieldName = 'Tauftag'
      Size = 2
    end
    object tblPersonen2Taufmonat: TStringField
      FieldName = 'Taufmonat'
      Size = 2
    end
    object tblPersonen2Taufjahr: TStringField
      FieldName = 'Taufjahr'
      Size = 4
    end
    object tblPersonen2Taufort: TStringField
      FieldName = 'Taufort'
      Size = 40
    end
    object tblPersonen2Taufpat: TStringField
      FieldName = 'Taufpat'
      Size = 120
    end
    object tblPersonen2Lebensort: TStringField
      FieldName = 'Lebensort'
      Size = 80
    end
    object tblPersonen2Sttag: TStringField
      FieldName = 'Sttag'
      Size = 2
    end
    object tblPersonen2Stmonat: TStringField
      FieldName = 'Stmonat'
      Size = 2
    end
    object tblPersonen2Stjahr: TStringField
      FieldName = 'Stjahr'
      Size = 4
    end
    object tblPersonen2Stort: TStringField
      FieldName = 'Stort'
      Size = 40
    end
    object tblPersonen2Todesurs: TStringField
      FieldName = 'Todesurs'
      Size = 40
    end
    object tblPersonen2Begtag: TStringField
      FieldName = 'Begtag'
      Size = 2
    end
    object tblPersonen2Begmonat: TStringField
      FieldName = 'Begmonat'
      Size = 2
    end
    object tblPersonen2Begjahr: TStringField
      FieldName = 'Begjahr'
      Size = 4
    end
    object tblPersonen2Begort: TStringField
      FieldName = 'Begort'
      Size = 40
    end
    object tblPersonen2Quelleg: TStringField
      FieldName = 'Quelleg'
      Size = 150
    end
    object tblPersonen2Quellet: TStringField
      FieldName = 'Quellet'
      Size = 150
    end
    object tblPersonen2Quelles: TStringField
      FieldName = 'Quelles'
      Size = 150
    end
    object tblPersonen2Quelleb: TStringField
      FieldName = 'Quelleb'
      Size = 150
    end
    object tblPersonen2Kommentar: TMemoField
      FieldName = 'Kommentar'
      BlobType = ftMemo
      Size = 10
    end
    object tblPersonen2Lebt: TStringField
      FieldName = 'Lebt'
      Size = 1
    end
    object tblPersonen2Bild: TGraphicField
      FieldName = 'Bild'
      BlobType = ftGraphic
    end
    object tblPersonen2Namex: TStringField
      FieldName = 'Namex'
      Size = 60
    end
    object tblPersonen2IDNR: TStringField
      FieldName = 'IDNR'
      Size = 10
    end
    object tblPersonen2Kistat: TStringField
      FieldName = 'Kistat'
      Size = 2
    end
    object tblPersonen2Hausname: TStringField
      FieldName = 'Hausname'
      Size = 70
    end
    object tblPersonen2Adr1: TStringField
      FieldName = 'Adr1'
      Size = 30
    end
    object tblPersonen2Adr2: TStringField
      FieldName = 'Adr2'
      Size = 30
    end
    object tblPersonen2PLZ: TStringField
      FieldName = 'PLZ'
      Size = 30
    end
    object tblPersonen2Ort: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblPersonen2Adrzus: TStringField
      FieldName = 'Adrzus'
      Size = 30
    end
    object tblPersonen2Indj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblPersonen2Indm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
    object tblPersonen2Indt: TStringField
      FieldName = 'Indt'
      Size = 2
    end
    object tblPersonen2Alter: TStringField
      FieldName = 'Alter'
      Size = 15
    end
    object tblPersonen2Tel: TStringField
      FieldName = 'Tel'
      Size = 25
    end
    object tblPersonen2Ema: TStringField
      FieldName = 'Ema'
      Size = 50
    end
    object tblPersonen2Ur: TStringField
      FieldName = 'Ur'
      Size = 50
    end
    object tblPersonen2Quelle: TStringField
      FieldName = 'Quelle'
      Size = 150
    end
    object tblPersonen2Rufname: TStringField
      FieldName = 'Rufname'
      Size = 40
    end
  end
  object dscNummernReserve: TDataSource
    DataSet = tblNummernReserve
    Left = 304
    Top = 16
  end
  object tblNummernReserve: TTable
    TableName = 'NUMRES.DB'
    Left = 336
    Top = 16
    object tblNummernReserveNum: TIntegerField
      FieldName = 'Num'
    end
  end
  object dscEhen: TDataSource
    DataSet = tblEhen
    Left = 400
    Top = 16
  end
  object tblEhen: TTable
    IndexName = 'num'
    MasterFields = 'Nummer'
    MasterSource = dscPersonen
    TableName = 'MRG.DB'
    Left = 432
    Top = 16
    object tblEhenNumr: TAutoIncField
      FieldName = 'Numr'
      ReadOnly = True
    end
    object tblEhenNummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblEhenEpnum: TIntegerField
      FieldName = 'Epnum'
    end
    object tblEhenHtag: TStringField
      FieldName = 'Htag'
      Size = 2
    end
    object tblEhenHmonat: TStringField
      FieldName = 'Hmonat'
      Size = 2
    end
    object tblEhenHjahr: TStringField
      FieldName = 'Hjahr'
      Size = 4
    end
    object tblEhenHort: TStringField
      FieldName = 'Hort'
      Size = 40
    end
    object tblEhenTrauz: TStringField
      FieldName = 'Trauz'
      Size = 120
    end
    object tblEhenSatag: TStringField
      FieldName = 'Satag'
      Size = 2
    end
    object tblEhenSamonat: TStringField
      FieldName = 'Samonat'
      Size = 2
    end
    object tblEhenSajahr: TStringField
      FieldName = 'Sajahr'
      Size = 4
    end
    object tblEhenSaort: TStringField
      FieldName = 'Saort'
      Size = 40
    end
    object tblEhenSatrauz: TStringField
      FieldName = 'Satrauz'
      Size = 120
    end
    object tblEhenVerbind: TStringField
      FieldName = 'Verbind'
    end
    object tblEhenSchtag: TStringField
      FieldName = 'Schtag'
      Size = 2
    end
    object tblEhenSchmonat: TStringField
      FieldName = 'Schmonat'
      Size = 2
    end
    object tblEhenSchjahr: TStringField
      FieldName = 'Schjahr'
      Size = 4
    end
    object tblEhenSchort: TStringField
      FieldName = 'Schort'
      Size = 40
    end
    object tblEhenHqu: TStringField
      FieldName = 'Hqu'
      Size = 150
    end
    object tblEhenSaqu: TStringField
      FieldName = 'Saqu'
      Size = 150
    end
    object tblEhenSchqu: TStringField
      FieldName = 'Schqu'
      Size = 150
    end
    object tblEhenIndj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblEhenIndm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
  end
  object dscPersonen3: TDataSource
    DataSet = tblPersonen3
    Left = 488
    Top = 16
  end
  object tblPersonen3: TTable
    IndexFieldNames = 'Nummer'
    MasterFields = 'Epnum'
    MasterSource = dscEhen
    TableName = 'AWD.DB'
    Left = 528
    Top = 16
    object tblPersonen3Nummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblPersonen3Vater: TIntegerField
      FieldName = 'Vater'
    end
    object tblPersonen3Mutter: TIntegerField
      FieldName = 'Mutter'
    end
    object tblPersonen3Name: TStringField
      FieldName = 'Name'
      Size = 45
    end
    object tblPersonen3Vornamen: TStringField
      FieldName = 'Vornamen'
      Size = 45
    end
    object tblPersonen3Geschlecht: TStringField
      FieldName = 'Geschlecht'
      Size = 1
    end
    object tblPersonen3Religion: TStringField
      FieldName = 'Religion'
      Size = 2
    end
    object tblPersonen3Beruf: TStringField
      FieldName = 'Beruf'
      Size = 70
    end
    object tblPersonen3Gebtag: TStringField
      FieldName = 'Gebtag'
      Size = 2
    end
    object tblPersonen3Gebmonat: TStringField
      FieldName = 'Gebmonat'
      Size = 2
    end
    object tblPersonen3Gebjahr: TStringField
      FieldName = 'Gebjahr'
      Size = 4
    end
    object tblPersonen3Gebort: TStringField
      FieldName = 'Gebort'
      Size = 40
    end
    object tblPersonen3Tauftag: TStringField
      FieldName = 'Tauftag'
      Size = 2
    end
    object tblPersonen3Taufmonat: TStringField
      FieldName = 'Taufmonat'
      Size = 2
    end
    object tblPersonen3Taufjahr: TStringField
      FieldName = 'Taufjahr'
      Size = 4
    end
    object tblPersonen3Taufort: TStringField
      FieldName = 'Taufort'
      Size = 40
    end
    object tblPersonen3Taufpat: TStringField
      FieldName = 'Taufpat'
      Size = 120
    end
    object tblPersonen3Lebensort: TStringField
      FieldName = 'Lebensort'
      Size = 80
    end
    object tblPersonen3Sttag: TStringField
      FieldName = 'Sttag'
      Size = 2
    end
    object tblPersonen3Stmonat: TStringField
      FieldName = 'Stmonat'
      Size = 2
    end
    object tblPersonen3Stjahr: TStringField
      FieldName = 'Stjahr'
      Size = 4
    end
    object tblPersonen3Stort: TStringField
      FieldName = 'Stort'
      Size = 40
    end
    object tblPersonen3Todesurs: TStringField
      FieldName = 'Todesurs'
      Size = 40
    end
    object tblPersonen3Begtag: TStringField
      FieldName = 'Begtag'
      Size = 2
    end
    object tblPersonen3Begmonat: TStringField
      FieldName = 'Begmonat'
      Size = 2
    end
    object tblPersonen3Begjahr: TStringField
      FieldName = 'Begjahr'
      Size = 4
    end
    object tblPersonen3Begort: TStringField
      FieldName = 'Begort'
      Size = 40
    end
    object tblPersonen3Quelleg: TStringField
      FieldName = 'Quelleg'
      Size = 150
    end
    object tblPersonen3Quellet: TStringField
      FieldName = 'Quellet'
      Size = 150
    end
    object tblPersonen3Quelles: TStringField
      FieldName = 'Quelles'
      Size = 150
    end
    object tblPersonen3Quelleb: TStringField
      FieldName = 'Quelleb'
      Size = 150
    end
    object tblPersonen3Kommentar: TMemoField
      FieldName = 'Kommentar'
      BlobType = ftMemo
      Size = 10
    end
    object tblPersonen3Lebt: TStringField
      FieldName = 'Lebt'
      Size = 1
    end
    object tblPersonen3Bild: TGraphicField
      FieldName = 'Bild'
      BlobType = ftGraphic
    end
    object tblPersonen3Namex: TStringField
      FieldName = 'Namex'
      Size = 60
    end
    object tblPersonen3IDNR: TStringField
      FieldName = 'IDNR'
      Size = 10
    end
    object tblPersonen3Kistat: TStringField
      FieldName = 'Kistat'
      Size = 2
    end
    object tblPersonen3Hausname: TStringField
      FieldName = 'Hausname'
      Size = 70
    end
    object tblPersonen3Adr1: TStringField
      FieldName = 'Adr1'
      Size = 30
    end
    object tblPersonen3Adr2: TStringField
      FieldName = 'Adr2'
      Size = 30
    end
    object tblPersonen3PLZ: TStringField
      FieldName = 'PLZ'
      Size = 30
    end
    object tblPersonen3Ort: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblPersonen3Adrzus: TStringField
      FieldName = 'Adrzus'
      Size = 30
    end
    object tblPersonen3Indj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblPersonen3Indm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
    object tblPersonen3Indt: TStringField
      FieldName = 'Indt'
      Size = 2
    end
    object tblPersonen3Alter: TStringField
      FieldName = 'Alter'
      Size = 15
    end
    object tblPersonen3Tel: TStringField
      FieldName = 'Tel'
      Size = 25
    end
    object tblPersonen3Ema: TStringField
      FieldName = 'Ema'
      Size = 50
    end
    object tblPersonen3Ur: TStringField
      FieldName = 'Ur'
      Size = 50
    end
    object tblPersonen3Quelle: TStringField
      FieldName = 'Quelle'
      Size = 150
    end
    object tblPersonen3Rufname: TStringField
      FieldName = 'Rufname'
      Size = 40
    end
  end
  object dscPersonen4: TDataSource
    DataSet = tblPersonen4
    Left = 584
    Top = 16
  end
  object tblPersonen4: TTable
    IndexFieldNames = 'Vater'
    MasterFields = 'Nummer'
    MasterSource = dscPersonen
    TableName = 'AWD.DB'
    Left = 616
    Top = 16
    object tblPersonen4Nummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblPersonen4Vater: TIntegerField
      FieldName = 'Vater'
    end
    object tblPersonen4Mutter: TIntegerField
      FieldName = 'Mutter'
    end
    object tblPersonen4Name: TStringField
      FieldName = 'Name'
      Size = 45
    end
    object tblPersonen4Vornamen: TStringField
      FieldName = 'Vornamen'
      Size = 45
    end
    object tblPersonen4Geschlecht: TStringField
      FieldName = 'Geschlecht'
      Size = 1
    end
    object tblPersonen4Religion: TStringField
      FieldName = 'Religion'
      Size = 2
    end
    object tblPersonen4Beruf: TStringField
      FieldName = 'Beruf'
      Size = 70
    end
    object tblPersonen4Gebtag: TStringField
      FieldName = 'Gebtag'
      Size = 2
    end
    object tblPersonen4Gebmonat: TStringField
      FieldName = 'Gebmonat'
      Size = 2
    end
    object tblPersonen4Gebjahr: TStringField
      FieldName = 'Gebjahr'
      Size = 4
    end
    object tblPersonen4Gebort: TStringField
      FieldName = 'Gebort'
      Size = 40
    end
    object tblPersonen4Tauftag: TStringField
      FieldName = 'Tauftag'
      Size = 2
    end
    object tblPersonen4Taufmonat: TStringField
      FieldName = 'Taufmonat'
      Size = 2
    end
    object tblPersonen4Taufjahr: TStringField
      FieldName = 'Taufjahr'
      Size = 4
    end
    object tblPersonen4Taufort: TStringField
      FieldName = 'Taufort'
      Size = 40
    end
    object tblPersonen4Taufpat: TStringField
      FieldName = 'Taufpat'
      Size = 120
    end
    object tblPersonen4Lebensort: TStringField
      FieldName = 'Lebensort'
      Size = 80
    end
    object tblPersonen4Sttag: TStringField
      FieldName = 'Sttag'
      Size = 2
    end
    object tblPersonen4Stmonat: TStringField
      FieldName = 'Stmonat'
      Size = 2
    end
    object tblPersonen4Stjahr: TStringField
      FieldName = 'Stjahr'
      Size = 4
    end
    object tblPersonen4Stort: TStringField
      FieldName = 'Stort'
      Size = 40
    end
    object tblPersonen4Todesurs: TStringField
      FieldName = 'Todesurs'
      Size = 40
    end
    object tblPersonen4Begtag: TStringField
      FieldName = 'Begtag'
      Size = 2
    end
    object tblPersonen4Begmonat: TStringField
      FieldName = 'Begmonat'
      Size = 2
    end
    object tblPersonen4Begjahr: TStringField
      FieldName = 'Begjahr'
      Size = 4
    end
    object tblPersonen4Begort: TStringField
      FieldName = 'Begort'
      Size = 40
    end
    object tblPersonen4Quelleg: TStringField
      FieldName = 'Quelleg'
      Size = 150
    end
    object tblPersonen4Quellet: TStringField
      FieldName = 'Quellet'
      Size = 150
    end
    object tblPersonen4Quelles: TStringField
      FieldName = 'Quelles'
      Size = 150
    end
    object tblPersonen4Quelleb: TStringField
      FieldName = 'Quelleb'
      Size = 150
    end
    object tblPersonen4Kommentar: TMemoField
      FieldName = 'Kommentar'
      BlobType = ftMemo
      Size = 10
    end
    object tblPersonen4Lebt: TStringField
      FieldName = 'Lebt'
      Size = 1
    end
    object tblPersonen4Bild: TGraphicField
      FieldName = 'Bild'
      BlobType = ftGraphic
    end
    object tblPersonen4Namex: TStringField
      FieldName = 'Namex'
      Size = 60
    end
    object tblPersonen4IDNR: TStringField
      FieldName = 'IDNR'
      Size = 10
    end
    object tblPersonen4Kistat: TStringField
      FieldName = 'Kistat'
      Size = 2
    end
    object tblPersonen4Hausname: TStringField
      FieldName = 'Hausname'
      Size = 70
    end
    object tblPersonen4Adr1: TStringField
      FieldName = 'Adr1'
      Size = 30
    end
    object tblPersonen4Adr2: TStringField
      FieldName = 'Adr2'
      Size = 30
    end
    object tblPersonen4PLZ: TStringField
      FieldName = 'PLZ'
      Size = 30
    end
    object tblPersonen4Ort: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblPersonen4Adrzus: TStringField
      FieldName = 'Adrzus'
      Size = 30
    end
    object tblPersonen4Indj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblPersonen4Indm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
    object tblPersonen4Indt: TStringField
      FieldName = 'Indt'
      Size = 2
    end
    object tblPersonen4Alter: TStringField
      FieldName = 'Alter'
      Size = 15
    end
    object tblPersonen4Tel: TStringField
      FieldName = 'Tel'
      Size = 25
    end
    object tblPersonen4Ema: TStringField
      FieldName = 'Ema'
      Size = 50
    end
    object tblPersonen4Ur: TStringField
      FieldName = 'Ur'
      Size = 50
    end
    object tblPersonen4Quelle: TStringField
      FieldName = 'Quelle'
      Size = 150
    end
    object tblPersonen4Rufname: TStringField
      FieldName = 'Rufname'
      Size = 40
    end
  end
  object dscPersonen5: TDataSource
    DataSet = tblPersonen5
    Left = 32
    Top = 96
  end
  object tblPersonen5: TTable
    TableName = 'AWD.DB'
    Left = 64
    Top = 96
    object tblPersonen5Nummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblPersonen5Vater: TIntegerField
      FieldName = 'Vater'
    end
    object tblPersonen5Mutter: TIntegerField
      FieldName = 'Mutter'
    end
    object tblPersonen5Name: TStringField
      FieldName = 'Name'
      Size = 45
    end
    object tblPersonen5Vornamen: TStringField
      FieldName = 'Vornamen'
      Size = 45
    end
    object tblPersonen5Geschlecht: TStringField
      FieldName = 'Geschlecht'
      Size = 1
    end
    object tblPersonen5Religion: TStringField
      FieldName = 'Religion'
      Size = 2
    end
    object tblPersonen5Beruf: TStringField
      FieldName = 'Beruf'
      Size = 70
    end
    object tblPersonen5Gebtag: TStringField
      FieldName = 'Gebtag'
      Size = 2
    end
    object tblPersonen5Gebmonat: TStringField
      FieldName = 'Gebmonat'
      Size = 2
    end
    object tblPersonen5Gebjahr: TStringField
      FieldName = 'Gebjahr'
      Size = 4
    end
    object tblPersonen5Gebort: TStringField
      FieldName = 'Gebort'
      Size = 40
    end
    object tblPersonen5Tauftag: TStringField
      FieldName = 'Tauftag'
      Size = 2
    end
    object tblPersonen5Taufmonat: TStringField
      FieldName = 'Taufmonat'
      Size = 2
    end
    object tblPersonen5Taufjahr: TStringField
      FieldName = 'Taufjahr'
      Size = 4
    end
    object tblPersonen5Taufort: TStringField
      FieldName = 'Taufort'
      Size = 40
    end
    object tblPersonen5Taufpat: TStringField
      FieldName = 'Taufpat'
      Size = 120
    end
    object tblPersonen5Lebensort: TStringField
      FieldName = 'Lebensort'
      Size = 80
    end
    object tblPersonen5Sttag: TStringField
      FieldName = 'Sttag'
      Size = 2
    end
    object tblPersonen5Stmonat: TStringField
      FieldName = 'Stmonat'
      Size = 2
    end
    object tblPersonen5Stjahr: TStringField
      FieldName = 'Stjahr'
      Size = 4
    end
    object tblPersonen5Stort: TStringField
      FieldName = 'Stort'
      Size = 40
    end
    object tblPersonen5Todesurs: TStringField
      FieldName = 'Todesurs'
      Size = 40
    end
    object tblPersonen5Begtag: TStringField
      FieldName = 'Begtag'
      Size = 2
    end
    object tblPersonen5Begmonat: TStringField
      FieldName = 'Begmonat'
      Size = 2
    end
    object tblPersonen5Begjahr: TStringField
      FieldName = 'Begjahr'
      Size = 4
    end
    object tblPersonen5Begort: TStringField
      FieldName = 'Begort'
      Size = 40
    end
    object tblPersonen5Quelleg: TStringField
      FieldName = 'Quelleg'
      Size = 150
    end
    object tblPersonen5Quellet: TStringField
      FieldName = 'Quellet'
      Size = 150
    end
    object tblPersonen5Quelles: TStringField
      FieldName = 'Quelles'
      Size = 150
    end
    object tblPersonen5Quelleb: TStringField
      FieldName = 'Quelleb'
      Size = 150
    end
    object tblPersonen5Kommentar: TMemoField
      FieldName = 'Kommentar'
      BlobType = ftMemo
      Size = 10
    end
    object tblPersonen5Lebt: TStringField
      FieldName = 'Lebt'
      Size = 1
    end
    object tblPersonen5Bild: TGraphicField
      FieldName = 'Bild'
      BlobType = ftGraphic
    end
    object tblPersonen5Namex: TStringField
      FieldName = 'Namex'
      Size = 60
    end
    object tblPersonen5IDNR: TStringField
      FieldName = 'IDNR'
      Size = 10
    end
    object tblPersonen5Kistat: TStringField
      FieldName = 'Kistat'
      Size = 2
    end
    object tblPersonen5Hausname: TStringField
      FieldName = 'Hausname'
      Size = 70
    end
    object tblPersonen5Adr1: TStringField
      FieldName = 'Adr1'
      Size = 30
    end
    object tblPersonen5Adr2: TStringField
      FieldName = 'Adr2'
      Size = 30
    end
    object tblPersonen5PLZ: TStringField
      FieldName = 'PLZ'
      Size = 30
    end
    object tblPersonen5Ort: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblPersonen5Adrzus: TStringField
      FieldName = 'Adrzus'
      Size = 30
    end
    object tblPersonen5Indj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblPersonen5Indm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
    object tblPersonen5Indt: TStringField
      FieldName = 'Indt'
      Size = 2
    end
    object tblPersonen5Alter: TStringField
      FieldName = 'Alter'
      Size = 15
    end
    object tblPersonen5Tel: TStringField
      FieldName = 'Tel'
      Size = 25
    end
    object tblPersonen5Ema: TStringField
      FieldName = 'Ema'
      Size = 50
    end
    object tblPersonen5Ur: TStringField
      FieldName = 'Ur'
      Size = 50
    end
    object tblPersonen5Quelle: TStringField
      FieldName = 'Quelle'
      Size = 150
    end
    object tblPersonen5Rufname: TStringField
      FieldName = 'Rufname'
      Size = 40
    end
  end
  object tblPersonen6: TTable
    AutoRefresh = True
    TableName = 'AWD.DB'
    Left = 160
    Top = 96
    object tblPersonen6Nummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblPersonen6Vater: TIntegerField
      FieldName = 'Vater'
    end
    object tblPersonen6Mutter: TIntegerField
      FieldName = 'Mutter'
    end
    object tblPersonen6Name: TStringField
      FieldName = 'Name'
      Size = 45
    end
    object tblPersonen6Vornamen: TStringField
      FieldName = 'Vornamen'
      Size = 45
    end
    object tblPersonen6Geschlecht: TStringField
      FieldName = 'Geschlecht'
      Size = 1
    end
    object tblPersonen6Religion: TStringField
      FieldName = 'Religion'
      Size = 2
    end
    object tblPersonen6Beruf: TStringField
      FieldName = 'Beruf'
      Size = 70
    end
    object tblPersonen6Gebtag: TStringField
      FieldName = 'Gebtag'
      Size = 2
    end
    object tblPersonen6Gebmonat: TStringField
      FieldName = 'Gebmonat'
      Size = 2
    end
    object tblPersonen6Gebjahr: TStringField
      FieldName = 'Gebjahr'
      Size = 4
    end
    object tblPersonen6Gebort: TStringField
      FieldName = 'Gebort'
      Size = 40
    end
    object tblPersonen6Tauftag: TStringField
      FieldName = 'Tauftag'
      Size = 2
    end
    object tblPersonen6Taufmonat: TStringField
      FieldName = 'Taufmonat'
      Size = 2
    end
    object tblPersonen6Taufjahr: TStringField
      FieldName = 'Taufjahr'
      Size = 4
    end
    object tblPersonen6Taufort: TStringField
      FieldName = 'Taufort'
      Size = 40
    end
    object tblPersonen6Taufpat: TStringField
      FieldName = 'Taufpat'
      Size = 120
    end
    object tblPersonen6Lebensort: TStringField
      FieldName = 'Lebensort'
      Size = 80
    end
    object tblPersonen6Sttag: TStringField
      FieldName = 'Sttag'
      Size = 2
    end
    object tblPersonen6Stmonat: TStringField
      FieldName = 'Stmonat'
      Size = 2
    end
    object tblPersonen6Stjahr: TStringField
      FieldName = 'Stjahr'
      Size = 4
    end
    object tblPersonen6Stort: TStringField
      FieldName = 'Stort'
      Size = 40
    end
    object tblPersonen6Todesurs: TStringField
      FieldName = 'Todesurs'
      Size = 40
    end
    object tblPersonen6Begtag: TStringField
      FieldName = 'Begtag'
      Size = 2
    end
    object tblPersonen6Begmonat: TStringField
      FieldName = 'Begmonat'
      Size = 2
    end
    object tblPersonen6Begjahr: TStringField
      FieldName = 'Begjahr'
      Size = 4
    end
    object tblPersonen6Begort: TStringField
      FieldName = 'Begort'
      Size = 40
    end
    object tblPersonen6Quelleg: TStringField
      FieldName = 'Quelleg'
      Size = 150
    end
    object tblPersonen6Quellet: TStringField
      FieldName = 'Quellet'
      Size = 150
    end
    object tblPersonen6Quelles: TStringField
      FieldName = 'Quelles'
      Size = 150
    end
    object tblPersonen6Quelleb: TStringField
      FieldName = 'Quelleb'
      Size = 150
    end
    object tblPersonen6Kommentar: TMemoField
      FieldName = 'Kommentar'
      BlobType = ftMemo
      Size = 10
    end
    object tblPersonen6Lebt: TStringField
      FieldName = 'Lebt'
      Size = 1
    end
    object tblPersonen6Bild: TGraphicField
      FieldName = 'Bild'
      BlobType = ftGraphic
    end
    object tblPersonen6Namex: TStringField
      FieldName = 'Namex'
      Size = 60
    end
    object tblPersonen6IDNR: TStringField
      FieldName = 'IDNR'
      Size = 10
    end
    object tblPersonen6Kistat: TStringField
      FieldName = 'Kistat'
      Size = 2
    end
    object tblPersonen6Hausname: TStringField
      FieldName = 'Hausname'
      Size = 70
    end
    object tblPersonen6Adr1: TStringField
      FieldName = 'Adr1'
      Size = 30
    end
    object tblPersonen6Adr2: TStringField
      FieldName = 'Adr2'
      Size = 30
    end
    object tblPersonen6PLZ: TStringField
      FieldName = 'PLZ'
      Size = 30
    end
    object tblPersonen6Ort: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblPersonen6Adrzus: TStringField
      FieldName = 'Adrzus'
      Size = 30
    end
    object tblPersonen6Indj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblPersonen6Indm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
    object tblPersonen6Indt: TStringField
      FieldName = 'Indt'
      Size = 2
    end
    object tblPersonen6Alter: TStringField
      FieldName = 'Alter'
      Size = 15
    end
    object tblPersonen6Tel: TStringField
      FieldName = 'Tel'
      Size = 25
    end
    object tblPersonen6Ema: TStringField
      FieldName = 'Ema'
      Size = 50
    end
    object tblPersonen6Ur: TStringField
      FieldName = 'Ur'
      Size = 50
    end
    object tblPersonen6Quelle: TStringField
      FieldName = 'Quelle'
      Size = 150
    end
    object tblPersonen6Rufname: TStringField
      FieldName = 'Rufname'
      Size = 40
    end
  end
  object dscPersonen6: TDataSource
    DataSet = tblPersonen6
    Left = 128
    Top = 96
  end
  object tblEhen2: TTable
    TableName = 'MRG.DB'
    Left = 248
    Top = 96
    object tblEhen2Numr: TAutoIncField
      FieldName = 'Numr'
      ReadOnly = True
    end
    object tblEhen2Nummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblEhen2Epnum: TIntegerField
      FieldName = 'Epnum'
    end
    object tblEhen2Htag: TStringField
      FieldName = 'Htag'
      Size = 2
    end
    object tblEhen2Hmonat: TStringField
      FieldName = 'Hmonat'
      Size = 2
    end
    object tblEhen2Hjahr: TStringField
      FieldName = 'Hjahr'
      Size = 4
    end
    object tblEhen2Hort: TStringField
      FieldName = 'Hort'
      Size = 40
    end
    object tblEhen2Trauz: TStringField
      FieldName = 'Trauz'
      Size = 120
    end
    object tblEhen2Satag: TStringField
      FieldName = 'Satag'
      Size = 2
    end
    object tblEhen2Samonat: TStringField
      FieldName = 'Samonat'
      Size = 2
    end
    object tblEhen2Sajahr: TStringField
      FieldName = 'Sajahr'
      Size = 4
    end
    object tblEhen2Saort: TStringField
      FieldName = 'Saort'
      Size = 40
    end
    object tblEhen2Satrauz: TStringField
      FieldName = 'Satrauz'
      Size = 120
    end
    object tblEhen2Verbind: TStringField
      FieldName = 'Verbind'
    end
    object tblEhen2Schtag: TStringField
      FieldName = 'Schtag'
      Size = 2
    end
    object tblEhen2Schmonat: TStringField
      FieldName = 'Schmonat'
      Size = 2
    end
    object tblEhen2Schjahr: TStringField
      FieldName = 'Schjahr'
      Size = 4
    end
    object tblEhen2Schort: TStringField
      FieldName = 'Schort'
      Size = 40
    end
    object tblEhen2Hqu: TStringField
      FieldName = 'Hqu'
      Size = 150
    end
    object tblEhen2Saqu: TStringField
      FieldName = 'Saqu'
      Size = 150
    end
    object tblEhen2Schqu: TStringField
      FieldName = 'Schqu'
      Size = 150
    end
    object tblEhen2Indj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblEhen2Indm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
  end
  object dscEhen2: TDataSource
    DataSet = tblEhen2
    Left = 216
    Top = 96
  end
  object qryWert1: TQuery
    Left = 680
    Top = 96
  end
  object tblNamenstage: TTable
    TableName = 'chnt.db'
    Left = 344
    Top = 96
    object tblNamenstageFELD001: TStringField
      FieldName = 'FELD001'
      Size = 25
    end
    object tblNamenstageFELD002: TStringField
      FieldName = 'FELD002'
      Size = 2
    end
    object tblNamenstageFELD003: TStringField
      FieldName = 'FELD003'
      Size = 2
    end
    object tblNamenstageNr: TIntegerField
      FieldName = 'Nr'
    end
  end
  object dscNamenstage: TDataSource
    DataSet = tblNamenstage
    Left = 304
    Top = 96
  end
  object tblNachnamen: TTable
    TableName = 'NM.db'
    Left = 440
    Top = 96
    object tblNachnamenName: TStringField
      FieldName = 'Name'
      Size = 50
    end
  end
  object tblOrte: TTable
    TableName = 'LOC.db'
    Left = 536
    Top = 96
    object tblOrteOrt: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblOrtePLZ: TStringField
      FieldName = 'PLZ'
      Size = 10
    end
    object tblOrteLand: TStringField
      FieldName = 'Land'
      Size = 50
    end
    object tblOrteRegBez: TStringField
      FieldName = 'RegBez'
      Size = 50
    end
    object tblOrteGov: TStringField
      FieldName = 'Gov'
      Size = 30
    end
    object tblOrteBland: TStringField
      FieldName = 'Bland'
      Size = 50
    end
    object tblOrteGde: TStringField
      FieldName = 'Gde'
      Size = 50
    end
    object tblOrtePfr: TStringField
      FieldName = 'Pfr'
      Size = 50
    end
    object tblOrteLkr: TStringField
      FieldName = 'Lkr'
      Size = 50
    end
    object tblOrteAbk: TStringField
      FieldName = 'Abk'
    end
    object tblOrteLg: TStringField
      FieldName = 'Lg'
      Size = 30
    end
    object tblOrteBg: TStringField
      FieldName = 'Bg'
      Size = 30
    end
    object tblOrteMaid: TStringField
      FieldName = 'Maid'
      Size = 10
    end
  end
  object dscNachnamen: TDataSource
    DataSet = tblNachnamen
    Left = 400
    Top = 96
  end
  object dscOrte: TDataSource
    DataSet = tblOrte
    Left = 496
    Top = 96
  end
  object dscAusgabeZeilen: TDataSource
    DataSet = tblAusgabeZeilen
    Left = 32
    Top = 160
  end
  object tblAusgabeZeilen: TTable
    TableName = 'OUTP.db'
    Left = 80
    Top = 160
    object tblAusgabeZeilenNr: TAutoIncField
      FieldName = 'Nr'
      ReadOnly = True
    end
    object tblAusgabeZeilenZeile: TMemoField
      FieldName = 'Zeile'
      BlobType = ftMemo
      Size = 10
    end
    object tblAusgabeZeilenNm: TStringField
      FieldName = 'Nm'
      Size = 25
    end
    object tblAusgabeZeilenNm2: TStringField
      FieldName = 'Nm2'
      Size = 4
    end
    object tblAusgabeZeilenNm3: TStringField
      FieldName = 'Nm3'
      Size = 50
    end
  end
  object dscEhen3: TDataSource
    DataSet = tblEhen3
    Left = 136
    Top = 160
  end
  object tblEhen3: TTable
    TableName = 'MRG.DB'
    Left = 184
    Top = 160
    object tblEhen3Numr: TAutoIncField
      FieldName = 'Numr'
      ReadOnly = True
    end
    object tblEhen3Nummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblEhen3Epnum: TIntegerField
      FieldName = 'Epnum'
    end
    object tblEhen3Htag: TStringField
      FieldName = 'Htag'
      Size = 2
    end
    object tblEhen3Hmonat: TStringField
      FieldName = 'Hmonat'
      Size = 2
    end
    object tblEhen3Hjahr: TStringField
      FieldName = 'Hjahr'
      Size = 4
    end
    object tblEhen3Hort: TStringField
      FieldName = 'Hort'
      Size = 40
    end
    object tblEhen3Trauz: TStringField
      FieldName = 'Trauz'
      Size = 120
    end
    object tblEhen3Satag: TStringField
      FieldName = 'Satag'
      Size = 2
    end
    object tblEhen3Samonat: TStringField
      FieldName = 'Samonat'
      Size = 2
    end
    object tblEhen3Sajahr: TStringField
      FieldName = 'Sajahr'
      Size = 4
    end
    object tblEhen3Saort: TStringField
      FieldName = 'Saort'
      Size = 40
    end
    object tblEhen3Satrauz: TStringField
      FieldName = 'Satrauz'
      Size = 120
    end
    object tblEhen3Verbind: TStringField
      FieldName = 'Verbind'
    end
    object tblEhen3Schtag: TStringField
      FieldName = 'Schtag'
      Size = 2
    end
    object tblEhen3Schmonat: TStringField
      FieldName = 'Schmonat'
      Size = 2
    end
    object tblEhen3Schjahr: TStringField
      FieldName = 'Schjahr'
      Size = 4
    end
    object tblEhen3Schort: TStringField
      FieldName = 'Schort'
      Size = 40
    end
    object tblEhen3Hqu: TStringField
      FieldName = 'Hqu'
      Size = 150
    end
    object tblEhen3Saqu: TStringField
      FieldName = 'Saqu'
      Size = 150
    end
    object tblEhen3Schqu: TStringField
      FieldName = 'Schqu'
      Size = 150
    end
    object tblEhen3Indj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblEhen3Indm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
  end
  object tblWeiterePersonen: TTable
    TableName = 'over.db'
    Left = 296
    Top = 160
    object tblWeiterePersonenNn: TAutoIncField
      FieldName = 'Nn'
      ReadOnly = True
    end
    object tblWeiterePersonenNummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblWeiterePersonenName: TStringField
      FieldName = 'Name'
      Size = 60
    end
    object tblWeiterePersonenGebtag: TStringField
      FieldName = 'Gebtag'
      Size = 4
    end
    object tblWeiterePersonenGebmonat: TStringField
      FieldName = 'Gebmonat'
      Size = 3
    end
    object tblWeiterePersonenGebjahr: TStringField
      FieldName = 'Gebjahr'
      Size = 4
    end
    object tblWeiterePersonenGebort: TStringField
      FieldName = 'Gebort'
      Size = 30
    end
    object tblWeiterePersonenSttag: TStringField
      FieldName = 'Sttag'
      Size = 4
    end
    object tblWeiterePersonenStmonat: TStringField
      FieldName = 'Stmonat'
      Size = 3
    end
    object tblWeiterePersonenStjahr: TStringField
      FieldName = 'Stjahr'
      Size = 4
    end
    object tblWeiterePersonenStort: TStringField
      FieldName = 'Stort'
      Size = 30
    end
    object tblWeiterePersonenHtag: TStringField
      FieldName = 'Htag'
      Size = 7
    end
    object tblWeiterePersonenHmonat: TStringField
      FieldName = 'Hmonat'
      Size = 3
    end
    object tblWeiterePersonenHjahr: TStringField
      FieldName = 'Hjahr'
      Size = 4
    end
    object tblWeiterePersonenHort: TStringField
      FieldName = 'Hort'
      Size = 30
    end
    object tblWeiterePersonenHname: TStringField
      FieldName = 'Hname'
      Size = 60
    end
    object tblWeiterePersonenGeschlecht: TStringField
      FieldName = 'Geschlecht'
      Size = 1
    end
  end
  object dscWeiterePersonen: TDataSource
    DataSet = tblWeiterePersonen
    Left = 240
    Top = 160
  end
  object dscPersonen7: TDataSource
    DataSet = tblPersonen7
    Left = 352
    Top = 160
  end
  object tblPersonen7: TTable
    TableName = 'awd.db'
    Left = 400
    Top = 160
    object tblPersonen7Nummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblPersonen7Vater: TIntegerField
      FieldName = 'Vater'
    end
    object tblPersonen7Mutter: TIntegerField
      FieldName = 'Mutter'
    end
    object tblPersonen7Name: TStringField
      FieldName = 'Name'
      Size = 45
    end
    object tblPersonen7Vornamen: TStringField
      FieldName = 'Vornamen'
      Size = 45
    end
    object tblPersonen7Geschlecht: TStringField
      FieldName = 'Geschlecht'
      Size = 1
    end
    object tblPersonen7Religion: TStringField
      FieldName = 'Religion'
      Size = 2
    end
    object tblPersonen7Beruf: TStringField
      FieldName = 'Beruf'
      Size = 70
    end
    object tblPersonen7Gebtag: TStringField
      FieldName = 'Gebtag'
      Size = 2
    end
    object tblPersonen7Gebmonat: TStringField
      FieldName = 'Gebmonat'
      Size = 2
    end
    object tblPersonen7Gebjahr: TStringField
      FieldName = 'Gebjahr'
      Size = 4
    end
    object tblPersonen7Gebort: TStringField
      FieldName = 'Gebort'
      Size = 40
    end
    object tblPersonen7Tauftag: TStringField
      FieldName = 'Tauftag'
      Size = 2
    end
    object tblPersonen7Taufmonat: TStringField
      FieldName = 'Taufmonat'
      Size = 2
    end
    object tblPersonen7Taufjahr: TStringField
      FieldName = 'Taufjahr'
      Size = 4
    end
    object tblPersonen7Taufort: TStringField
      FieldName = 'Taufort'
      Size = 40
    end
    object tblPersonen7Taufpat: TStringField
      FieldName = 'Taufpat'
      Size = 120
    end
    object tblPersonen7Lebensort: TStringField
      FieldName = 'Lebensort'
      Size = 80
    end
    object tblPersonen7Sttag: TStringField
      FieldName = 'Sttag'
      Size = 2
    end
    object tblPersonen7Stmonat: TStringField
      FieldName = 'Stmonat'
      Size = 2
    end
    object tblPersonen7Stjahr: TStringField
      FieldName = 'Stjahr'
      Size = 4
    end
    object tblPersonen7Stort: TStringField
      FieldName = 'Stort'
      Size = 40
    end
    object tblPersonen7Todesurs: TStringField
      FieldName = 'Todesurs'
      Size = 40
    end
    object tblPersonen7Begtag: TStringField
      FieldName = 'Begtag'
      Size = 2
    end
    object tblPersonen7Begmonat: TStringField
      FieldName = 'Begmonat'
      Size = 2
    end
    object tblPersonen7Begjahr: TStringField
      FieldName = 'Begjahr'
      Size = 4
    end
    object tblPersonen7Begort: TStringField
      FieldName = 'Begort'
      Size = 40
    end
    object tblPersonen7Quelleg: TStringField
      FieldName = 'Quelleg'
      Size = 150
    end
    object tblPersonen7Quellet: TStringField
      FieldName = 'Quellet'
      Size = 150
    end
    object tblPersonen7Quelles: TStringField
      FieldName = 'Quelles'
      Size = 150
    end
    object tblPersonen7Quelleb: TStringField
      FieldName = 'Quelleb'
      Size = 150
    end
    object tblPersonen7Kommentar: TMemoField
      FieldName = 'Kommentar'
      BlobType = ftMemo
      Size = 10
    end
    object tblPersonen7Lebt: TStringField
      FieldName = 'Lebt'
      Size = 1
    end
    object tblPersonen7Bild: TGraphicField
      FieldName = 'Bild'
      BlobType = ftGraphic
    end
    object tblPersonen7Namex: TStringField
      FieldName = 'Namex'
      Size = 60
    end
    object tblPersonen7IDNR: TStringField
      FieldName = 'IDNR'
      Size = 10
    end
    object tblPersonen7Kistat: TStringField
      FieldName = 'Kistat'
      Size = 2
    end
    object tblPersonen7Hausname: TStringField
      FieldName = 'Hausname'
      Size = 70
    end
    object tblPersonen7Adr1: TStringField
      FieldName = 'Adr1'
      Size = 30
    end
    object tblPersonen7Adr2: TStringField
      FieldName = 'Adr2'
      Size = 30
    end
    object tblPersonen7PLZ: TStringField
      FieldName = 'PLZ'
      Size = 30
    end
    object tblPersonen7Ort: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblPersonen7Adrzus: TStringField
      FieldName = 'Adrzus'
      Size = 30
    end
    object tblPersonen7Indj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblPersonen7Indm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
    object tblPersonen7Indt: TStringField
      FieldName = 'Indt'
      Size = 2
    end
    object tblPersonen7Alter: TStringField
      FieldName = 'Alter'
      Size = 15
    end
    object tblPersonen7Tel: TStringField
      FieldName = 'Tel'
      Size = 25
    end
    object tblPersonen7Ema: TStringField
      FieldName = 'Ema'
      Size = 50
    end
    object tblPersonen7Ur: TStringField
      FieldName = 'Ur'
      Size = 50
    end
    object tblPersonen7Quelle: TStringField
      FieldName = 'Quelle'
      Size = 150
    end
    object tblPersonen7Rufname: TStringField
      FieldName = 'Rufname'
      Size = 40
    end
  end
  object tblEhen4: TTable
    TableName = 'MRG.DB'
    Left = 504
    Top = 160
    object tblEhen4Numr: TAutoIncField
      FieldName = 'Numr'
      ReadOnly = True
    end
    object tblEhen4Nummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblEhen4Epnum: TIntegerField
      FieldName = 'Epnum'
    end
    object tblEhen4Htag: TStringField
      FieldName = 'Htag'
      Size = 2
    end
    object tblEhen4Hmonat: TStringField
      FieldName = 'Hmonat'
      Size = 2
    end
    object tblEhen4Hjahr: TStringField
      FieldName = 'Hjahr'
      Size = 4
    end
    object tblEhen4Hort: TStringField
      FieldName = 'Hort'
      Size = 40
    end
    object tblEhen4Trauz: TStringField
      FieldName = 'Trauz'
      Size = 120
    end
    object tblEhen4Satag: TStringField
      FieldName = 'Satag'
      Size = 2
    end
    object tblEhen4Samonat: TStringField
      FieldName = 'Samonat'
      Size = 2
    end
    object tblEhen4Sajahr: TStringField
      FieldName = 'Sajahr'
      Size = 4
    end
    object tblEhen4Saort: TStringField
      FieldName = 'Saort'
      Size = 40
    end
    object tblEhen4Satrauz: TStringField
      FieldName = 'Satrauz'
      Size = 120
    end
    object tblEhen4Verbind: TStringField
      FieldName = 'Verbind'
    end
    object tblEhen4Schtag: TStringField
      FieldName = 'Schtag'
      Size = 2
    end
    object tblEhen4Schmonat: TStringField
      FieldName = 'Schmonat'
      Size = 2
    end
    object tblEhen4Schjahr: TStringField
      FieldName = 'Schjahr'
      Size = 4
    end
    object tblEhen4Schort: TStringField
      FieldName = 'Schort'
      Size = 40
    end
    object tblEhen4Hqu: TStringField
      FieldName = 'Hqu'
      Size = 150
    end
    object tblEhen4Saqu: TStringField
      FieldName = 'Saqu'
      Size = 150
    end
    object tblEhen4Schqu: TStringField
      FieldName = 'Schqu'
      Size = 150
    end
    object tblEhen4Indj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblEhen4Indm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
  end
  object dscEhen4: TDataSource
    DataSet = tblEhen4
    Left = 456
    Top = 160
  end
  object tblFokoAbkuerzungen: TTable
    TableName = 'FKMG.db'
    Left = 616
    Top = 160
    object tblFokoAbkuerzungenTX: TStringField
      FieldName = 'TX'
      Size = 100
    end
    object tblFokoAbkuerzungenABK: TStringField
      FieldName = 'ABK'
      Size = 3
    end
  end
  object dscFokoAbkuerzungen: TDataSource
    DataSet = tblFokoAbkuerzungen
    Left = 576
    Top = 160
  end
  object tblFokoMitglieder: TTable
    TableName = 'FOKO.DBF'
    Left = 80
    Top = 224
    object tblFokoMitgliederGV: TStringField
      FieldName = 'GV'
      Size = 3
    end
    object tblFokoMitgliederMNR: TStringField
      FieldName = 'MNR'
      Size = 4
    end
    object tblFokoMitgliederNAME: TStringField
      FieldName = 'NAME'
      Size = 32
    end
    object tblFokoMitgliederBEKENN: TStringField
      FieldName = 'BEKENN'
      Size = 2
    end
    object tblFokoMitgliederSTAAT: TStringField
      FieldName = 'STAAT'
      Size = 3
    end
    object tblFokoMitgliederPLZ_KZ: TStringField
      FieldName = 'PLZ_KZ'
      Size = 6
    end
    object tblFokoMitgliederORT: TStringField
      FieldName = 'ORT'
      Size = 24
    end
    object tblFokoMitgliederTER: TStringField
      FieldName = 'TER'
      Size = 3
    end
    object tblFokoMitgliederMK: TStringField
      FieldName = 'MK'
      Size = 2
    end
    object tblFokoMitgliederVON: TStringField
      FieldName = 'VON'
      Size = 4
    end
    object tblFokoMitgliederBIS: TStringField
      FieldName = 'BIS'
      Size = 4
    end
    object tblFokoMitgliederZTRL: TStringField
      FieldName = 'ZTRL'
      Size = 1
    end
    object tblFokoMitgliederKORRDAT: TStringField
      FieldName = 'KORRDAT'
      Size = 8
    end
    object tblFokoMitgliederSTD: TStringField
      FieldName = 'STD'
      Size = 1
    end
  end
  object dscFokoMitglieder: TDataSource
    DataSet = tblFokoMitglieder
    Left = 24
    Top = 224
  end
  object tblFokoHofdaten: TTable
    TableName = 'FKHF.DB'
    Left = 192
    Top = 224
    object tblFokoHofdatenName: TStringField
      FieldName = 'Name'
      Size = 30
    end
    object tblFokoHofdatenOrt: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblFokoHofdatenZeit: TStringField
      FieldName = 'Zeit'
      Size = 4
    end
    object tblFokoHofdatenN: TAutoIncField
      FieldName = 'N'
      ReadOnly = True
    end
    object tblFokoHofdatenBekenn: TStringField
      FieldName = 'Bekenn'
      Size = 2
    end
  end
  object dscFokoHofdaten: TDataSource
    DataSet = tblFokoHofdaten
    Left = 136
    Top = 224
  end
  object tblNummernZusaetze: TTable
    TableName = 'nol.db'
    Left = 296
    Top = 224
    object tblNummernZusaetzeNo: TStringField
      FieldName = 'No'
      Size = 50
    end
    object tblNummernZusaetzeZus: TMemoField
      FieldName = 'Zus'
      BlobType = ftMemo
      Size = 10
    end
  end
  object dscNummernZusaetze: TDataSource
    DataSet = tblNummernZusaetze
    Left = 248
    Top = 224
  end
  object tblImportQuelle: TTable
    Left = 408
    Top = 224
  end
  object dscImportQuelle: TDataSource
    DataSet = tblImportQuelle
    Left = 352
    Top = 224
  end
  object dscVorfahren: TDataSource
    DataSet = tblVorfahren
    Left = 456
    Top = 224
  end
  object tblVorfahren: TTable
    AutoRefresh = True
    TableName = 'VORF.DB'
    Left = 512
    Top = 224
    object tblVorfahrenPp: TIntegerField
      FieldName = 'Pp'
    end
    object tblVorfahrenLfdn: TIntegerField
      FieldName = 'Lfdn'
    end
    object tblVorfahrenNummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblVorfahrenKek: TFloatField
      FieldName = 'Kek'
    end
    object tblVorfahrenGen: TIntegerField
      FieldName = 'Gen'
    end
    object tblVorfahrenKekr: TFloatField
      FieldName = 'Kekr'
    end
    object tblVorfahrenGeschlecht: TStringField
      FieldName = 'Geschlecht'
      Size = 1
    end
    object tblVorfahrenHd: TStringField
      FieldName = 'Hd'
      Size = 100
    end
  end
  object dscGedcomHeader: TDataSource
    DataSet = tblGedcomHeader
    Left = 568
    Top = 224
  end
  object dscGedcomRepos: TDataSource
    DataSet = tblGedcomRepos
    Left = 24
    Top = 296
  end
  object tblGedcomHeader: TTable
    TableName = 'gedh.db'
    Left = 616
    Top = 224
    object tblGedcomHeaderZ: TAutoIncField
      FieldName = 'Z'
      ReadOnly = True
    end
    object tblGedcomHeaderN: TIntegerField
      FieldName = 'N'
    end
    object tblGedcomHeaderA: TIntegerField
      FieldName = 'A'
    end
  end
  object tblGedcomRepos: TTable
    TableName = 'repso.db'
    Left = 80
    Top = 296
    object tblGedcomReposZ: TAutoIncField
      FieldName = 'Z'
      ReadOnly = True
    end
    object tblGedcomReposNr: TIntegerField
      FieldName = 'Nr'
    end
    object tblGedcomReposInh: TStringField
      FieldName = 'Inh'
      Size = 255
    end
    object tblGedcomReposInh2: TMemoField
      FieldName = 'Inh2'
      BlobType = ftMemo
      Size = 10
    end
    object tblGedcomReposAlt: TStringField
      FieldName = 'Alt'
      Size = 30
    end
  end
  object tblAlphabetListe: TTable
    TableName = 'alfls.db'
    Left = 200
    Top = 296
    object tblAlphabetListeNr: TAutoIncField
      FieldName = 'Nr'
      ReadOnly = True
    end
    object tblAlphabetListeDsn: TIntegerField
      FieldName = 'Dsn'
    end
    object tblAlphabetListeKn: TStringField
      FieldName = 'Kn'
    end
    object tblAlphabetListeNamvorn: TStringField
      FieldName = 'Namvorn'
      Size = 125
    end
    object tblAlphabetListeGeb: TStringField
      FieldName = 'Geb'
      Size = 60
    end
    object tblAlphabetListeSterb: TStringField
      FieldName = 'Sterb'
      Size = 60
    end
    object tblAlphabetListeKmt: TStringField
      FieldName = 'Kmt'
      Size = 100
    end
  end
  object dscAlphabetListe: TDataSource
    DataSet = tblAlphabetListe
    Left = 136
    Top = 296
  end
  object tblGedcomNg2h1: TTable
    TableName = 'ng2h'
    Left = 312
    Top = 296
    object tblGedcomNg2h1N: TAutoIncField
      FieldName = 'N'
      ReadOnly = True
    end
    object tblGedcomNg2h1Nr: TIntegerField
      FieldName = 'Nr'
    end
    object tblGedcomNg2h1Bn: TIntegerField
      FieldName = 'Bn'
    end
    object tblGedcomNg2h1Ep: TIntegerField
      FieldName = 'Ep'
    end
    object tblGedcomNg2h1Elt: TIntegerField
      FieldName = 'Elt'
    end
    object tblGedcomNg2h1Absz: TIntegerField
      FieldName = 'Absz'
    end
    object tblGedcomNg2h1Ord: TIntegerField
      FieldName = 'Ord'
    end
    object tblGedcomNg2h1K: TStringField
      FieldName = 'K'
      Size = 1
    end
    object tblGedcomNg2h1E: TIntegerField
      FieldName = 'E'
    end
    object tblGedcomNg2h1Lf: TIntegerField
      FieldName = 'Lf'
    end
  end
  object dscGedcomNg2h1: TDataSource
    DataSet = tblGedcomNg2h1
    Left = 256
    Top = 296
  end
  object tblGedcomQuellen: TTable
    TableName = 'sour'
    Left = 424
    Top = 296
    object tblGedcomQuellenQuelle: TStringField
      FieldName = 'Quelle'
      Size = 150
    end
  end
  object dscGedcomQuellen: TDataSource
    DataSet = tblGedcomQuellen
    Left = 376
    Top = 296
  end
  object tblGedcomNg2h2: TTable
    TableName = 'ng2h'
    Left = 512
    Top = 296
    object tblGedcomNg2h2N: TAutoIncField
      FieldName = 'N'
      ReadOnly = True
    end
    object tblGedcomNg2h2Nr: TIntegerField
      FieldName = 'Nr'
    end
    object tblGedcomNg2h2Bn: TIntegerField
      FieldName = 'Bn'
    end
    object tblGedcomNg2h2Ep: TIntegerField
      FieldName = 'Ep'
    end
    object tblGedcomNg2h2Elt: TIntegerField
      FieldName = 'Elt'
    end
    object tblGedcomNg2h2Absz: TIntegerField
      FieldName = 'Absz'
    end
    object tblGedcomNg2h2Ord: TIntegerField
      FieldName = 'Ord'
    end
    object tblGedcomNg2h2K: TStringField
      FieldName = 'K'
      Size = 1
    end
    object tblGedcomNg2h2E: TIntegerField
      FieldName = 'E'
    end
  end
  object dscGedcomNg2h2: TDataSource
    DataSet = tblGedcomNg2h2
    Left = 472
    Top = 296
  end
  object tblAdoptionen: TTable
    TableName = 'adp'
    Left = 624
    Top = 296
    object tblAdoptionenNummer: TIntegerField
      FieldName = 'Nummer'
    end
    object tblAdoptionenAv: TIntegerField
      FieldName = 'Av'
    end
    object tblAdoptionenAm: TIntegerField
      FieldName = 'Am'
    end
  end
  object dscAdoptionen: TDataSource
    DataSet = tblAdoptionen
    Left = 576
    Top = 296
  end
  object tblPaare: TTable
    TableName = 'ftab'
    Left = 88
    Top = 376
    object tblPaareN: TAutoIncField
      FieldName = 'N'
      ReadOnly = True
    end
    object tblPaareFv: TStringField
      FieldName = 'Fv'
      Size = 6
    end
    object tblPaareFm: TStringField
      FieldName = 'Fm'
      Size = 6
    end
    object tblPaareFk: TStringField
      FieldName = 'Fk'
      Size = 150
    end
    object tblPaareFn: TStringField
      FieldName = 'Fn'
      Size = 15
    end
    object tblPaareH: TStringField
      FieldName = 'H'
      Size = 15
    end
    object tblPaareHo: TStringField
      FieldName = 'Ho'
      Size = 50
    end
    object tblPaareS: TStringField
      FieldName = 'S'
      Size = 15
    end
    object tblPaareSo: TStringField
      FieldName = 'So'
      Size = 50
    end
    object tblPaareSch: TStringField
      FieldName = 'Sch'
      Size = 15
    end
    object tblPaareScho: TStringField
      FieldName = 'Scho'
      Size = 50
    end
    object tblPaareVb: TStringField
      FieldName = 'Vb'
      Size = 2
    end
    object tblPaareIndj: TStringField
      FieldName = 'Indj'
      Size = 4
    end
    object tblPaareIndm: TStringField
      FieldName = 'Indm'
      Size = 2
    end
    object tblPaareHq: TStringField
      FieldName = 'Hq'
      Size = 150
    end
    object tblPaareSq: TStringField
      FieldName = 'Sq'
      Size = 150
    end
    object tblPaareSchq: TStringField
      FieldName = 'Schq'
      Size = 150
    end
    object tblPaareHtz: TStringField
      FieldName = 'Htz'
      Size = 120
    end
    object tblPaareStz: TStringField
      FieldName = 'Stz'
      Size = 120
    end
  end
  object dscPaare: TDataSource
    DataSet = tblPaare
    Left = 40
    Top = 376
  end
  object dscGedcomEreignisse: TDataSource
    DataSet = tblGedcomEreignisse
    Left = 144
    Top = 376
  end
  object tblGedcomEreignisse: TTable
    TableName = 'gede.db'
    Left = 200
    Top = 376
    object tblGedcomEreignisseTyp: TStringField
      FieldName = 'Typ'
    end
    object tblGedcomEreignisseInh: TMemoField
      FieldName = 'Inh'
      BlobType = ftMemo
      Size = 10
    end
  end
  object tblOrteFoko: TTable
    TableName = 'LOC2.db'
    Left = 368
    Top = 376
    object tblOrteFokoOrt: TStringField
      FieldName = 'Ort'
      Size = 40
    end
    object tblOrteFokoPLZ: TStringField
      FieldName = 'PLZ'
      Size = 10
    end
    object tblOrteFokoLand: TStringField
      FieldName = 'Land'
      Size = 50
    end
    object tblOrteFokoRegBez: TStringField
      FieldName = 'RegBez'
      Size = 50
    end
    object tblOrteFokoFOKO_ID: TStringField
      FieldName = 'FOKO_ID'
      Size = 30
    end
    object tblOrteFokoBland: TStringField
      FieldName = 'Bland'
      Size = 50
    end
    object tblOrteFokoGde: TStringField
      FieldName = 'Gde'
      Size = 50
    end
    object tblOrteFokoPfr: TStringField
      FieldName = 'Pfr'
      Size = 50
    end
    object tblOrteFokoLkr: TStringField
      FieldName = 'Lkr'
      Size = 50
    end
    object tblOrteFokoAbk: TStringField
      FieldName = 'Abk'
    end
    object tblOrteFokoLg: TStringField
      FieldName = 'Lg'
      Size = 30
    end
    object tblOrteFokoBg: TStringField
      FieldName = 'Bg'
      Size = 30
    end
    object tblOrteFokoMaid: TStringField
      FieldName = 'Maid'
      Size = 10
    end
  end
  object dscOrteFoko: TDataSource
    DataSet = tblOrteFoko
    Left = 312
    Top = 376
  end
  object dscBerufe: TDataSource
    DataSet = tblBerufe
    Left = 448
    Top = 376
  end
  object tblBerufe: TTable
    TableName = 'occ.db'
    Left = 512
    Top = 376
    object tblBerufeNN: TAutoIncField
      FieldName = 'NN'
      ReadOnly = True
    end
    object tblBerufeOcc: TStringField
      FieldName = 'Occ'
      Size = 70
    end
  end
  object dscLfbh: TDataSource
    DataSet = tblLfbh
    Left = 584
    Top = 376
  end
  object tblLfbh: TTable
    TableName = 'lfbh.db'
    Left = 632
    Top = 376
    object tblLfbhNr: TAutoIncField
      FieldName = 'Nr'
      ReadOnly = True
    end
    object tblLfbhNm: TIntegerField
      FieldName = 'Nm'
    end
    object tblLfbhProb: TStringField
      FieldName = 'Prob'
      Size = 6
    end
    object tblLfbhEh: TStringField
      FieldName = 'Eh'
      Size = 70
    end
    object tblLfbhIx: TStringField
      FieldName = 'Ix'
      Size = 50
    end
    object tblLfbhNam: TStringField
      FieldName = 'Nam'
      Size = 50
    end
    object tblLfbhAus: TIntegerField
      FieldName = 'Aus'
    end
  end
  object tblHofnamen: TTable
    TableName = 'ndh.db'
    Left = 88
    Top = 440
    object tblHofnamenHofname: TStringField
      FieldName = 'Hofname'
      Size = 100
    end
  end
  object dscHofnamen: TDataSource
    DataSet = tblHofnamen
    Left = 40
    Top = 440
  end
  object dscGedcomQuellenTitel: TDataSource
    DataSet = tblGedcomQuellenTitel
    Left = 168
    Top = 440
  end
  object tblGedcomQuellenTitel: TTable
    TableName = 'sour2'
    Left = 208
    Top = 440
    object tblGedcomQuellenTitelN: TAutoIncField
      FieldName = 'N'
      ReadOnly = True
    end
    object tblGedcomQuellenTitelTitel: TStringField
      FieldName = 'Titel'
      Size = 80
    end
    object tblGedcomQuellenTitelAbk: TStringField
      FieldName = 'Abk'
      Size = 80
    end
    object tblGedcomQuellenTitelEreig: TStringField
      FieldName = 'Ereig'
      Size = 40
    end
    object tblGedcomQuellenTitelVon: TStringField
      FieldName = 'Von'
      Size = 10
    end
    object tblGedcomQuellenTitelBis: TStringField
      FieldName = 'Bis'
      Size = 10
    end
    object tblGedcomQuellenTitelStandort: TStringField
      FieldName = 'Standort'
      Size = 40
    end
    object tblGedcomQuellenTitelPubl: TMemoField
      FieldName = 'Publ'
      BlobType = ftMemo
      Size = 10
    end
    object tblGedcomQuellenTitelRep: TStringField
      FieldName = 'Rep'
      Size = 60
    end
    object tblGedcomQuellenTitelBem: TMemoField
      FieldName = 'Bem'
      BlobType = ftMemo
      Size = 10
    end
    object tblGedcomQuellenTitelBestand: TStringField
      FieldName = 'Bestand'
      Size = 40
    end
    object tblGedcomQuellenTitelMed: TStringField
      FieldName = 'Med'
    end
  end
end
