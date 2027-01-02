unit TestEheHost;

{ Host-Gate des Ehe-Tabs (W3-Zielarchitektur + Fehlerkorrektur) im
  AHNGoldenTests-Rumpf. TForm1 und DataModule2 stammen aus ihren echten
  DFMs auf der frischen M12-Temp-Kopie. Geprueft werden der DFM-Einbau
  des Frames, die lokale dscEhe, die unveraenderten Tab-Bindings
  und vor allem die Reparatur: Host-Zeilen erreichen ueber das VM das
  Partner-Gitter. BDE-Schreibproben nutzen nur die Wegwerfkopie. }

interface

uses
  TestFramework, Windows, SysUtils, Classes, Forms, Controls, DB, AHNEhe, AHNEheSignale;

type
  EEhePostingProbe = class(Exception);

  TEheHostTests = class(TTestCase)
  private
    procedure StoppePosting(DataSet: TDataSet);
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabBindingsUnveraendert;
    procedure TestTitelKette;
    procedure TestZeilenKetteRepariertGitter;
    procedure TestAktionKetteZumHost;
    procedure TestFeldExitVertragZumLegacyDispatcher;
    procedure TestVerbindungsartExitNormalisiertUndSpeichert;
    procedure TestVerbindungsartExitVerwendetControlDatenquelle;
    procedure TestEheortVerwendetControlDatenquelle;
    procedure TestEhequelleVerwendetFrameDatenquelle;
    procedure TestQuellenExitsOhnePartner;
    procedure TestPartnerauswahlVerwendetFrameDatenquelle;
    procedure TestTabExitVerwendetFrameDatenquelle;
    procedure TestTabExitMeldetPostingfehler;
    procedure TestGemeinsameElternOhneEhe;
    procedure TestEheSpeicherungSpiegeltBeideRichtungen;
    procedure TestWochentagsabfrageImFrame;
    procedure TestPartnerSpaltenbreitenImFrame;
    procedure TestPartnerRasterInitialisierungImFrame;
    procedure TestPartnerAuswahlAmBdeDatensatz;
    procedure TestBearbeitenSpeichernUndVerwerfen;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, Grids, AHNWinModel,
  AHNEheDaten, AHNHelpers, AHNPersonenDaten, AHNGlobals, DBClient, DBTables, Variants;

procedure TEheHostTests.TestQuellenExitsOhnePartner;
const
  TestNummer = 1900000401;
var
  Personen, Ehen: TTable;
  Vorher, EheAnzahl: Integer;
  Eingefuegt: Boolean;
begin
  Personen := TTable.Create(nil);
  Ehen := TTable.Create(nil);
  Vorher := DataModule2.tblPersonenNummer.AsInteger;
  Eingefuegt := False;
  try
    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    Personen.Open;
    Check(not Personen.FindKey([TestNummer]));
    Personen.Append;
    Personen.FieldByName('Nummer').AsInteger := TestNummer;
    Personen.FieldByName('Name').AsString := 'OhnePartner';
    Personen.Post;
    Eingefuegt := True;
    Ehen.DatabaseName := DataModule2.tblEhen.DatabaseName;
    Ehen.TableName := DataModule2.tblEhen.TableName;
    Ehen.Open;
    EheAnzahl := Ehen.RecordCount;
    DataModule2.tblPersonen.Refresh;
    Check(DataModule2.tblPersonen.Locate('Nummer', TestNummer, []));
    Form1.anzeigen;
    Form1.tabEhenuaEnter(nil);
    Form1.EheFrame.HeiratsquelleExit(nil);
    Form1.EheFrame.StandesamtsquelleExit(nil);
    Form1.EheFrame.ScheidungsquelleExit(nil);
    Form1.tabEhenuaExit(nil);
    Check(DataModule2.tblEhen.State <> dsInsert, 'Kein leerer Ehe-Insert');
    Check(not Form1.EheFrame.dscEhe.Enabled, 'Ohne Partner keine Eingabe');
    Check(not Form1.EheFrame.cmbWert23.Enabled, 'Heiratsquelle gesperrt');
    Check(not Form1.EheFrame.cmbWert24.Enabled, 'Standesamtsquelle gesperrt');
    Check(not Form1.EheFrame.cmbWert25.Enabled, 'Scheidungsquelle gesperrt');
    Ehen.Refresh;
    CheckEquals(EheAnzahl, Ehen.RecordCount, 'Keine Ehe angelegt');
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.anzeigen;
    Form1.tabEhenuaEnter(nil);
    Check(Form1.EheFrame.dscEhe.Enabled, 'Vorhandene Ehe wieder bearbeitbar');
    Check(Form1.EheFrame.cmbWert23.Enabled, 'Heiratsquelle wieder bearbeitbar');
    Check(Form1.EheFrame.cmbWert24.Enabled, 'Standesamtsquelle wieder bearbeitbar');
    Check(Form1.EheFrame.cmbWert25.Enabled, 'Scheidungsquelle wieder bearbeitbar');
  finally
    if DataModule2.tblEhen.State in [dsEdit, dsInsert] then DataModule2.tblEhen.Cancel;
    Form1.EheFrame.SetzeVerbindungBearbeitbar(True);
    if Vorher > 0 then DataModule2.tblPersonen.Locate('Nummer', Vorher, []);
    if Eingefuegt and Personen.FindKey([TestNummer]) then Personen.Delete;
    Ehen.Free;
    Personen.Free;
    DataModule2.tblPersonen.Refresh;
    Form1.anzeigen;
  end;
end;

procedure TEheHostTests.TestEheSpeicherungSpiegeltBeideRichtungen;
const
  Basis = 1900000300;
  Felder: array[0..17] of string = ('Verbind', 'Htag', 'Hmonat', 'Hjahr',
    'Trauz', 'Hqu', 'Hort', 'Satag', 'Samonat', 'Sajahr', 'Satrauz',
    'Saqu', 'Saort', 'Schtag', 'Schmonat', 'Schjahr', 'Schort', 'Schqu');
  Werte: array[0..17] of string = ('Verlobung', '1', '2', '1901',
    'HTZ', 'HQ', 'HO', '3', '4', '1902', 'STZ', 'SQ', 'SO',
    '5', '6', '1903', 'TO', 'TQ');
var
  Personen, Ehen: TTable;
  I, Vorher, Eingefuegt: Integer;
  Fehler: Boolean;
  AlterPost: TDataSetNotifyEvent;
  AlterEheQuelle: TDataSet;
  Datenbank: TDatabase;
  AlteIsolation: TTransIsolation;

  procedure NeueEhe(AVon, ANach: Integer; const AVerbindung: string);
  begin
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := AVon;
    Ehen.FieldByName('Epnum').AsInteger := ANach;
    Ehen.FieldByName('Verbind').AsString := AVerbindung;
    Ehen.Post;
  end;

  procedure Pruefe(AVon, ANach: Integer; const AFeld, AWert: string);
  begin
    Ehen.Refresh;
    Check(Ehen.Locate('Nummer;Epnum', VarArrayOf([AVon, ANach]), []),
      'Verbindung gefunden');
    CheckEquals(AWert, Ehen.FieldByName(AFeld).AsString);
  end;

