module STLC.Evaluator (evaluate, Value(..), showType) where

import qualified Data.Map as M
import Eval (T(..), Type(..), checkType, inferType)

type Env = M.Map String Value

data Value = Boolean Bool | Closure Env String T

-- The tutorial gives conditionals only a checking rule. At the top level a
-- bare conditional has an expected type of Bool. An annotation overrides it.
evaluate :: T -> Either String (Value, Type)
evaluate t = do
  ty <- case typeOf t of
    Just a -> Right a
    Nothing -> Left ("Type error. " ++ typeError t)
  value <- eval M.empty t
  pure (value, ty)
  where
    typeOf cond@(IfElse _ _ _) = checkType M.empty cond TBool
    typeOf other = inferType M.empty other

-- The checker returns Maybe. On failure, use the outer form to explain
-- which rule failed without changing the tutorial's typing judgements.
typeError :: T -> String
typeError (Var x) = "Unbound variable " ++ show x ++ "."
typeError (Abstraction _ _) = "A lambda needs an expected type. Try (\\x. x : Bool -> Bool)."
typeError (TypeAnnotation _ ty) = "The expression does not check against " ++ showType ty ++ "."
typeError (Application f _) = case inferType M.empty f of
  Just TBool -> "Cannot apply a boolean as a function."
  Just (TApp a _) -> "The argument must have type " ++ showType a ++ "."
  Nothing -> typeError f
typeError (IfElse _ _ _) = "Check the boolean condition and both branches. Annotate a function-valued conditional."
typeError _ = "Cannot determine the expression's type."

showType :: Type -> String
showType TBool = "Bool"
showType (TApp a b) = domain ++ " -> " ++ showType b
  where
    domain = case a of
      TBool -> showType a
      TApp {} -> "(" ++ showType a ++ ")"

eval :: Env -> T -> Either String Value
eval env (Var x) = maybe (Left ("Unbound variable " ++ x)) Right (M.lookup x env)
eval _ TTrue = Right (Boolean True)
eval _ TFalse = Right (Boolean False)
eval env (TypeAnnotation t _) = eval env t
eval env (Abstraction (Var x) body) = Right (Closure env x body)
eval _ (Abstraction _ _) = Left "Expected a variable as the lambda parameter."
eval env (Application f arg) = do
  fun <- eval env f
  case fun of
    Closure captured x body -> do
      value <- eval env arg
      eval (M.insert x value captured) body
    Boolean _ -> Left "Cannot apply a boolean."
eval env (IfElse guard yes no) = do
  condition <- eval env guard
  case condition of
    Boolean b -> eval env (if b then yes else no)
    Closure {} -> Left "Expected a boolean condition."
