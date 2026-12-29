unit AHW52BufDataset;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, DB, BufDataset;

type
  { Konkrete Memory-DataSet-Klasse fuer die Projektverwendung. FPCs
    TBufDataset deklariert LoadBlobIntoBuffer abstrakt; die Projekt-
    Datensaetze enthalten keine Binaer-Blobs, daher wird ein klarer
    Laufzeitfehler statt einer abstrakten Methodenausnahme geliefert. }
  TAHW52BufDataset = class(TBufDataset)
  protected
    procedure LoadBlobIntoBuffer(FieldDef: TFieldDef;
      ABlobBuf: PBufBlobField); override;
  end;

implementation

uses
  SysUtils;

procedure TAHW52BufDataset.LoadBlobIntoBuffer(FieldDef: TFieldDef;
  ABlobBuf: PBufBlobField);
begin
  if ABlobBuf = nil then ;
  raise EDatabaseError.CreateFmt(
    'Blob-Feld "%s" wird im Memory-DataSet nicht unterstuetzt.',
    [FieldDef.Name]);
end;

end.
