unit AHW52SourceListForm;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, Controls, Forms, StdCtrls, Buttons, ExtCtrls,
  AHW52SourceListContracts, AHW52SourceListViewModel;

type
  TAHW52SourceListForm = class(TForm)
    btnSuchen: TButton;
    btnSpeichern: TButton;
    chkGenau: TCheckBox;
    lblStatus: TLabel;
    lstQuellen: TListBox;
    sbtFertig: TSpeedButton;
    shpTrennlinie: TShape;
    procedure lstQuellenClick(Sender: TObject);
    procedure sbtFertigClick(Sender: TObject);
  private
    FViewModel: IAHW52SourceListViewModel;
  public
    procedure SetViewModel(const AViewModel: IAHW52SourceListViewModel);
    procedure RefreshSources;
  end;

implementation

uses
  SysUtils;

{$R *.lfm}

procedure TAHW52SourceListForm.SetViewModel(
  const AViewModel: IAHW52SourceListViewModel);
begin
  FViewModel := AViewModel;
  RefreshSources;
end;

procedure TAHW52SourceListForm.RefreshSources;
var
  Items: TAHW52SourceTitles;
  I: Integer;
begin
  lstQuellen.Clear;
  if FViewModel = nil then
  begin
    lblStatus.Caption := 'Keine Quellenliste verfügbar.';
    Exit;
  end;
  try
    FViewModel.Refresh;
    Items := FViewModel.Titles;
    for I := 0 to High(Items) do
      lstQuellen.Items.Add(Items[I]);
    lstQuellen.ItemIndex := lstQuellen.Items.IndexOf(FViewModel.SelectedTitle);
    if Length(Items) = 0 then
      lblStatus.Caption := 'Keine Quellen vorhanden.'
    else
      lblStatus.Caption := '';
  except
    on E: Exception do
    begin
      lstQuellen.Clear;
      lblStatus.Caption := 'Quellen konnten nicht geladen werden: ' + E.Message;
    end;
  end;
end;

procedure TAHW52SourceListForm.lstQuellenClick(Sender: TObject);
begin
  if FViewModel = nil then Exit;
  if lstQuellen.ItemIndex < 0 then
    FViewModel.SelectTitle('')
  else
    FViewModel.SelectTitle(lstQuellen.Items[lstQuellen.ItemIndex]);
end;

procedure TAHW52SourceListForm.sbtFertigClick(Sender: TObject);
begin
  ModalResult := mrCancel;
  Close;
end;

end.
