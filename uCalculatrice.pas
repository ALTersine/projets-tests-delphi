unit uCalculatrice;

interface

type
  TOperator= (opNone, opDivide, opMultiply, opSubtract, opAdd);
  TCalculatorState= (cstStart, cstFirstNumber, cstStartSecondNumber, cstSecondNumber, cstError);

function initCalculatrice(): String;
function operatorPressed(AOperator: TOperator): string;
function numberPressed(numberUsed: string): string;
function correctDisplay(): string;
function useDecimal(): string;

implementation

uses
  System.Math, SysUtils;

var
Value1, Value2: Double;
Display: string;
TypeOperation: TOperator;
CurrentCalculatorState: TCalculatorState;
ErrMsg: TArray<string>;

procedure correctingCurrentDisplay();
begin
  if Length(Display)= 1 then Display:= '0'
  else Display:= Copy(Display,1,Length(Display)-1);
end;

procedure affiliateOperator(AGivenOperator: TOperator);
begin
  if AGivenOperator<> opNone then TypeOperation:= AGivenOperator;
end;

function initCalculatrice(): String;
begin
  Value1:= NaN;
  Value2:= NaN;
  TypeOperation:= opNone;
  CurrentCalculatorState:= cstStart;
  ErrMsg:= ['Err'];
  Display:='0';

  Result:= Display;
end;

procedure calculate(triggeredOperator: TOperator);
begin
var
  total: Double:= NaN;

  case TypeOperation of
    opDivide:
      if Value2<>0 then total:= Value1/Value2
      else ErrMsg:=ErrMsg+['Err: Division par 0'];
    opMultiply: total:= Value1*Value2;
    opSubtract: total:= Value1-Value2;
    opAdd: total:= Value1+Value2;
  end;

  //Si le total n'a pu être cacluler, passer en etat Error
  if IsNan(total) then
  begin
    CurrentCalculatorState:= cstError;
    Value2:= NaN;
    TypeOperation:= opNone;
    Exit;
  end;

  //Si on demande une autre opération, enregistrer le résultat comme première valeur ainsi que l'opérateur
  if triggeredOperator<> opNone then
  begin
    TypeOperation:= triggeredOperator;
    Value1:= total;
    Value2:= Nan;
    CurrentCalculatorState:= cstStartSecondNumber;
  end
  //Sinon, on passe le résultat et en revient au statut de départ
  else begin
    triggeredOperator:= triggeredOperator;
    Value1:= NaN;
    Value2:= NaN;
    CurrentCalculatorState:= cstStart;
  end;

  Display:= FloatToStr(total);

end;

function numberPressed(numberUsed: string): string;
begin
  case CurrentCalculatorState of
    cstStart, cstError:
      begin
        Display:= numberUsed;
        CurrentCalculatorState:= cstFirstNumber;
      end;
    cstStartSecondNumber:
      begin
        Display:= numberUsed;
        CurrentCalculatorState:= cstSecondNumber;
      end;
    cstFirstNumber, cstSecondNumber:
      begin
        Display:= Display + numberUsed;
      end;
  end;

  Result:= Display;
end;

function correctDisplay(): string;
begin
  case CurrentCalculatorState of
    cstStart, cstError:
      begin
        Display:= '0';
        CurrentCalculatorState:= cstStart;
      end;
    cstFirstNumber:
      begin
        correctingCurrentDisplay;
        if Display='0' then CurrentCalculatorState:= cstStart;
      end;
    cstStartSecondNumber, cstSecondNumber:
      begin
        correctingCurrentDisplay;
        if Display='0' then CurrentCalculatorState:= cstSecondNumber;
      end;
  end;

  Result:= Display;
end;

function useDecimal(): string;
begin
  case CurrentCalculatorState of
    cstStart, cstError:
      begin
        Display:= '0,';
        CurrentCalculatorState:= cstFirstNumber;
      end;
    cstStartSecondNumber:
      begin
        Display:= '0,';
        CurrentCalculatorState:= cstSecondNumber;
      end;
    cstFirstNumber, cstSecondNumber:
      begin
        if Pos(',', Display) = 0 then Display:= Display +  ',';
      end;
  end;

  Result:= Display;
end;

function operatorPressed(AOperator: TOperator): string;
begin
  case CurrentCalculatorState of
    cstStart, cstError:
      begin
        Value1:= StrToFloat(Display);
        affiliateOperator(AOperator);
        CurrentCalculatorState:= cstFirstNumber;
      end;
    cstFirstNumber:
      begin
        Value1:= StrToFloat(Display);
        affiliateOperator(AOperator);
        CurrentCalculatorState:= cstStartSecondNumber;
      end;
    cstStartSecondNumber:
      begin
        affiliateOperator(AOperator);
      end;
    cstSecondNumber:
      begin
        Value2:= StrToFloat(Display);
        calculate(AOperator);
      end;
  end;

  if CurrentCalculatorState<> cstError then Result:= Display
  else Result:= ErrMsg[High(ErrMsg)];

end;


end.
