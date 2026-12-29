unit AHNOsterberechnungHTML;

{$mode objfpc}{$H+}

interface

procedure SchreibeOsterberechnungHTML(const ADateiname: string; AJahr: Integer;
  const ASchriftname: string; ASchriftgroesse: Integer);

implementation

uses Classes, SysUtils, AHNBrowserOsternVM;

function CSSSchriftname(const AName: string): string;
var
  C: Char;
begin
  if Trim(AName) = '' then Exit('sans-serif');
  Result := '"';
  for C in AName do
    if C in ['"', '\', '<', '>', #0..#31, #127] then
      Result := Result + '\' + IntToHex(Ord(C), 2) + ' '
    else
      Result := Result + C;
  Result := Result + '",sans-serif';
end;

procedure SchreibeOsterberechnungHTML(const ADateiname: string; AJahr: Integer;
  const ASchriftname: string; ASchriftgroesse: Integer);
var
  Sonntage: TOsterSonntage;
  Zeilen: TStringList;
  I: Integer;
  Zeilenanfang, Titel: string;
begin
  Sonntage := TForm10ViewModel.Sonntage(AJahr);
  Titel := Format('Sonntage vor und nach Ostern %d', [AJahr]);
  Zeilen := TStringList.Create;
  try
    Zeilen.Add('<!doctype html>');
    Zeilen.Add('<html lang="de"><head><meta charset="utf-8">');
    Zeilen.Add('<title>' + Titel + '</title>');
    Zeilen.Add(Format('<style>body{font-family:%s;font-size:%dpt;margin:2rem}',
      [CSSSchriftname(ASchriftname), ASchriftgroesse]) +
      'table{border-collapse:collapse}th,td{padding:.35em 1em;' +
      'border-bottom:1px solid #bbb;text-align:left}' +
      '.festtag{font-weight:bold}</style></head><body>');
    Zeilen.Add('<h1>' + Titel + '</h1>');
    Zeilen.Add('<table><thead><tr><th scope="col">Sonntag</th>' +
      '<th scope="col">Datum</th></tr></thead><tbody>');
    for I := Low(Sonntage) to High(Sonntage) do
    begin
      if (Sonntage[I].Name = 'Ostern') or (Sonntage[I].Name = 'Pfingsten') then
        Zeilenanfang := '<tr class="festtag">'
      else
        Zeilenanfang := '<tr>';
      { The names are fixed literals from the ViewModel, not user input. }
      Zeilen.Add(Zeilenanfang + '<td>' + Sonntage[I].Name + '</td><td><time datetime="' +
        FormatDateTime('yyyy"-"mm"-"dd', Sonntage[I].Datum) + '">' +
        FormatDateTime('dd"."mm"."yyyy', Sonntage[I].Datum) + '</time></td></tr>');
    end;
    Zeilen.Add('</tbody></table></body></html>');
    Zeilen.SaveToFile(ADateiname);
  finally
    Zeilen.Free;
  end;
end;

end.
