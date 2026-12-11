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
    FisAReset: Boolean;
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
  FisAReset:=True;
  uCalculatrice.initCalculatrice;
end;

procedure TfrmEx02_Calculatrice.ButtonNumberClick(Sender: TObject);
begin
  if FisAReset then
    begin
      FisAReset:=false;
      EditAffichage.Text:=(Sender as TButton).Caption
    end
  else EditAffichage.Text:= EditAffichage.Text + (Sender as TButton).Caption;
end;

procedure TfrmEx02_Calculatrice.ButtonVirguleClick(Sender: TObject);
begin

  if Pos(',',EditAffichage.Text)>0 then Exit;


  if FisAReset then
    begin
      FisAReset:=false;
      EditAffichage.Text:='0'+(Sender as TButton).Caption
    end
  else EditAffichage.Text:=EditAffichage.Text+(Sender as TButton).Caption;
end;

procedure TfrmEx02_Calculatrice.ButtonCorrigerClick(Sender: TObject);
begin

if EditAffichage.Text='Err' then Exit;


if Length(EditAffichage.Text)=1 then
  begin
    FisAReset:=True;
    EditAffichage.Text:='0';
  end else EditAffichage.Text:=Copy(EditAffichage.Text,1,Length(EditAffichage.Text)-1);
end;

procedure TfrmEx02_Calculatrice.ButtonResetClick(Sender: TObject);
begin
  FisAReset:=true;
  EditAffichage.Text:=uCalculatrice.initCalculatrice;
end;

procedure TfrmEx02_Calculatrice.ButtonOperatorClick(Sender: TObject);
begin
  //Gestion de l'affichage de l'opération, hors égal
  if ((Sender as TButton).Caption)<>'=' then LabelSymboleDuCalculEnCours.Caption:=(Sender as TButton).Caption
  else LabelSymboleDuCalculEnCours.Caption:='';

  //Gesiton du résultat
  EditAffichage.Text:=uCalculatrice.calculate(EditAffichage.Text,(Sender as TButton).Caption,FisAReset);
  FisAReset:=True;
end;

end.
