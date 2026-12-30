module Main where

import Control.Monad (unless)
import Data.List (isInfixOf)
import Eval (T(..), Type(..))
import STLC.Evaluator (Value(..), evaluate, showType)
import STLC.Parser (parseTerm)
import System.Exit (die)
import Text.Trifecta (Result(..), _errDoc)

parse :: String -> IO T
parse source = case parseTerm source of
  Failure err -> die (show (_errDoc err))
  Success t -> pure t

expectParse :: String -> T -> IO ()
expectParse source expected = do
  actual <- parse source
  unless (actual == expected) (die (source ++ " parsed as " ++ show actual))

expectSyntaxError :: String -> String -> IO ()
expectSyntaxError source message = case parseTerm source of
  Success _ -> die ("Accepted invalid syntax: " ++ source)
  Failure err -> do
    let doc = show (_errDoc err)
    unless (message `isInfixOf` doc && '^' `elem` doc) (die doc)

expectBool :: String -> Bool -> IO ()
expectBool source expected = do
  t <- parse source
  case evaluate t of
    Right (Boolean actual, TBool) | actual == expected -> pure ()
    Left err -> die (source ++ " failed: " ++ err)
    _ -> die ("Wrong value or type for " ++ source)

expectTypeError :: String -> IO ()
expectTypeError source = do
  t <- parse source
  case evaluate t of
    Left _ -> pure ()
    Right _ -> die ("Accepted ill-typed input: " ++ source)

main :: IO ()
main = do
  let fun = TApp TBool TBool
  expectParse "f true false" (Application (Application (Var "f") TTrue) TFalse)
  expectParse "x : Bool -> Bool -> Bool" (TypeAnnotation (Var "x") (TApp TBool fun))
  expectParse "ifx then1" (Application (Var "ifx") (Var "then1"))
  expectParse "λx. x : Bool → Bool" (TypeAnnotation (Abstraction (Var "x") (Var "x")) fun)
  expectSyntaxError "true @" "end of input"
  expectSyntaxError "if true then\n  else false" "2:3"
  expectSyntaxError "if true then false" "else"
  expectSyntaxError "\\true. true" "parameter name"
  expectSyntaxError "false : Bool ->" "type"

  expectBool "  if false then true else false\n" False
  expectBool "(λx. if x then false else true : Bool → Bool) true" False
  expectBool "(\\f. f true : (Bool -> Bool) -> Bool) (\\x -> x)" True
  expectBool "((\\x. \\x. x) : Bool -> Bool -> Bool) true false" False
  -- The function captures the outer x even when the caller shadows it.
  expectBool ("(\\x. (\\f. (\\x. f true : Bool -> Bool) false : (Bool -> Bool) -> Bool)"
              ++ " (\\z. x) : Bool -> Bool) true") True
  expectBool "(if false then (\\x. false) else (\\x. x) : Bool -> Bool) true" True
  t <- parse "(\\f. f : (Bool -> Bool) -> Bool -> Bool)"
  case evaluate t of
    Right (Closure {}, ty) | showType ty == "(Bool -> Bool) -> Bool -> Bool" -> pure ()
    _ -> die "Incorrect function value or type"

  mapM_ expectTypeError
    [ "missing", "true false", "true : Bool -> Bool", "(\\x. x) true"
    , "(\\x. x : Bool -> Bool) (\\y. y)", "if true then true else missing"
    ]
  putStrLn "STLC tests passed."
