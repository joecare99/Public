program AHNWIN52;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}
  cthreads,
  {$ENDIF}{$ENDIF}
  Interfaces, printer4lazarus, AhnWin52Application;

{$R *.res}

begin
  RunAhnWin52;
end.