begin
  Personen := TTable.Create(nil);
  Ehen := TTable.Create(nil);
  Vorher := DataModule2.tblPersonenNummer.AsInteger;
  Eingefuegt := 0;
  AlterEheQuelle := Form1.EheFrame.dscEhe.DataSet;
  try
    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    Personen.Open;
    for I := 1 to 4 do
      Check(not Personen.FindKey([Basis + I]), 'Testnummer muss frei sein');
    for I := 1 to 4 do
    begin
      Personen.Append;
      Personen.FieldByName('Nummer').AsInteger := Basis + I;
      Personen.FieldByName('Name').AsString := 'Spiegelprobe';
      Personen.Post;
      Inc(Eingefuegt);
    end;
    Ehen.DatabaseName := DataModule2.tblEhen.DatabaseName;
    Ehen.TableName := DataModule2.tblEhen.TableName;
    Ehen.Open;
    NeueEhe(Basis + 1, Basis + 2, 'Alt');
    NeueEhe(Basis + 2, Basis + 1, 'Alt');
    NeueEhe(Basis + 1, Basis + 3, 'Alt');
    DataModule2.tblPersonen.Refresh;
    Check(DataModule2.tblPersonen.Locate('Nummer', Basis + 1, []));
    DataModule2.tblEhen.Refresh;
    Form1.EheFrame.SetzeVerbindungBearbeitbar(True);
    Form1.VerbindungAuswaehlen(Basis + 2);
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenVerbind.AsString := 'Eheschl';
    Form1.EheFrame.VerbindExit(nil);
    Pruefe(Basis + 2, Basis + 1, 'Verbind', 'Eheschliessung');
    DataModule2.tblEhen.Edit;
    for I := Low(Felder) to High(Felder) do
      DataModule2.tblEhen.FieldByName(Felder[I]).AsString := Werte[I];
    DataModule2.SpeichereEheFallsNoetig(DataModule2.tblEhen);
    for I := Low(Felder) to High(Felder) do
      Pruefe(Basis + 2, Basis + 1, Felder[I], Werte[I]);
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenTrauz.AsString := 'Zeuge';
    Form1.VerbindungAuswaehlen(Basis + 3);
    Pruefe(Basis + 2, Basis + 1, 'Trauz', 'Zeuge');
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenHjahr.AsString := '2001';
    Form1.tabEhenuaExit(nil);
    Pruefe(Basis + 3, Basis + 1, 'Hjahr', '2001');
    AlterPost := DataModule2.tblEhen.AfterPost;
    try
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenHjahr.AsString := '2003';
      DataModule2.tblEhen.AfterPost := StoppePosting;
      Fehler := False;
      try
        DataModule2.SpeichereEheFallsNoetig(DataModule2.tblEhen);
      except
        on EEhePostingProbe do Fehler := True;
      end;
      Check(Fehler, 'Fehler nach dem ersten Post wird gemeldet');
      Check(DataModule2.tblEhen.State = dsEdit, 'Eingabe nach Rollback wiederhergestellt');
      CheckEquals('2003', DataModule2.tblEhenHjahr.AsString);
    finally
      DataModule2.tblEhen.AfterPost := AlterPost;
      if DataModule2.tblEhen.State in [dsEdit, dsInsert] then DataModule2.tblEhen.Cancel;
    end;
    Pruefe(Basis + 1, Basis + 3, 'Hjahr', '2001');
    Pruefe(Basis + 3, Basis + 1, 'Hjahr', '2001');
    AlterPost := DataModule2.tblEhen.BeforePost;
    try
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenHjahr.AsString := '2002';
      DataModule2.tblEhen.BeforePost := StoppePosting;
      Fehler := False;
      try
        DataModule2.SpeichereEheFallsNoetig(DataModule2.tblEhen);
      except
        on EEhePostingProbe do Fehler := True;
      end;
      Check(Fehler, 'Fehler beim Post wird gemeldet');
      Check(DataModule2.tblEhen.State = dsEdit, 'Eingabe bleibt beim Fehler erhalten');
    finally
      DataModule2.tblEhen.BeforePost := AlterPost;
      if DataModule2.tblEhen.State in [dsEdit, dsInsert] then DataModule2.tblEhen.Cancel;
    end;
    Pruefe(Basis + 3, Basis + 1, 'Hjahr', '2001');
    Check(DataModule2.tblPersonen.Locate('Nummer', Basis + 3, []));
    Form1.VerbindungAuswaehlen(Basis + 1);
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenHort.AsString := 'Rueckrichtung';
    DataModule2.SpeichereEheFallsNoetig(DataModule2.tblEhen);
    Pruefe(Basis + 1, Basis + 3, 'Hort', 'Rueckrichtung');
    NeueEhe(Basis + 1, Basis + 3, 'Zweite');
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenHort.AsString := 'Nicht speichern';
    Fehler := False;
    try
      DataModule2.SpeichereEheFallsNoetig(DataModule2.tblEhen);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Mehrdeutige Rueckverbindung wird abgelehnt');
    Check(DataModule2.tblEhen.State = dsEdit, 'Eingabe bleibt erhalten');
    DataModule2.tblEhen.Cancel;
    Pruefe(Basis + 3, Basis + 1, 'Hort', 'Rueckrichtung');
    Check(DataModule2.tblPersonen.Locate('Nummer', Basis + 2, []));
    DataModule2.tblEhen.Append;
    DataModule2.tblEhenNummer.AsInteger := Basis + 2;
    DataModule2.tblEhenEpnum.AsInteger := Basis + 3;
    DataModule2.tblEhenVerbind.AsString := 'Verlobung';
    AlterPost := DataModule2.tblEhen.AfterPost;
    try
      DataModule2.tblEhen.AfterPost := StoppePosting;
      Fehler := False;
      try
        DataModule2.SpeichereEheFallsNoetig(DataModule2.tblEhen);
      except
        on EEhePostingProbe do Fehler := True;
      end;
      Check(Fehler, 'Fehler nach Insert wird gemeldet');
      Check(DataModule2.tblEhen.State = dsInsert, 'Insert nach Rollback wiederhergestellt');
      CheckEquals(Basis + 3, DataModule2.tblEhenEpnum.AsInteger);
      CheckEquals('Verlobung', DataModule2.tblEhenVerbind.AsString);
    finally
      DataModule2.tblEhen.AfterPost := AlterPost;
    end;
    DataModule2.SpeichereEheFallsNoetig(DataModule2.tblEhen);
    Pruefe(Basis + 2, Basis + 3, 'Verbind', 'Verlobung');
    Pruefe(Basis + 3, Basis + 2, 'Verbind', 'Verlobung');
    NeueEhe(Basis + 4, Basis + 1, 'Alt');
    Check(Ehen.Locate('Nummer;Epnum', VarArrayOf([Basis + 4, Basis + 1]), []));
    Form1.EheFrame.dscEhe.DataSet := Ehen;
    Ehen.Edit;
    Ehen.FieldByName('Hjahr').AsString := '1925';
    Form1.tabEhenuaExit(nil);
    Pruefe(Basis + 4, Basis + 1, 'Hjahr', '1925');
    Pruefe(Basis + 1, Basis + 4, 'Hjahr', '1925');
    CheckEquals(Basis + 2, DataModule2.tblPersonenNummer.AsInteger,
      'Unabhaengige Datenquelle positioniert globale Person nicht um');
    Check(Ehen.Locate('Nummer;Epnum', VarArrayOf([Basis + 4, Basis + 1]), []));
    Ehen.Edit;
    Ehen.FieldByName('Hjahr').AsString := '1926';
    AlterPost := Ehen.AfterPost;
    try
      Ehen.AfterPost := StoppePosting;
      Fehler := False;
      try
        Form1.tabEhenuaExit(nil);
      except
        on EEhePostingProbe do Fehler := True;
      end;
      Check(Fehler, 'Fehler der unabhaengigen Datenquelle wird gemeldet');
      Check(Ehen.State = dsEdit, 'Unabhaengige Eingabe nach Rollback erhalten');
      CheckEquals('1926', Ehen.FieldByName('Hjahr').AsString);
    finally
      Ehen.AfterPost := AlterPost;
      if Ehen.State in [dsEdit, dsInsert] then Ehen.Cancel;
    end;
    Pruefe(Basis + 4, Basis + 1, 'Hjahr', '1925');
    Pruefe(Basis + 1, Basis + 4, 'Hjahr', '1925');
    Check(Ehen.Locate('Nummer;Epnum', VarArrayOf([Basis + 4, Basis + 1]), []));
    Ehen.Edit;
    Ehen.FieldByName('Hjahr').AsString := '1927';
    Form1.tabEhenuaExit(nil);
    Pruefe(Basis + 4, Basis + 1, 'Hjahr', '1927');
    Pruefe(Basis + 1, Basis + 4, 'Hjahr', '1927');
    NeueEhe(Basis + 2, Basis + 3, 'Zweite');
    NeueEhe(Basis + 3, Basis + 2, 'Zweite');
    Datenbank := DataModule2.tblEhen.OpenDatabase;
    AlteIsolation := Datenbank.TransIsolation;
    try
      Datenbank.TransIsolation := tiDirtyRead;
      Datenbank.StartTransaction;
      try
        Fehler := False;
        try
          DataModule2.EntfernePartnerverbindung(Basis + 3);
        except
          on E: Exception do Fehler := True;
        end;
        Check(Fehler, 'Bereits offene Transaktion wird abgelehnt');
      finally
        if Datenbank.InTransaction then Datenbank.Rollback;
      end;
    finally
      Datenbank.TransIsolation := AlteIsolation;
      DataModule2.tblEhen.CloseDatabase(Datenbank);
    end;
    Pruefe(Basis + 2, Basis + 3, 'Verbind', 'Verlobung');
    Pruefe(Basis + 3, Basis + 2, 'Verbind', 'Verlobung');
    DataModule2.tblEhen.Refresh;
    Check(DataModule2.tblEhen.Locate('Epnum', Basis + 3, []));
    DataModule2.tblEhen.Edit;
    DataModule2.EntfernePartnerverbindung(Basis + 3);
    Ehen.Refresh;
    Check(not Ehen.Locate('Nummer;Epnum',
      VarArrayOf([Basis + 2, Basis + 3]), []), 'Alle Hinverbindungen entfernt');
    Check(not Ehen.Locate('Nummer;Epnum',
      VarArrayOf([Basis + 3, Basis + 2]), []), 'Alle Rueckverbindungen entfernt');
    Pruefe(Basis + 2, Basis + 1, 'Trauz', 'Zeuge');
    CheckEquals(Basis + 2, DataModule2.tblPersonenNummer.AsInteger,
      'Person beim Entfernen nicht umpositioniert');
    NeueEhe(Basis + 2, Basis + 4, 'Einseitig');
    DataModule2.EntfernePartnerverbindung(Basis + 4);
    Ehen.Refresh;
    Check(not Ehen.Locate('Nummer;Epnum',
      VarArrayOf([Basis + 2, Basis + 4]), []), 'Einseitige Verbindung entfernt');
    Pruefe(Basis + 4, Basis + 1, 'Hjahr', '1927');
  finally
    Form1.EheFrame.dscEhe.DataSet := AlterEheQuelle;
    if DataModule2.tblEhen.State in [dsEdit, dsInsert] then DataModule2.tblEhen.Cancel;
    if Vorher > 0 then DataModule2.tblPersonen.Locate('Nummer', Vorher, []);
    if Ehen.Active then
    begin
      Ehen.First;
      while not Ehen.Eof do
        if (Ehen.FieldByName('Nummer').AsInteger > Basis) and
          (Ehen.FieldByName('Nummer').AsInteger <= Basis + Eingefuegt) and
          (Ehen.FieldByName('Epnum').AsInteger > Basis) and
          (Ehen.FieldByName('Epnum').AsInteger <= Basis + Eingefuegt) then
          Ehen.Delete
        else Ehen.Next;
    end;
    if Personen.Active then
      for I := 1 to Eingefuegt do
        if Personen.FindKey([Basis + I]) then Personen.Delete;
    Ehen.Free;
    Personen.Free;
    DataModule2.tblPersonen.Refresh;
    Form1.anzeigen;
  end;
