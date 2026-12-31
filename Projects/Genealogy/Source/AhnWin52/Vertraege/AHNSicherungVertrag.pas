unit AHNSicherungVertrag;

{$mode objfpc}{$H+}

interface

uses Classes;

type
  TSicherungsKommentarVorbereiten = procedure of object;
  TSicherungsKommentarZeilen = function: TStrings of object;
  TSicherungsStatus = procedure(const AText: string) of object;

implementation

end.
