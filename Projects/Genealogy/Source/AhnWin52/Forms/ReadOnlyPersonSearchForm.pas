unit ReadOnlyPersonSearchForm;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, Forms, StdCtrls, IndexedLookupContract, ReadOnlyPersonSearch;

type
  TReadOnlyPersonSearchForm = class(TForm)
  private
    FPeople: TReadOnlyPersonSearch;
    FProvider: IIndexedLookupProvider;
    FCandidateNumbers: TTable9RecordNumbers;
    FSurname, FGivenNames: TEdit;
    FCandidates: TListBox;
    FDetail: TMemo;
    FStatus: TLabel;
    procedure Search(Sender: TObject);
    procedure ClearSearch(Sender: TObject);
    procedure ShowCandidate(Sender: TObject; User: Boolean);
    procedure ShowPerson(const Person: TSearchPerson);
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetPeople(const People: TSearchPeople);
  end;

implementation

uses
  SysUtils, Controls, ExtCtrls, PersonSearchLookupRequest;

constructor TReadOnlyPersonSearchForm.Create(AOwner: TComponent);
var
  Panel: TPanel;
  LabelControl: TLabel;
  Button: TButton;
begin
  inherited CreateNew(AOwner);
  Caption := 'AHNENWIN 5.2 – Personensuche (Nur-Lese-Vorschau)';
  Position := poScreenCenter;
  ClientWidth := 760;
  ClientHeight := 510;
  Constraints.MinWidth := 700;
  Constraints.MinHeight := 360;

  Panel := TPanel.Create(Self);
  Panel.Parent := Self;
  Panel.Align := alTop;
  Panel.Height := 92;
  Panel.BevelOuter := bvNone;

  FSurname := TEdit.Create(Self);
  FSurname.Name := 'edtSurname';
  FSurname.Parent := Panel;
  FSurname.SetBounds(12, 32, 245, 25);
  FGivenNames := TEdit.Create(Self);
  FGivenNames.Name := 'edtGivenNames';
  FGivenNames.Parent := Panel;
  FGivenNames.SetBounds(269, 32, 200, 25);
  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Panel;
  LabelControl.Caption := '&Nachname oder Personen-Nr.';
  LabelControl.FocusControl := FSurname;
  LabelControl.SetBounds(12, 12, 245, 18);
  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Panel;
  LabelControl.Caption := '&Vornamen (exakt)';
  LabelControl.FocusControl := FGivenNames;
  LabelControl.SetBounds(269, 12, 200, 18);

  Button := TButton.Create(Self);
  Button.Name := 'btnSearch';
  Button.Parent := Panel;
  Button.SetBounds(481, 30, 90, 28);
  Button.Caption := '&Suchen';
  Button.Default := True;
  Button.OnClick := @Search;
  Button := TButton.Create(Self);
  Button.Name := 'btnReset';
  Button.Parent := Panel;
  Button.SetBounds(581, 30, 100, 28);
  Button.Caption := 'Z&urücksetzen';
  Button.OnClick := @ClearSearch;

  FStatus := TLabel.Create(Self);
  FStatus.Name := 'lblStatus';
  FStatus.Parent := Panel;
  FStatus.SetBounds(12, 66, 660, 18);
  FDetail := TMemo.Create(Self);
  FDetail.Name := 'memDetail';
  FDetail.Parent := Self;
  FDetail.Align := alBottom;
  FDetail.ReadOnly := True;
  FDetail.ScrollBars := ssAutoVertical;
  FDetail.WordWrap := True;
  FDetail.BorderSpacing.Around := 12;
  FDetail.Height := 174;
  FCandidates := TListBox.Create(Self);
  FCandidates.Name := 'lstCandidates';
  FCandidates.Parent := Self;
  FCandidates.Align := alClient;
  FCandidates.BorderSpacing.Around := 12;
  FCandidates.OnSelectionChange := @ShowCandidate;
  ActiveControl := FSurname;
end;

procedure TReadOnlyPersonSearchForm.SetPeople(const People: TSearchPeople);
var
  NewPeople: TReadOnlyPersonSearch;
begin
  NewPeople := TReadOnlyPersonSearch.Create(People);
  FProvider := NewPeople;
  FPeople := NewPeople;
  ClearSearch(nil);
end;

procedure TReadOnlyPersonSearchForm.ClearSearch(Sender: TObject);
begin
  FSurname.Clear;
  FGivenNames.Clear;
  FCandidateNumbers := nil;
  FCandidates.Clear;
  FDetail.Clear;
  FStatus.Caption := 'Suche nach Personen-Nr. oder nach exaktem Namen.';
  ActiveControl := FSurname;
end;

procedure TReadOnlyPersonSearchForm.Search(Sender: TObject);
var
  Number: LongInt;
  SearchResult: TIndexedLookupResult;
  Person: TSearchPerson;
  Key: string;
