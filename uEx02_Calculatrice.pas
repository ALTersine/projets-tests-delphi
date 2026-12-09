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
    //procedure ButtonVirguleClick(Sender: TObject);
    procedure ButtonCorrigerClick(Sender: TObject);
    procedure ButtonEgalClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FValeur1Set, FValeur1Done, FValeur2Set: Boolean;
    FValeur1, FValeur2: Float64;
    FTypeOperation : Char;
    procedure resultShown(ToShow: Float64);
    procedure processingRightValeurAndDisplayIt(NumberToGive: Float64);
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

//Affectation et afichage de Valeur1 ou Valeur2
procedure TfrmEx02_Calculatrice.processingRightValeurAndDisplayIt(NumberToGive: Float64);
begin
  if (FValeur2Set=false) and (FValeur1Done=false) then FValeur1:=NumberToGive
  else FValeur2:=NumberToGive;

  resultShown(NumberToGive);

end;

//Clique sur une des valeurs numériques
procedure TfrmEx02_Calculatrice.ButtonUnClick(Sender: TObject);
var
stringAdded: String;

begin

  if FValeur1Set=false then
  begin
    //Initialise le premier chiffre de Valeur1 et défaut son statut de défaut
    processingRightValeurAndDisplayIt(StrToFloat((Sender as TButton).Caption));
    FValeur1Set:=true;
  end else if FValeur1Done=false then
  begin
    //Incrémente la saisie de la Valeur1
    stringAdded:= FloatToStr(FValeur1)+(Sender as TButton).Caption;
    processingRightValeurAndDisplayIt(StrToFloat(stringAdded));
  end else if FValeur2Set=false then
  begin
    //Première étape de Valeur2 avec le retrait du statut par défaut
    processingRightValeurAndDisplayIt(StrToFloat((Sender as TButton).Caption));
    FValeur2Set:=true;
  end else
  begin
    //Incrémente la saisie de la Valeur2
    stringAdded:= FloatToStr(FValeur2)+(Sender as TButton).Caption;
    processingRightValeurAndDisplayIt(StrToFloat(stringAdded));
  end;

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
AffichageInit: String;

begin
  if (FValeur2Set=false) and (FValeur1Done=false) then AffichageInit:=FloatToStr(FValeur1)
  else AffichageInit:=FloatToStr(FValeur2) ;

  if Length(AffichageInit)=1 then AffichageInit:='0'
  else AffichageInit:=LeftStr(AffichageInit,Length(AffichageInit)-1);

  processingRightValeurAndDisplayIt(StrToFloat(AffichageInit));
end;

////Rajoute une décimale
//procedure TfrmEx02_Calculatrice.ButtonVirguleClick(Sender: TObject);
//
//var
//ValeurInit: Float64;
//
//begin
//if FValeur1Done=false then ValeurInit:=FValeur1
//else ValeurInit:=FValeur2;
//
//if Pos(',',FloatToStr(ValeurInit),1)=1 then Exit;
//
//ValeurInit:=ValeurInit+0.0;
//processingRightValeurAndDisplayIt(ValeurInit);
//
//end;

//Procédure pour choisir la formule du calcul (+, -...)
procedure TfrmEx02_Calculatrice.calculClick(Sender: TObject);
begin
LabelSymboleDuCalculEnCours.Caption:=(Sender as TButton).Caption;

  //Cas d'une valeur1 resté à 0 par défaut
  if FValeur1Set=false then FValeur1Set:=True;

  if FValeur2Set then
  begin
    ButtonEgal.Click;
    if ((Sender as TButton).Caption <> '=') then FTypeOperation:=(Sender as TButton).Caption[1];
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

  if FValeur2Set=false then exit;
  

  case FTypeOperation of
    '/':
      begin
        if FValeur2<>0 then result:=FValeur1/FValeur2
        else
        begin
          MessageDlg('Erreur : Division par zéro détectée', mtError, [mbOK],0);
          Exit;
        end;
      end;
    'x': result:=FValeur1*FValeur2;
    '-': result:=FValeur1-FValeur2;
    '+': result:=FValeur1+FValeur2;
  end;

  FValeur1:=result;
  FValeur2:=0;
  FValeur2Set:=false;

  resultShown(result);

end;

end.
