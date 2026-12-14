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
    ButtonVirgule: TButton;
    procedure FormCreate(Sender: TObject);
    procedure ButtonNumberClick(Sender: TObject);
    procedure ButtonResetClick(Sender: TObject);
    procedure ButtonCorrigerClick(Sender: TObject);
    procedure ButtonVirguleClick(Sender: TObject);
    procedure ButtonOperatorClick(Sender: TObject);
  private
    { Déclarations privées }
  public
    { Déclarations publiques }
  end;

var
  frmEx02_Calculatrice: TfrmEx02_Calculatrice;

implementation

uses
uCalculatrice;

{$R *.dfm}


procedure TfrmEx02_Calculatrice.FormCreate(Sender: TObject);
begin
  FormatSettings.DecimalSeparator := ',';
  uCalculatrice.initCalculatrice;

  //Attribution des operations aux boutons
  ButtonDiviser.Tag:= ord(opDivide);
  ButtonMultiplier.Tag:= ord(opMultiply);
  ButtonAdditionner.Tag:= ord(opAdd);
  ButtonSoustraire.Tag:= ord(opSubtract);
  ButtonEgal.Tag:= ord(opNone);
end;

procedure TfrmEx02_Calculatrice.ButtonNumberClick(Sender: TObject);
begin
  EditAffichage.Text:= uCalculatrice.numberPressed((Sender as TButton).Caption);
end;

procedure TfrmEx02_Calculatrice.ButtonVirguleClick(Sender: TObject);
begin
  EditAffichage.Text:= uCalculatrice.useDecimal;
end;

procedure TfrmEx02_Calculatrice.ButtonCorrigerClick(Sender: TObject);
begin
  EditAffichage.Text:=uCalculatrice.correctDisplay;
end;

procedure TfrmEx02_Calculatrice.ButtonResetClick(Sender: TObject);
begin
  LabelSymboleDuCalculEnCours.Caption:='';
  EditAffichage.Text:=uCalculatrice.initCalculatrice;
end;

procedure TfrmEx02_Calculatrice.ButtonOperatorClick(Sender: TObject);
begin
  //Gestion de l'affichage de l'opération, hors égal
  if ((Sender as TButton).Caption)<>'=' then LabelSymboleDuCalculEnCours.Caption:=(Sender as TButton).Caption
  else LabelSymboleDuCalculEnCours.Caption:='';

  //Gesiton du résultat
  EditAffichage.Text:=uCalculatrice.operatorPressed(TOperator((Sender as TButton).Tag));
end;

end.
