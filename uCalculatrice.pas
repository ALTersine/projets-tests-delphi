unit uCalculatrice;

interface

type
  TOperator = (opNone, opDivide, opMultiply, opSubtract, opAdd);
  TCalculatorState = (cstStart, cstFirstNumber, cstStartSecondNumber, cstSecondNumber, cstError);

function InitCalculatrice: string;
function OperatorPressed(AOperator: TOperator): string;
function NumberPressed(ANumber: string): string;
function CorrectDisplay: string;
function UseDecimal: string;

implementation

uses
  System.SysUtils, System.Math;

type
  TCalculatorError = (ceNone, ceDivisionByZero, ceOverflow, ceInvalidNumber);

const
  ZeroDisplay = '0';
  MaxInputLength = 15;
  // Tableau indexé par l'énumération : un message par erreur, plus de liste qui grossit
  ErrorMessages: array[TCalculatorError] of string =
    ('', 'Err: Division par 0', 'Err: Dépassement', 'Err: Nombre invalide');

// NB : ces variables d'unité deviendront des champs F... quand on passera en classe.
var
  CalcFormat: TFormatSettings;   // format propre à la calculatrice, indépendant de Windows
  Value1, Value2: Double;
  Display: string;
  TypeOperation: TOperator;
  CurrentCalculatorState: TCalculatorState;
  CurrentError: TCalculatorError;

// Convertit l'affichage en nombre. "5," (virgule finale) est accepté : on retire la virgule.
function TryParseDisplay(out AValue: Double): Boolean;
var
  S: string;
begin
  S := Display;
  if (S <> '') and (S[Length(S)] = CalcFormat.DecimalSeparator) then
    Delete(S, Length(S), 1);
  Result := TryStrToFloat(S, AValue, CalcFormat);
end;

procedure EnterError(AError: TCalculatorError);
begin
  CurrentError := AError;
  CurrentCalculatorState := cstError;
  Value1 := NaN;
  Value2 := NaN;
  TypeOperation := opNone;
  Display := ZeroDisplay;
end;

procedure RemoveLastChar;
begin
  if Length(Display) <= 1 then Display := ZeroDisplay
  else Delete(Display, Length(Display), 1);
end;

// L'affichage devient le 1er nombre, on attend le 2e
procedure StartOperation(AOperator: TOperator);
begin
  if not TryParseDisplay(Value1) then
  begin
    EnterError(ceInvalidNumber);
    Exit;
  end;
  TypeOperation := AOperator;
  CurrentCalculatorState := cstStartSecondNumber;
end;

function InitCalculatrice: string;
begin
  Value1 := NaN;
  Value2 := NaN;
  TypeOperation := opNone;
  CurrentCalculatorState := cstStart;
  CurrentError := ceNone;
  Display := ZeroDisplay;

  Result := Display;
end;

// ANextOperator = opNone quand on vient de "=" ; sinon l'opérateur qui enchaîne le calcul
procedure Calculate(ANextOperator: TOperator);
var
  Total: Double;
begin
  Total := NaN;

  case TypeOperation of
    opDivide:
      if Value2 = 0 then
      begin
        EnterError(ceDivisionByZero);
        Exit;
      end
      else Total := Value1 / Value2;
    opMultiply: Total := Value1 * Value2;
    opSubtract: Total := Value1 - Value2;
    opAdd: Total := Value1 + Value2;
  end;

  // Résultat impossible à représenter (trop grand)
  if IsNan(Total) or IsInfinite(Total) then
  begin
    EnterError(ceOverflow);
    Exit;
  end;

  Display := FloatToStr(Total, CalcFormat);
  Value2 := NaN;

  if ANextOperator = opNone then
  begin
    // "=" : le résultat reste affiché ; un chiffre tapé ensuite démarre un NOUVEAU calcul,
    // un opérateur tapé ensuite réutilise le résultat (relu depuis l'affichage).
    TypeOperation := opNone;
    Value1 := NaN;
    CurrentCalculatorState := cstStart;
  end
  else begin
    TypeOperation := ANextOperator;
    Value1 := Total;
    CurrentCalculatorState := cstStartSecondNumber;
  end;
end;

function NumberPressed(ANumber: string): string;
begin
  case CurrentCalculatorState of
    cstStart, cstError:
      begin
        Display := ANumber;
        CurrentCalculatorState := cstFirstNumber;
      end;
    cstStartSecondNumber:
      begin
        Display := ANumber;
        CurrentCalculatorState := cstSecondNumber;
      end;
    cstFirstNumber, cstSecondNumber:
      // Pas de zéro de tête ("05"), et longueur limitée pour rester convertible en nombre
      if Display = ZeroDisplay then Display := ANumber
      else if Length(Display) < MaxInputLength then Display := Display + ANumber;
  end;

  Result := Display;
end;

function CorrectDisplay: string;
begin
  case CurrentCalculatorState of
    cstStart, cstError:
      InitCalculatrice;
    cstFirstNumber:
      begin
        RemoveLastChar;
        if Display = ZeroDisplay then CurrentCalculatorState := cstStart;
      end;
    cstStartSecondNumber:
      ; // rien : l'affichage montre le 1er nombre / un résultat, pas une saisie en cours
    cstSecondNumber:
      RemoveLastChar; // même arrivé à "0", on reste en saisie : ce qu'on voit est ce qui sera utilisé
  end;

  Result := Display;
end;

function UseDecimal: string;
begin
  case CurrentCalculatorState of
    cstStart, cstError:
      begin
        Display := ZeroDisplay + CalcFormat.DecimalSeparator;
        CurrentCalculatorState := cstFirstNumber;
      end;
    cstStartSecondNumber:
      begin
        Display := ZeroDisplay + CalcFormat.DecimalSeparator;
        CurrentCalculatorState := cstSecondNumber;
      end;
    cstFirstNumber, cstSecondNumber:
      if (Pos(CalcFormat.DecimalSeparator, Display) = 0) and (Length(Display) < MaxInputLength) then
        Display := Display + CalcFormat.DecimalSeparator;
  end;

  Result := Display;
end;

function OperatorPressed(AOperator: TOperator): string;
begin
  case CurrentCalculatorState of
    cstStart:
      // Display contient "0" ou le dernier résultat : on s'en sert comme 1er nombre
      if AOperator <> opNone then StartOperation(AOperator);
    cstFirstNumber:
      if AOperator <> opNone then StartOperation(AOperator)
      else CurrentCalculatorState := cstStart; // "5 =" : le nombre reste affiché
    cstStartSecondNumber:
      // Changement d'opérateur ("5 + -"). "=" ici est ignoré.
      if AOperator <> opNone then TypeOperation := AOperator;
    cstSecondNumber:
      if TryParseDisplay(Value2) then Calculate(AOperator)
      else EnterError(ceInvalidNumber);
    cstError:
      ; // après une erreur, seul un chiffre, une virgule, Corriger ou Reset relance la saisie
  end;

  if CurrentCalculatorState = cstError then Result := ErrorMessages[CurrentError]
  else Result := Display;
end;

initialization
  // Format français fixe : la calculatrice n'a plus besoin de modifier le FormatSettings global
  CalcFormat := TFormatSettings.Create('fr-FR');

end.