end;

procedure TEheHostTests.TestGemeinsameElternOhneEhe;
const
  Basis = 1900000100;
var
  Personen, Ehen: TTable;
  Daten: TPersonenVerbindungen;
  I, Vorher, Treffer, Zeile, Nr, Eingefuegt, EheAnzahl: Integer;
  EheEingefuegt: Boolean;
begin
  Personen := TTable.Create(nil);
  Ehen := TTable.Create(nil);
  Vorher := DataModule2.tblPersonenNummer.AsInteger;
  Eingefuegt := 0;
  EheEingefuegt := False;
  try
    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    Personen.Open;
    for I := 1 to 9 do
      Check(not Personen.FindKey([Basis + I]), 'Testnummer muss frei sein');
    for I := 1 to 9 do
    begin
      Personen.Append;
      Personen.FieldByName('Nummer').AsInteger := Basis + I;
      Personen.FieldByName('Name').AsString := 'Elternprobe';
      Personen.FieldByName('Geschlecht').AsString := 'd';
      case I of
        4, 5: begin
          Personen.FieldByName('Vater').AsInteger := Basis + 1;
          Personen.FieldByName('Mutter').AsInteger := Basis + 2;
        end;
        6: begin
          Personen.FieldByName('Mutter').AsInteger := Basis + 1;
          Personen.FieldByName('Vater').AsInteger := Basis + 3;
        end;
        7: begin
          Personen.FieldByName('Vater').AsInteger := Basis + 1;
          Personen.FieldByName('Mutter').AsInteger := Basis + 999;
        end;
        8: begin
          Personen.FieldByName('Vater').AsInteger := Basis + 1;
          Personen.FieldByName('Mutter').AsInteger := Basis + 1;
        end;
        9: begin
          Personen.FieldByName('Vater').AsInteger := Basis + 1;
          Personen.FieldByName('Mutter').AsInteger := Basis + 9;
        end;
      end;
      Personen.Post;
      Inc(Eingefuegt);
    end;
    Ehen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Ehen.TableName := DataModule2.tblEhen.TableName;
    Ehen.Open;
    EheAnzahl := Ehen.RecordCount;
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := Basis + 1;
    Ehen.FieldByName('Epnum').AsInteger := Basis + 3;
    Ehen.FieldByName('Verbind').AsString := 'Verlobung';
    Ehen.Post;
    EheEingefuegt := True;
    DataModule2.tblPersonen.Refresh;
    Check(DataModule2.tblPersonen.Locate('Nummer', Basis + 1, []));
    DataModule2.tblEhen.Refresh;
    DataModule2.LesePersonenVerbindungen(Daten);
    CheckEquals(2, Length(Daten), 'Ein abgeleiteter und ein vorhandener Partner');
    Treffer := 0;
    for I := 0 to High(Daten) do
      if Daten[I].Nummer = Basis + 2 then Inc(Treffer);
    CheckEquals(1, Treffer, 'Mehrere Kinder erzeugen nur eine Verbindung');
    Form1.ehenanz;
    Zeile := -1;
    for I := 0 to Form1.EheFrame.grdPartner.RowCount - 1 do
      if Form1.EheFrame.VM.Sprungnummer(I, Nr) and (Nr = Basis + 2) then
        Zeile := I;
    Check(Zeile >= 0, 'Abgeleitete Verbindung im Ehe-Tab');
    Treffer := 0;
    for I := 0 to Form1.BearbeitenFrame.grdVerbindungen.RowCount - 1 do
      if Form1.BearbeitenFrame.VerbindungsSprungdaten.Nummer(I, Nr) and
        (Nr = Basis + 2) then Inc(Treffer);
    CheckEquals(1, Treffer, 'Abgeleitete Verbindung im Bearbeiten-Tab');
    Form1.VerbindungAuswaehlen(Basis + 3);
    Check(Form1.EheFrame.dscEhe.Enabled);
    Form1.EheFrame.grdPartner.Row := Zeile;
    Form1.EheFrame.grdPartnerClick(nil);
    Check(not Form1.EheFrame.dscEhe.Enabled, 'Kein fremder Datensatz editierbar');
    Check(not Form1.EheFrame.cmbWert23.Enabled, 'Quellen nicht editierbar');
    Form1.tabEhenuaExit(nil);
    DataModule2.EntfernePartnerverbindung(Basis + 2);
    CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger);
    Ehen.Refresh;
    CheckEquals(EheAnzahl + 1, Ehen.RecordCount, 'Anzeige veraendert keine Ehedaten');
    Check(Ehen.Locate('Nummer;Epnum', VarArrayOf([Basis + 1, Basis + 3]), []));
    CheckEquals('Verlobung', Ehen.FieldByName('Verbind').AsString);
    Form1.VerbindungAuswaehlen(Basis + 3);
    Check(Form1.EheFrame.dscEhe.Enabled, 'Echte Verbindung wieder editierbar');
    Check(DataModule2.tblPersonen.Locate('Nummer', Basis + 2, []));
    DataModule2.LesePersonenVerbindungen(Daten);
    CheckEquals(1, Length(Daten), 'Elternbeziehung ist auch umgekehrt sichtbar');
    CheckEquals(Basis + 1, Daten[0].Nummer);
  finally
    Form1.EheFrame.SetzeVerbindungBearbeitbar(True);
    if Vorher > 0 then DataModule2.tblPersonen.Locate('Nummer', Vorher, []);
    if Ehen.Active and EheEingefuegt then
    begin
      Ehen.First;
      while not Ehen.Eof do
        if (Ehen.FieldByName('Nummer').AsInteger = Basis + 1) and
          (Ehen.FieldByName('Epnum').AsInteger = Basis + 3) then Ehen.Delete
        else Ehen.Next;
    end;
    if Personen.Active then
      for I := 1 to Eingefuegt do
        if Personen.FindKey([Basis + I]) then Personen.Delete;
    Ehen.Free;
    Personen.Free;
    DataModule2.tblPersonen.Refresh;
    Form1.anzeigen;
  end;
