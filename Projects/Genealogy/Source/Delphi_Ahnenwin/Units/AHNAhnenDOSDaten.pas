unit AHNAhnenDOSDaten;

interface

uses DBTables;

procedure ErstelleAhnenDOSHilfstabelle(ATabelle: TTable; const APfad: string);

implementation

uses DB, AHNImportExportFormatStrings;

procedure ErstelleAhnenDOSHilfstabelle(ATabelle: TTable; const APfad: string);
begin
  ATabelle.TableType := ttParadox;
  { B3.4/M13: das Original legte 'ahntab' ohne DatabaseName an und
    erreichte den Datenordner nur ueber den Start-CWD-Wechsel. Nach dem
    Entfernen dieses Wechsels landete die Hilfstabelle im fremden CWD.
    Die explizite Basis auf APfad stellt das urspruengliche wirksame
    Ziel wieder her; die benutzergewaehlte DB-Quelle bleibt Table23. }
  ATabelle.DatabaseName := APfad;
  ATabelle.TableName := IEAhnenDOSHilfstabelle;
  ATabelle.FieldDefs.Clear;
  ATabelle.FieldDefs.Add('n', ftAutoInc, 0, True);
  ATabelle.FieldDefs.Add('num', ftInteger, 0, True);
  ATabelle.FieldDefs.Add('name', ftString, 30, False);
  ATabelle.FieldDefs.Add('vornamen', ftString, 30, False);
  ATabelle.FieldDefs.Add('code', ftString, 30, False);
  ATabelle.FieldDefs.Add('geschlecht', ftString, 1, False);
  ATabelle.FieldDefs.Add('religion', ftString, 2, False);
  ATabelle.FieldDefs.Add('beruf', ftString, 30, False);
  ATabelle.FieldDefs.Add('Lebensorte', ftString, 80, False);
  ATabelle.FieldDefs.Add('gebtag', ftString, 2, False);
  ATabelle.FieldDefs.Add('gebmonat', ftString, 2, False);
  ATabelle.FieldDefs.Add('gebjahr', ftString, 4, False);
  ATabelle.FieldDefs.Add('gebort', ftString, 40, False);
  ATabelle.FieldDefs.Add('tauftag', ftString, 10, False);
  ATabelle.FieldDefs.Add('taufort', ftString, 40, False);
  ATabelle.FieldDefs.Add('taufpat', ftString, 55, False);
  ATabelle.FieldDefs.Add('htag1', ftString, 2, False);
  ATabelle.FieldDefs.Add('hmonat1', ftString, 2, False);
  ATabelle.FieldDefs.Add('hjahr1', ftString, 4, False);
  ATabelle.FieldDefs.Add('hort1', ftString, 40, False);
  ATabelle.FieldDefs.Add('trauz1', ftString, 55, False);
  ATabelle.FieldDefs.Add('htag2', ftString, 2, False);
  ATabelle.FieldDefs.Add('hmonat2', ftString, 2, False);
  ATabelle.FieldDefs.Add('hjahr2', ftString, 4, False);
  ATabelle.FieldDefs.Add('hort2', ftString, 40, False);
  ATabelle.FieldDefs.Add('trauz2', ftString, 55, False);
  ATabelle.FieldDefs.Add('htag3', ftString, 2, False);
  ATabelle.FieldDefs.Add('hmonat3', ftString, 2, False);
  ATabelle.FieldDefs.Add('hjahr3', ftString, 4, False);
  ATabelle.FieldDefs.Add('hort3', ftString, 40, False);
  ATabelle.FieldDefs.Add('trauz3', ftString, 55, False);
  ATabelle.FieldDefs.Add('sttag', ftString, 2, False);
  ATabelle.FieldDefs.Add('stmonat', ftString, 2, False);
  ATabelle.FieldDefs.Add('stjahr', ftString, 4, False);
  ATabelle.FieldDefs.Add('stort', ftString, 40, False);
  ATabelle.FieldDefs.Add('stalter', ftString, 3, False);
  ATabelle.FieldDefs.Add('todesurs', ftString, 15, False);
  ATabelle.FieldDefs.Add('begrtag', ftString, 10, False);
  ATabelle.FieldDefs.Add('begrort', ftString, 40, False);
  ATabelle.FieldDefs.Add('quelle', ftString, 60, False);
  ATabelle.FieldDefs.Add('sonstiges', ftString, 60, False);
  ATabelle.FieldDefs.Add('kommentar', ftMemo, 10, False);
  ATabelle.FieldDefs.Add('tx', ftString, 1, False);
  { 005AFF40..5AFF76: IndexDefs - Primverzeichnis auf 'n', Arbeits-
    verzeichnis 'ein' auf name;gebjahr;gebmonat;gebtag. }
  ATabelle.IndexDefs.Clear;
  ATabelle.IndexDefs.Add('', 'n', [ixPrimary]);
  ATabelle.IndexDefs.Add(IEAhnenDOSArbeitsindex, IEAhnenDOSIndexfelder,
    [ixCaseInsensitive]);
  ATabelle.CreateTable;
  ATabelle.IndexName := IEAhnenDOSArbeitsindex;
  ATabelle.Open;
end;

end.