begin
  FCandidateNumbers := nil;
  FCandidates.Clear;
  FDetail.Clear;
  FStatus.Caption := '';
  Key := Trim(FSurname.Text);
  if Key = '' then
  begin
    FStatus.Caption := 'Bitte Nachnamen oder Personen-Nr. eingeben.';
    Exit;
  end;
  if not Assigned(FProvider) then Exit;
  try
    if TryStrToInt(Key, Number) then
    begin
      if FPeople.TryGetPerson(Number, Person) then
        SearchResult := CreateIndexedLookupResult([Number])
      else
        SearchResult := CreateIndexedLookupResult([]);
    end
    else
      SearchResult := FindPersonSearchCandidates(FProvider, Key,
        Trim(FGivenNames.Text));
  except
    on E: EReadOnlyPersonSearch do
    begin
      FStatus.Caption := E.Message;
      Exit;
    end;
  end;
  FCandidateNumbers := SearchResult.CandidateRecordNumbers;
  FCandidates.Items.BeginUpdate;
  try
    for Number in FCandidateNumbers do
    begin
      if not FPeople.TryGetPerson(Number, Person) then
        raise EInvalidLookupResult.Create('Unknown person in candidate list.');
      FCandidates.Items.Add(Format('%d – %s, %s (%s)',
        [Number, Person.Surname, Person.GivenNames, Person.BirthYear]));
    end;
  finally
    FCandidates.Items.EndUpdate;
  end;
  case SearchResult.Kind of
    ilrkNotFound: FStatus.Caption := 'Keine Person gefunden.';
    ilrkSingleCandidate:
      begin
        FStatus.Caption := 'Eine Person gefunden.';
        FCandidates.ItemIndex := 0;
        ShowCandidate(nil, False);
      end;
    ilrkCandidateList: FStatus.Caption := 'Mehrere Treffer. Bitte eine Person auswählen.';
  end;
end;

procedure TReadOnlyPersonSearchForm.ShowCandidate(Sender: TObject; User: Boolean);
var
  Index: Integer;
  Person: TSearchPerson;
begin
  FDetail.Clear;
  Index := FCandidates.ItemIndex;
  if (Index >= 0) and (Index < Length(FCandidateNumbers)) and
     FPeople.TryGetPerson(FCandidateNumbers[Index], Person) then
    ShowPerson(Person);
end;

procedure TReadOnlyPersonSearchForm.ShowPerson(const Person: TSearchPerson);
const
  PlaceSeparator: string = ' – ';

  procedure AddValue(const LabelText, Value: string);
  begin
    if Value <> '' then
      FDetail.Lines.Add(LabelText + ': ' + Value);
  end;

  procedure AddEvent(const LabelText, Year, Month, Day, Place: string);
  var
    DateText: string;
  begin
    DateText := '';
    if (Year <> '') or (Month <> '') or (Day <> '') then
    begin
      if (Year <> '') and (Month = '') and (Day = '') then
        DateText := Year
      else
        DateText := Format('%s / %s / %s (J/M/T)', [Year, Month, Day]);
    end;
    if Place <> '' then
    begin
      if DateText <> '' then DateText := DateText + PlaceSeparator;
      DateText := DateText + Place;
    end;
    AddValue(LabelText, DateText);
  end;

  procedure AddParent(const LabelText: string; Number: LongInt;
    FieldUnavailable: Boolean);
  var
    Parent: TSearchPerson;
    NameText: string;
  begin
    if FieldUnavailable then
      AddValue(LabelText, 'Feld nicht vorhanden')
    else if Number = 0 then
      AddValue(LabelText, 'nicht eingetragen')
    else if Number < 0 then
      AddValue(LabelText, Format('ungültige Personen-Nr. (%d)', [Number]))
    else if Number = Person.Number then
      AddValue(LabelText, Format('ungültiger Selbstverweis (Nr. %d)', [Number]))
    else if not FPeople.TryGetPerson(Number, Parent) then
      AddValue(LabelText, Format('Person nicht gefunden (Nr. %d)', [Number]))
    else
    begin
      NameText := Trim(Parent.Surname + ' ' + Parent.GivenNames);
      if NameText = '' then NameText := '(ohne Namen)';
      AddValue(LabelText, Format('%s (Nr. %d)', [NameText, Number]));
    end;
  end;

begin
  FDetail.Lines.BeginUpdate;
  try
    FDetail.Lines.Add(Format('Nr. %d – %s, %s',
      [Person.Number, Person.Surname, Person.GivenNames]));
    AddEvent('Geburt', Person.BirthYear, Person.BirthMonth, Person.BirthDay,
      Person.BirthPlace);
    AddEvent('Taufe', Person.BaptismYear, Person.BaptismMonth, Person.BaptismDay,
      Person.BaptismPlace);
    AddValue('Beruf', Person.Occupation);
    AddValue('Lebensort', Person.Residence);
    AddEvent('Tod', Person.DeathYear, Person.DeathMonth, Person.DeathDay,
      Person.DeathPlace);
    AddEvent('Bestattung', Person.BurialYear, Person.BurialMonth, Person.BurialDay,
      Person.BurialPlace);
    AddParent('Vater', Person.FatherNumber, Person.FatherFieldUnavailable);
    AddParent('Mutter', Person.MotherNumber, Person.MotherFieldUnavailable);
  finally
    FDetail.Lines.EndUpdate;
  end;
  FDetail.SelStart := 0;
end;

end.