end;

procedure ErstelleEheTestdaten(ADaten: TClientDataSet);
const
  Felder: array[0..17] of string = ('Htag', 'Hmonat', 'Hjahr', 'Trauz',
    'Satag', 'Samonat', 'Sajahr', 'Satrauz', 'Verbind', 'Schtag',
    'Schmonat', 'Schjahr', 'Hort', 'Saort', 'Schort', 'Hqu', 'Saqu', 'Schqu');
var
  I: Integer;
begin
  ADaten.FieldDefs.Add('Nummer', ftInteger);
  ADaten.FieldDefs.Add('Epnum', ftInteger);
  for I := Low(Felder) to High(Felder) do
    ADaten.FieldDefs.Add(Felder[I], ftString, 40);
  ADaten.CreateDataSet;
end;

procedure TEheHostTests.TestPartnerauswahlVerwendetFrameDatenquelle;
var
  Daten: TClientDataSet;
  Alt: TDataSet;
  Person, AlteEhe: Integer;
  Zeilen: TEheZeilen;
begin
  Daten := TClientDataSet.Create(nil);
  Alt := Form1.EheFrame.dscEhe.DataSet;
  Person := DataModule2.tblPersonenNummer.AsInteger;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.VerbindungAuswaehlen(2);
    AlteEhe := DataModule2.tblEhenNumr.AsInteger;
    ErstelleEheTestdaten(Daten);
    Daten.Append;
    Daten.FieldByName('Nummer').AsInteger := 1;
    Daten.FieldByName('Epnum').AsInteger := 3;
    Daten.FieldByName('Hqu').AsString := 'Andere Person';
    Daten.Post;
    Daten.Append;
    Daten.FieldByName('Nummer').AsInteger := 101;
    Daten.FieldByName('Epnum').AsInteger := 2;
    Daten.FieldByName('Hqu').AsString := 'Erste';
    Daten.Post;
    Daten.Append;
    Daten.FieldByName('Nummer').AsInteger := 101;
    Daten.FieldByName('Epnum').AsInteger := 3;
    Daten.FieldByName('Hqu').AsString := 'Zweite';
    Daten.FieldByName('Htag').AsString := '1';
    Daten.FieldByName('Hmonat').AsString := '1';
    Daten.FieldByName('Hjahr').AsString := '2000';
    Daten.Post;
    Daten.Append;
    Daten.FieldByName('Nummer').AsInteger := 1;
    Daten.FieldByName('Epnum').AsInteger := 5;
    Daten.Post;
    Form1.EheFrame.dscEhe.DataSet := Daten;
    Daten.First;
    Daten.Next;
    Daten.Edit;
    Daten.FieldByName('Hqu').AsString := 'Gespeichert';
    Form1.VerbindungAuswaehlen(3);
    CheckEquals(101, Daten.FieldByName('Nummer').AsInteger,
      'Person stammt aus der lokalen Ehedatenquelle');
    CheckEquals(3, Daten.FieldByName('Epnum').AsInteger);
    CheckEquals('Zweite', Form1.EheFrame.cmbWert23.Text);
    CheckEquals(WochentagName('1.1.2000'),
      Form1.EheFrame.lblWochentagKirchlich.Caption);
    CheckEquals(AlteEhe, DataModule2.tblEhenNumr.AsInteger,
      'Das globale Dataset wurde nicht positioniert');
    Form1.VerbindungAuswaehlen(999);
    CheckEquals(101, Daten.FieldByName('Nummer').AsInteger,
      'Erfolglose Suche behaelt den lokalen Eigentuemer');
    CheckEquals(3, Daten.FieldByName('Epnum').AsInteger);
    Form1.VerbindungAuswaehlen(3);
    CheckEquals(101, Daten.FieldByName('Nummer').AsInteger);
    CheckEquals('Zweite', Form1.EheFrame.cmbWert23.Text);
    Daten.First;
    Daten.Next;
    CheckEquals('Gespeichert', Daten.FieldByName('Hqu').AsString,
      'Aenderung vor dem Wechsel im Frame-Dataset gespeichert');
    Daten.Last;
    Daten.Prior;
    SetLength(Zeilen, 1);
    Zeilen[0].Nummer := 2;
    Form1.EheZeilenEreignisse.Melden(Form1, Zeilen);
    Form1.tabEhenuaEnter(nil);
    CheckEquals(101, Daten.FieldByName('Nummer').AsInteger,
      'Tab-Eintritt behaelt den Eigentumer der lokalen Quelle');
    CheckEquals(2, Daten.FieldByName('Epnum').AsInteger);
    CheckEquals(AlteEhe, DataModule2.tblEhenNumr.AsInteger);
  finally
    Form1.EheFrame.dscEhe.DataSet := Alt;
    Daten.Free;
    DataModule2.tblPersonen.Locate('Nummer', Person, []);
    Form1.anzeigen;
  end;
