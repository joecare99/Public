unit AHNEheEntwurfVM;

interface

uses
  SysUtils, DB, DBClient, AHNEheDaten;

type
  TEheEntwurfViewModel = class
  private
    FDataset: TClientDataSet;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Leeren;
    procedure SchreibeFeld(const AFeldname, AWert: string);
    procedure SetzeWerte(const AWerte: TEheSpiegelwerte);
    procedure LeseWerte(out AWerte: TEheSpiegelwerte);
    property Dataset: TClientDataSet read FDataset;
  end;

implementation

constructor TEheEntwurfViewModel.Create;
begin
  inherited Create;
  FDataset := TClientDataSet.Create(nil);
  FDataset.FieldDefs.Add('Verbind', ftString, 40);
  FDataset.FieldDefs.Add('Htag', ftString, 2);
  FDataset.FieldDefs.Add('Hmonat', ftString, 2);
  FDataset.FieldDefs.Add('Hjahr', ftString, 4);
  FDataset.FieldDefs.Add('Hort', ftString, 40);
  FDataset.FieldDefs.Add('Trauz', ftString, 120);
  FDataset.FieldDefs.Add('Satag', ftString, 2);
  FDataset.FieldDefs.Add('Samonat', ftString, 2);
  FDataset.FieldDefs.Add('Sajahr', ftString, 4);
  FDataset.FieldDefs.Add('Saort', ftString, 40);
  FDataset.FieldDefs.Add('Satrauz', ftString, 120);
  FDataset.FieldDefs.Add('Schtag', ftString, 2);
  FDataset.FieldDefs.Add('Schmonat', ftString, 2);
  FDataset.FieldDefs.Add('Schjahr', ftString, 4);
  FDataset.FieldDefs.Add('Schort', ftString, 40);
  FDataset.CreateDataSet;
  FDataset.Append;
end;

destructor TEheEntwurfViewModel.Destroy;
begin
  FDataset.Free;
  inherited Destroy;
end;

procedure TEheEntwurfViewModel.Leeren;
begin
  if not FDataset.Active then
    raise EDatabaseError.Create(
      'Die Ehe-Entwurfsdaten sind nicht verfuegbar.');
  if FDataset.State in [dsEdit, dsInsert] then FDataset.Cancel;
  FDataset.EmptyDataSet;
  FDataset.Append;
end;

procedure TEheEntwurfViewModel.SchreibeFeld(const AFeldname, AWert: string);
begin
  if not FDataset.Active or FDataset.IsEmpty then
    raise EDatabaseError.Create(
      'Die Ehe-Entwurfsdaten sind nicht verfuegbar.');
  if FDataset.State = dsBrowse then
    FDataset.Edit
  else if not (FDataset.State in [dsEdit, dsInsert]) then
    raise EDatabaseError.Create(
      'Die Ehe-Entwurfsdaten koennen gerade nicht geaendert werden.');
  FDataset.FieldByName(AFeldname).AsString := AWert;
end;

procedure TEheEntwurfViewModel.SetzeWerte(const AWerte: TEheSpiegelwerte);
begin
  SchreibeFeld('Verbind', AWerte.Verbindung);
  SchreibeFeld('Htag', AWerte.HTag);
  SchreibeFeld('Hmonat', AWerte.HMonat);
  SchreibeFeld('Hjahr', AWerte.HJahr);
  SchreibeFeld('Hort', AWerte.HOrt);
  SchreibeFeld('Trauz', AWerte.HTrauzeugen);
  SchreibeFeld('Satag', AWerte.SaTag);
  SchreibeFeld('Samonat', AWerte.SaMonat);
  SchreibeFeld('Sajahr', AWerte.SaJahr);
  SchreibeFeld('Saort', AWerte.SaOrt);
  SchreibeFeld('Satrauz', AWerte.SaTrauzeugen);
  SchreibeFeld('Schtag', AWerte.SchTag);
  SchreibeFeld('Schmonat', AWerte.SchMonat);
  SchreibeFeld('Schjahr', AWerte.SchJahr);
  SchreibeFeld('Schort', AWerte.SchOrt);
end;

procedure TEheEntwurfViewModel.LeseWerte(out AWerte: TEheSpiegelwerte);
begin
  if not FDataset.Active or FDataset.IsEmpty then
    raise EDatabaseError.Create(
      'Die Ehe-Entwurfsdaten sind nicht verfuegbar.');
  AWerte.Verbindung := FDataset.FieldByName('Verbind').AsString;
  AWerte.HTag := FDataset.FieldByName('Htag').AsString;
  AWerte.HMonat := FDataset.FieldByName('Hmonat').AsString;
  AWerte.HJahr := FDataset.FieldByName('Hjahr').AsString;
  AWerte.HOrt := FDataset.FieldByName('Hort').AsString;
  AWerte.HTrauzeugen := FDataset.FieldByName('Trauz').AsString;
  AWerte.SaTag := FDataset.FieldByName('Satag').AsString;
  AWerte.SaMonat := FDataset.FieldByName('Samonat').AsString;
  AWerte.SaJahr := FDataset.FieldByName('Sajahr').AsString;
  AWerte.SaOrt := FDataset.FieldByName('Saort').AsString;
  AWerte.SaTrauzeugen := FDataset.FieldByName('Satrauz').AsString;
  AWerte.SchTag := FDataset.FieldByName('Schtag').AsString;
  AWerte.SchMonat := FDataset.FieldByName('Schmonat').AsString;
  AWerte.SchJahr := FDataset.FieldByName('Schjahr').AsString;
  AWerte.SchOrt := FDataset.FieldByName('Schort').AsString;
end;

end.
