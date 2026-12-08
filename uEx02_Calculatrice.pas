unit uEx02_Calculatrice;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, System.StrUtils;

type
  TfrmEx02_Calculatrice = class(TForm)
    LabelH1Calculatrice: TLabel;
    PanelHeader: TPanel;
    PanelBody: TPanel;
    PanelFooter: TPanel;
    EditAffichage: TEdit;
    PanelSeparateurHeader: TPanel;
    PanelSeparateurFooter: TPanel;
    ButtonEgal: TButton;
    ButtonDeux: TButton;
    ButtonUn: TButton;
    ButtonTrois: TButton;
    ButtonSix: TButton;
    ButtonCinq: TButton;
    ButtonQuatre: TButton;
    ButtonNeuf: TButton;
    ButtonHuit: TButton;
    ButtonSept: TButton;
    ButtonReset: TButton;
    ButtonZero: TButton;
    ButtonVirgule: TButton;
    ButtonCorriger: TButton;
    ButtonMultiplier: TButton;
    ButtonSoustraire: TButton;
    ButtonAdditionner: TButton;
    ButtonDiviser: TButton;
    LabelSymboleDuCalculEnCours: TLabel;
    PanelNombres: TPanel;
    procedure ButtonUnClick(Sender: TObject);
    procedure calculClick(Sender: TObject);
    procedure ButtonResetClick(Sender: TObject);
    procedure ButtonVirguleClick(Sender: TObject);
    procedure ButtonCorrigerClick(Sender: TObject);
    procedure ButtonEgalClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FValeur1Set, FValeur1Done, FValeur2Set: Boolean;
    FValeur1, FValeur2: Float64;
    FTypeOperation : Char;
    procedure resultShown(ToShow: Float64);
    { Déclarations privées }
  public
    { Déclarations publiques }
  end;

var
  frmEx02_Calculatrice: TfrmEx02_Calculatrice;

implementation

{$R *.dfm}



procedure TfrmEx02_Calculatrice.FormCreate(Sender: TObject);
begin
  FormatSettings.DecimalSeparator := ',';
end;

//Affichage fait dans l'espace dédié de la calculette
procedure TfrmEx02_Calculatrice.resultShown(ToShow: Float64);
begin
  EditAffichage.Text:=Format('%.3f',[ToShow]);
end;

//Clique sur une des valeurs numériques
procedure TfrmEx02_Calculatrice.ButtonUnClick(Sender: TObject);
begin
var
result: Float64;

  if FValeur1Set=false then
  begin
    FValeur1:=StrToFloat((Sender as TButton).Caption);
    FValeur1Set:=true;
    result:=FValeur1
  end else if FValeur1Done=false then
  begin
    FValeur1:= FValeur1 + StrToFloat((Sender as TButton).Caption);
    result:=FValeur1
  end else if FValeur2Set=false then
  begin
    FValeur2:=StrToFloat((Sender as TButton).Caption);
    FValeur2Set:=true;
    result:=FValeur2
  end else
  begin
    FValeur2:= FValeur2 + StrToFloat((Sender as TButton).Caption);
    result:=FValeur2
  end;

resultShown(result);

end;

//Clique sur C
procedure TfrmEx02_Calculatrice.ButtonResetClick(Sender: TObject);
begin
  FValeur1:=0;
  FValeur1Set:=false;
  FValeur1Done:=false;
  FValeur2:=0;
  FValeur2Set:=false;
  FTypeOperation:='=';
  LabelSymboleDuCalculEnCours.Caption:='';
  EditAffichage.Text:='0';
end;

//Clique sur la flèche de correction
procedure TfrmEx02_Calculatrice.ButtonCorrigerClick(Sender: TObject);

var
AffichageLength: Integer;

begin
  AffichageLength:=Length(EditAffichage.Text);

  if EditAffichage.Text='0' then
  begin
      FTypeOperation:='=';
      LabelSymboleDuCalculEnCours.Caption:='';
  end else
  begin
    EditAffichage.Text:=LeftStr(EditAffichage.Text,AffichageLength-1);
    if AffichageLength=1 then EditAffichage.Text:='0';
  end;

end;

//Rajoute une décimale
procedure TfrmEx02_Calculatrice.ButtonVirguleClick(Sender: TObject);
begin
  if Pos(',',EditAffichage.Text,1)=0 then
  begin
    if FValeur2Set=False then
      begin
        FValeur1:=FValeur1+0.;
        FValeur1Set:=true;
        resultShown(FValeur1)
      end else
      begin
        FValeur2:=FValeur2+0.;
        FValeur2Set:=true;
        resultShown(FValeur2)
      end;
  end;
end;

//Procédure pour choisir la formule du calcul (+, -...)
procedure TfrmEx02_Calculatrice.calculClick(Sender: TObject);
begin
LabelSymboleDuCalculEnCours.Caption:=(Sender as TButton).Caption;

  //Cas d'une valeur1 resté à 0 par défaut
  if FValeur1Set=false then FValeur1Set:=True;

  if FValeur2Set then
  begin
    if ((Sender as TButton).Caption <> '=') then FTypeOperation:=(Sender as TButton).Caption[1];
    ButtonEgal.Click;
  end else
  begin
    FTypeOperation:=(Sender as TButton).Caption[1];
    FValeur1Done:=true;
  end;

end;

//Procédure pour calculer
procedure TfrmEx02_Calculatrice.ButtonEgalClick(Sender: TObject);
begin
  var
  result: Float64;

  case FTypeOperation of
    '/':
      begin
        if FValeur2<>0 then result:=FValeur1/FValeur2
        else
          MessageDlg('Erreur : Division par zéro détectée', mtError, [mbOK],0);
          Exit;
      end;
    'x': result:=FValeur1*FValeur2;
    '-': result:=FValeur1-FValeur2;
    '+': result:=FValeur1+FValeur2;
  end;

  FValeur1:=result;
  FValeur2:=0;
  FValeur2Set:=false;
  FTypeOperation:='=';

  resultShown(result);

end;

end.