end;

procedure TEheHostTests.TestEhequelleVerwendetFrameDatenquelle;
var
  Daten: TClientDataSet;
  Alt: TDataSet;
  AlterModus: Integer;
  Vorher: string;
begin
  Daten := TClientDataSet.Create(nil);
  Alt := Form1.EheFrame.dscEhe.DataSet;
  AlterModus := gIntWert110;
  try
    ErstelleEheTestdaten(Daten);
    Daten.Append;
    Daten.FieldByName('Hqu').AsString := 'Alt';
    Daten.Post;
    Vorher := DataModule2.tblEhenHqu.AsString;
    Form1.EheFrame.dscEhe.DataSet := Daten;
    Form1.EheFrame.cmbWert23.Text := 'Neu';
    gIntWert110 := 1;
    Form1.EheortVerlassen(Form1.EheFrame.cmbWert23);
    CheckEquals('Neu', Daten.FieldByName('Hqu').AsString);
    Check(Daten.State = dsBrowse, 'Quelle wurde gespeichert');
    CheckEquals(Vorher, DataModule2.tblEhenHqu.AsString,
      'Die parallele Ehe bleibt unveraendert');
    Form1.EheFrame.cmbWert23.Text := '';
    Form1.SchreibeQuellenfeld(Form1.EheFrame.cmbWert23);
    CheckEquals('', Daten.FieldByName('Hqu').AsString,
      'Auch der Quellen-Exit verwendet das Frame-Dataset');
    CheckEquals(Vorher, DataModule2.tblEhenHqu.AsString,
      'Der Quellen-Exit veraendert die parallele Ehe nicht');
  finally
    gIntWert110 := AlterModus;
    Form1.EheFrame.dscEhe.DataSet := Alt;
    Daten.Free;
  end;
end;

procedure TEheHostTests.StoppePosting(DataSet: TDataSet);
begin
  raise EEhePostingProbe.Create('Posting abgebrochen');
end;

procedure TEheHostTests.TestTabExitVerwendetFrameDatenquelle;
var
  Daten, Alt: TDataSet;
  Vorher: string;
begin
  Daten := TClientDataSet.Create(nil);
  Alt := Form1.EheFrame.dscEhe.DataSet;
  try
    ErstelleEheTestdaten(TClientDataSet(Daten));
    Daten.Append;
    Daten.FieldByName('Verbind').AsString := 'Alt';
    Daten.Post;
    Vorher := DataModule2.tblEhenVerbind.AsString;
    Form1.EheFrame.dscEhe.DataSet := Daten;
    Daten.Edit;
    Daten.FieldByName('Verbind').AsString := 'Neu';
    Form1.tabEhenuaExit(nil);
    Check(Daten.State = dsBrowse, 'Das Dataset des Frames wurde gespeichert');
    CheckEquals('Neu', Daten.FieldByName('Verbind').AsString);
    CheckEquals(Vorher, DataModule2.tblEhenVerbind.AsString,
      'Das globale Dataset bleibt unveraendert');
  finally
    Form1.EheFrame.dscEhe.DataSet := Alt;
    Daten.Free;
  end;
end;

procedure TEheHostTests.TestTabExitMeldetPostingfehler;
var
  Daten: TClientDataSet;
  Alt: TDataSet;
  Fehler: Boolean;
begin
  Daten := TClientDataSet.Create(nil);
  Alt := Form1.EheFrame.dscEhe.DataSet;
  try
    ErstelleEheTestdaten(Daten);
    Daten.Append;
    Daten.FieldByName('Verbind').AsString := 'Alt';
    Daten.Post;
    Form1.EheFrame.dscEhe.DataSet := Daten;
    Daten.Edit;
    Daten.FieldByName('Verbind').AsString := 'Neu';
    Daten.BeforePost := StoppePosting;
    Fehler := False;
    try
      Form1.tabEhenuaExit(nil);
    except
      on EEhePostingProbe do Fehler := True;
    end;
    Check(Fehler, 'Der Schreibfehler darf nicht unterdrueckt werden');
    Check(Daten.State = dsEdit, 'Die Eingabe bleibt zur Korrektur erhalten');
  finally
    Daten.BeforePost := nil;
    if Daten.State in [dsEdit, dsInsert] then Daten.Cancel;
    Form1.EheFrame.dscEhe.DataSet := Alt;
    Daten.Free;
  end;
