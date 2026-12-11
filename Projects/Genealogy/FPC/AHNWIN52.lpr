program AHNWIN52;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  Interfaces, printer4lazarus, AhnWin52Application;

{$R *.res}

begin
  RunAhnWin52;
end.
