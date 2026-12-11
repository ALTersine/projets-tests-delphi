unit uCalculatrice;

interface
function initCalculatrice():String;
function calculate(choosenNumber: String; choosenOperator: String; isAnOperatorChange: Boolean):String;

implementation

uses
  System.Math, SysUtils, Dialogs;

var
Avalue1, Avalue2: Double;
AtypeOperation: Char;

function initCalculatrice():string;
begin
  Avalue1:=NaN;
  Avalue2:=NaN;
  AtypeOperation:=' ';

  Result:='0';
end;

function calculate(choosenNumber: String; choosenOperator: String; isAnOperatorChange: Boolean):String;
begin
  if choosenNumber='Err' then
    begin
      Result:=initCalculatrice;
      Exit;
    end;

    if isAnOperatorChange then
      begin
        AtypeOperation:=choosenOperator[1];
        Result:=choosenNumber;
        Exit;
      end;
  
  if (IsNan(Avalue1)) or (AtypeOperation=' ') then
    begin
      //Cas de la première saisie pour le calcul
      Avalue1:=strtoFloat(choosenNumber);
      if choosenOperator<>'=' then AtypeOperation:=choosenOperator[1];
      Result:=choosenNumber;
      Exit;
    end else
    begin
      //Faire le premier calcul
      var
      total:Double:=Nan;

      Avalue2:=StrToFloat(choosenNumber);

      case AtypeOperation of
      '/': if Avalue2<>0 then total:=Avalue1/Avalue2;
      'x': total:=Avalue1*Avalue2;
      '-': total:=Avalue1-Avalue2;
      '+': total:=Avalue1+Avalue2;
      end;

      //Charger la prochaine opération
      Avalue1:=total;
      if choosenOperator<>'=' then AtypeOperation:=choosenOperator[1]
      else AtypeOperation:=' ';

      //Envoi du résultat ou de la mention d'erreur
      if IsNan(total) then Result:='Err'
      else Result:=FloatToStr(total);

  end;
end;



end.