end;

procedure TEheHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TEheFrame;
begin
  Check(Form1.FindComponent('EheFrame') is TEheFrame,
    'Hauptformular hostet TEheFrame');
  frame := Form1.FindComponent('EheFrame') as TEheFrame;
  Check(frame.Align = alClient, 'Ehe-Frame fuellt die Tabseite');
  CheckEquals(Form1.tabEhenua.ClientHeight, frame.Height,
    'Ehe-Frame folgt der Tabhoehe');
  Check((GetWindowLong(frame.Handle, GWL_STYLE) and WS_VSCROLL) = 0,
    'Ehe-Frame ohne vertikalen Scrollbalken');
  Check(Form1.EheFrame.grdPartner = frame.grdPartner,
    'StringGrid3-Alias zeigt auf das Frame-Gitter');
  Check(Form1.EheFrame.lblWert67 = frame.lblWert67, 'Label67-Alias zeigt auf das Frame');
  Check(frame.dbeHtag.DataSource = frame.dscEhe, 'Frame besitzt die DataSource');
  Check(frame.dscEhe.DataSet = DataModule2.tblEhen, 'Originales BDE-DataSet');
  Check(DataModule2.tblEhen.MasterSource = DataModule2.dscPersonen,
    'Person bleibt Master der Verbindungen');
  CheckEquals('Htag', frame.dbeHtag.DataField, 'DataField Htag');
  CheckEquals('Verbind', frame.dbcVerbind.DataField, 'DataField Verbind');
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
end;

procedure TEheHostTests.TestTabBindingsUnveraendert;
var
  enterEvent, exitEvent, showEvent: TNotifyEvent;
begin
  CheckEquals('Ehen u.a.', Form1.tabEhenua.Caption);
  enterEvent := Form1.tabEhenuaEnter;
  exitEvent := Form1.tabEhenuaExit;
  showEvent := Form1.tabEhenuaShow;
  Check(TMethod(Form1.tabEhenua.OnEnter).Code = TMethod(enterEvent).Code,
    'TabSheet4Enter bleibt der echte OnEnter-Handler');
  Check(TMethod(Form1.tabEhenua.OnExit).Code = TMethod(exitEvent).Code,
    'TabSheet4Exit bleibt der echte OnExit-Handler');
  Check(TMethod(Form1.tabEhenua.OnShow).Code = TMethod(showEvent).Code,
    'TabSheet4Show bleibt der echte OnShow-Handler');
end;

procedure TEheHostTests.TestTitelKette;
var
  frame: TEheFrame;
begin
  frame := Form1.FindComponent('EheFrame') as TEheFrame;
  Form1.EheTitelEreignisse.Melden(Form1, 'Mustermann', 'Max');
  CheckEquals('Verbindung(en) von : Mustermann Max', frame.lblWert67.Caption);
end;

procedure TEheHostTests.TestZeilenKetteRepariertGitter;
var
  frame: TEheFrame;
  zeilen: TEheZeilen;
begin
  frame := Form1.FindComponent('EheFrame') as TEheFrame;
  SetLength(zeilen, 2);
  zeilen[0].Spalte[0] := '';
  zeilen[0].Spalte[1] := '     12';
  zeilen[0].Spalte[2] := 'Meier Hans';
  zeilen[0].Spalte[3] := 'J';
  zeilen[0].Spalte[4] := '';
  zeilen[0].Spalte[5] := 'oo';
  zeilen[1].Spalte[1] := '     13';
  zeilen[1].Spalte[2] := 'Schulz Anna';
  zeilen[1].Spalte[5] := 'ooK1980';

  { Der vorher fehlende Block: Host -> VM -> View. }
  Form1.EheZeilenEreignisse.Melden(Form1, zeilen);

  CheckEquals(2, frame.grdPartner.RowCount);
  CheckEquals('     12', frame.grdPartner.Cells[0, 0],
    'Ehepartner-Nummer steht jetzt in Spalte 0');
  CheckEquals('Meier Hans', frame.grdPartner.Cells[1, 0]);
  CheckEquals('oo', frame.grdPartner.Cells[4, 0]);
  CheckEquals('     13', frame.grdPartner.Cells[0, 1]);
  CheckEquals('Schulz Anna', frame.grdPartner.Cells[1, 1]);
end;

procedure TEheHostTests.TestAktionKetteZumHost;
var
  frame: TEheFrame;
  aktionen: IEheAktionen;
begin
  frame := Form1.FindComponent('EheFrame') as TEheFrame;
  Check(Assigned(frame.VM), 'VM vorhanden');
  Check(Form1.GetInterface(IEheAktionen, aktionen),
    'Host implementiert den fachlichen Vertrag');
  Check(Assigned(aktionen), 'Interface-Referenz ist gesetzt');
  Check(DataModule2.tblEhen.Active, 'Legacy-Dataset bleibt aktiv');
  frame.HjahrExit(frame.dbeHjahr);
  frame.SajahrExit(frame.dbeSajahr);
  frame.SchjahrExit(frame.dbeSchjahr);
  frame.VerbindExit(frame.dbcVerbind);
  frame.HeiratsortExit(frame.cmbWert20);
  frame.StandesamtortExit(frame.cmbWert21);
  frame.ScheidungsortExit(frame.cmbWert22);
  frame.HeiratsquelleExit(frame.cmbWert23);
  frame.StandesamtsquelleExit(frame.cmbWert24);
  frame.ScheidungsquelleExit(frame.cmbWert25);
  Check(Form1.EheTitelEreignisse.Anzahl > 0,
    'Host-Titelliste hat mindestens den VM-Abonnenten');
  Check(Form1.EheZeilenEreignisse.Anzahl > 0,
    'Host-Zeilenliste hat mindestens den VM-Abonnenten');
end;

procedure TEheHostTests.TestFeldExitVertragZumLegacyDispatcher;
var
  frame: TEheFrame;
  aktionen: IEheAktionen;
begin
  frame := Form1.EheFrame;
  Check(Form1.GetInterface(IEheAktionen, aktionen),
    'Host implementiert den Fachvertrag');
  if not Assigned(aktionen) then
    Exit;
  aktionen.EheFeldVerlassen(eaHeiratsquelleExit);
  aktionen.EheFeldVerlassen(eaStandesamtsquelleExit);
  aktionen.EheFeldVerlassen(eaScheidungsquelleExit);
  Check(DataModule2.tblEhen.Active,
    'Fachvertrag fuehrt ueber die Legacy-Handler ohne Dataset-Wechsel');
  Check(Assigned(frame), 'Frame bleibt fuer den gesamten Aufruf aktiv');
end;

procedure TEheHostTests.TestVerbindungsartExitNormalisiertUndSpeichert;
var
  frame: TEheFrame;
  vorher: Integer;
  original: Variant;
begin
  frame := Form1.EheFrame;
  Check(Assigned(frame.dbcVerbind.OnExit));
  Check(TMethod(frame.dbcVerbind.OnExit).Data = frame,
    'Verbindungsart-Exit gehoert dem EheFrame');
  vorher := DataModule2.tblPersonenNummer.AsInteger;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.VerbindungAuswaehlen(2);
    CheckEquals(2, DataModule2.tblEhenEpnum.AsInteger);
    original := DataModule2.tblEhenVerbind.Value;
    try
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenVerbind.AsString := 'Eheschl';
      frame.dbcVerbind.OnExit(frame.dbcVerbind);
      CheckEquals('Eheschliessung', DataModule2.tblEhenVerbind.AsString);
      Check(DataModule2.tblEhen.State = dsBrowse, 'Normalisierung speichert');
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenVerbind.AsString := 'Eheschliessung';
      frame.dbcVerbind.OnExit(frame.dbcVerbind);
      Check(DataModule2.tblEhen.State = dsBrowse,
        'Auch ein bereits normalisierter Treffer wird gespeichert');
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenVerbind.AsString := 'EHESCHL';
      frame.dbcVerbind.OnExit(frame.dbcVerbind);
      CheckEquals('EHESCHL', DataModule2.tblEhenVerbind.AsString);
      Check(DataModule2.tblEhen.State = dsEdit,
        'Gross-/Kleinschreibung bleibt unveraendert');
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenVerbind.AsString := 'andere Bez';
      frame.dbcVerbind.OnExit(frame.dbcVerbind);
      CheckEquals('andere Beziehung', DataModule2.tblEhenVerbind.AsString);
      Check(DataModule2.tblEhen.State = dsBrowse, 'Normalisierung speichert');
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenVerbind.AsString := 'Verlobung';
      frame.dbcVerbind.OnExit(frame.dbcVerbind);
      CheckEquals('Verlobung', DataModule2.tblEhenVerbind.AsString);
      Check(DataModule2.tblEhen.State = dsEdit, 'Unveraenderter Wert bleibt im Edit');
    finally
      DataModule2.tblEhen.Cancel;
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenVerbind.Value := original;
      DataModule2.tblEhen.Post;
    end;
  finally
    DataModule2.tblPersonen.Locate('Nummer', vorher, []);
    Form1.anzeigen;
  end;
end;

procedure TEheHostTests.TestVerbindungsartExitVerwendetControlDatenquelle;
var
  Daten: TClientDataSet;
  Quelle, AlteQuelle: TDataSource;
  Person: Integer;
  Vorher: string;
begin
  Daten := TClientDataSet.Create(nil);
  Quelle := TDataSource.Create(nil);
  AlteQuelle := Form1.EheFrame.dbcVerbind.DataSource;
  Person := DataModule2.tblPersonenNummer.AsInteger;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.VerbindungAuswaehlen(2);
    Vorher := DataModule2.tblEhenVerbind.AsString;
    Daten.FieldDefs.Add('Verbind', ftString, 40);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('Verbind').AsString := 'Eheschl';
    Daten.Post;
    Quelle.DataSet := Daten;
    Form1.EheFrame.dbcVerbind.DataSource := Quelle;
    Form1.EheFrame.VerbindExit(Form1.EheFrame.dbcVerbind);
    CheckEquals('Eheschliessung', Daten.FieldByName('Verbind').AsString);
    Check(Daten.State = dsBrowse, 'Control-Dataset wurde gespeichert');
    CheckEquals(Vorher, DataModule2.tblEhenVerbind.AsString,
      'Das parallel positionierte Datenmodul-Dataset bleibt unveraendert');
  finally
    Form1.EheFrame.dbcVerbind.DataSource := AlteQuelle;
    Quelle.Free;
    Daten.Free;
    DataModule2.tblPersonen.Locate('Nummer', Person, []);
    Form1.anzeigen;
  end;
end;

procedure TEheHostTests.TestEheortVerwendetControlDatenquelle;
var
  Daten: TClientDataSet;
  Quelle, AlteQuelle: TDataSource;
  Person: Integer;
  Vorher: string;
begin
  Daten := TClientDataSet.Create(nil);
  Quelle := TDataSource.Create(nil);
  AlteQuelle := Form1.EheFrame.cmbWert20.DataSource;
  Person := DataModule2.tblPersonenNummer.AsInteger;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.VerbindungAuswaehlen(2);
    Vorher := DataModule2.tblEhenHort.AsString;
    Daten.FieldDefs.Add('Hort', ftString, 40);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('Hort').AsString := 'Alt';
    Daten.Post;
    Quelle.DataSet := Daten;
    Form1.EheFrame.cmbWert20.DataSource := Quelle;
    DataModule2.SpeichereEheort(Form1.EheFrame.cmbWert20.Field, '', False);
    CheckEquals('', Daten.FieldByName('Hort').AsString);
    Check(Daten.State = dsBrowse, 'Control-Dataset wurde gespeichert');
    CheckEquals(Vorher, DataModule2.tblEhenHort.AsString,
      'Das parallel positionierte Datenmodul-Dataset bleibt unveraendert');
  finally
    Form1.EheFrame.cmbWert20.DataSource := AlteQuelle;
    Quelle.Free;
    Daten.Free;
    DataModule2.tblPersonen.Locate('Nummer', Person, []);
    Form1.anzeigen;
  end;
end;

procedure TEheHostTests.TestWochentagsabfrageImFrame;
var
  frame: TEheFrame;
begin
  frame := Form1.EheFrame;
  frame.AktualisiereWochentag(aedKirchlich);
  CheckEquals(Form1.DatumsAnzeige.EheWochentag(aedKirchlich),
    frame.lblWochentagKirchlich.Caption);
  frame.AktualisiereWochentag(aedStandesamt);
  CheckEquals(Form1.DatumsAnzeige.EheWochentag(aedStandesamt),
    frame.lblWochentagStandesamt.Caption);
  frame.AktualisiereWochentag(aedTrennung);
  CheckEquals(Form1.DatumsAnzeige.EheWochentag(aedTrennung),
    frame.lblWochentagTrennung.Caption);
  frame.AktualisiereWochentage;
  CheckEquals(WochentagName(DataModule2.tblEhenHtag.AsString + '.' +
    DataModule2.tblEhenHmonat.AsString + '.' + DataModule2.tblEhenHjahr.AsString),
    frame.lblWochentagKirchlich.Caption);
  CheckEquals(WochentagName(DataModule2.tblEhenSatag.AsString + '.' +
    DataModule2.tblEhenSamonat.AsString + '.' + DataModule2.tblEhenSajahr.AsString),
    frame.lblWochentagStandesamt.Caption);
  CheckEquals(WochentagName(DataModule2.tblEhenSchtag.AsString + '.' +
    DataModule2.tblEhenSchmonat.AsString + '.' + DataModule2.tblEhenSchjahr.AsString),
    frame.lblWochentagTrennung.Caption);
end;

procedure TEheHostTests.TestPartnerSpaltenbreitenImFrame;
var
  Frame: TEheFrame;
  Breite: Integer;
begin
  Frame := Form1.EheFrame;
  Breite := Frame.grdPartner.Width;
  try
    Frame.grdPartner.Width := 200;
    Frame.AktualisierePartnerSpaltenbreiten;
    CheckEquals(26, Frame.grdPartner.ColWidths[0]);
    CheckEquals(90, Frame.grdPartner.ColWidths[1]);
    CheckEquals(24, Frame.grdPartner.ColWidths[2]);
    CheckEquals(24, Frame.grdPartner.ColWidths[3]);
    CheckEquals(30, Frame.grdPartner.ColWidths[4]);
    Frame.AktualisierePartnerSpaltenbreiten(2.0);
    CheckEquals(52, Frame.grdPartner.ColWidths[0]);
    CheckEquals(180, Frame.grdPartner.ColWidths[1]);
  finally
    Frame.grdPartner.Width := Breite;
    Frame.AktualisierePartnerSpaltenbreiten;
  end;
end;

procedure TEheHostTests.TestPartnerRasterInitialisierungImFrame;
var
  Frame: TEheFrame;
  Breiten: array[0..4] of Integer;
  Zeilenhoehe, I: Integer;
begin
  Frame := Form1.EheFrame;
  Zeilenhoehe := Frame.grdPartner.DefaultRowHeight;
  for I := 0 to 4 do
    Breiten[I] := Frame.grdPartner.ColWidths[I];
  try
    for I := 0 to 4 do
      Frame.grdPartner.ColWidths[I] := 20;
    Frame.InitialisierePartnerRaster(17, 1.5);
    CheckEquals(17, Frame.grdPartner.DefaultRowHeight);
    for I := 0 to 4 do
      CheckEquals(30, Frame.grdPartner.ColWidths[I]);
  finally
    Frame.grdPartner.DefaultRowHeight := Zeilenhoehe;
    for I := 0 to 4 do
      Frame.grdPartner.ColWidths[I] := Breiten[I];
  end;
end;

procedure TEheHostTests.TestPartnerAuswahlAmBdeDatensatz;
var
  frame: TEheFrame;
  vorher: Integer;
  zeilen: TEheZeilen;
begin
  frame := Form1.EheFrame;
  vorher := DataModule2.tblPersonenNummer.AsInteger;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []), 'Person 1 in M12');
    SetLength(zeilen, 1);
    Form1.EheZeilenEreignisse.Melden(Form1, zeilen);
    frame.grdPartner.Row := 0;
    frame.grdPartner.Cells[0, 0] := '2';
    frame.cmbWert20.Text := 'Unveraendert';
    frame.grdPartner.OnClick(frame.grdPartner);
    CheckEquals('Unveraendert', frame.cmbWert20.Text, 'keine Auswahl');
    zeilen[0].Nummer := -1;
    Form1.EheZeilenEreignisse.Melden(Form1, zeilen);
    frame.grdPartner.OnClick(frame.grdPartner);
    CheckEquals('Unveraendert', frame.cmbWert20.Text, 'Partner nicht gefunden');
    zeilen[0].Nummer := 2;
    Form1.EheZeilenEreignisse.Melden(Form1, zeilen);
    frame.grdPartner.Cells[0, 0] := 'abweichende Anzeige';
    frame.grdPartner.OnClick(frame.grdPartner);
    CheckEquals(1, DataModule2.tblEhenNummer.AsInteger);
    CheckEquals(2, DataModule2.tblEhenEpnum.AsInteger);
    CheckEquals(DataModule2.tblEhenHort.AsString, frame.cmbWert20.Text);
    CheckEquals(DataModule2.tblEhenHqu.AsString, frame.cmbWert23.Text);
    frame.cmbWert23.Text := 'Unveraendert';
    Form1.VerbindungAuswaehlen(-1);
    CheckEquals('Unveraendert', frame.cmbWert23.Text,
      'Unbekannter Partner veraendert die Quellenanzeige nicht');
    Form1.VerbindungAuswaehlen(2);
    CheckEquals(DataModule2.tblEhenHqu.AsString, frame.cmbWert23.Text);
    Check(DataModule2.tblPersonen.Locate('Nummer', 2, []), 'Person 2 in M12');
    zeilen[0].Nummer := 1;
    Form1.EheZeilenEreignisse.Melden(Form1, zeilen);
    frame.grdPartner.Cells[0, 0] := 'abweichende Anzeige';
    Form1.StringGrid3Click(Form1); { Legacy-Einstieg beim Tab-Wechsel }
    CheckEquals(2, DataModule2.tblEhenNummer.AsInteger);
    CheckEquals(1, DataModule2.tblEhenEpnum.AsInteger);
    CheckEquals(DataModule2.tblEhenHjahr.AsString, frame.dbeHjahr.Text);
  finally
    DataModule2.tblPersonen.Locate('Nummer', vorher, []);
    Form1.anzeigen;
  end;
end;

procedure TEheHostTests.TestBearbeitenSpeichernUndVerwerfen;
var
  frame: TEheFrame;
  feld: TField;
  vorher: Integer;
  original: Variant;
  probe: string;
begin
  frame := Form1.EheFrame;
  vorher := DataModule2.tblPersonenNummer.AsInteger;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []), 'Person 1 in M12');
    Form1.VerbindungAuswaehlen(2);
    CheckEquals(2, DataModule2.tblEhenEpnum.AsInteger);
    feld := frame.dbeTrauz.Field;
    Check(feld = DataModule2.tblEhenTrauz, 'gebundenes BDE-Feld');
    original := feld.Value;
    probe := 'Ehe-Test';
    try
      frame.dscEhe.Edit;
      feld.AsString := probe;
      CheckEquals(probe, frame.dbeTrauz.Text, 'Edit sichtbar im Control');
      frame.dscEhe.DataSet.Cancel;
      CheckEquals(feld.AsString, frame.dbeTrauz.Text, 'Cancel synchronisiert');
      Check(frame.dbeTrauz.Text <> probe, 'Aenderung verworfen');
      frame.dscEhe.Edit;
      feld.AsString := probe;
      frame.dscEhe.DataSet.Post;
      Form1.VerbindungAuswaehlen(2);
      CheckEquals(probe, frame.dbeTrauz.Text, 'Post bleibt nach erneuter Auswahl');
    finally
      DataModule2.tblEhen.Cancel;
      DataModule2.tblEhen.Edit;
      feld.Value := original;
      DataModule2.tblEhen.Post;
    end;
  finally
    DataModule2.tblPersonen.Locate('Nummer', vorher, []);
    Form1.anzeigen;
  end;
end;

initialization
  RegisterTest(TEheHostTests.Suite);
end.
