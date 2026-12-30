module Main where

import STLC.Evaluator (Value(..), evaluate, showType)
import STLC.Parser (parseTerm)
import System.Environment (getArgs)
import System.Exit (die, exitFailure)
import System.IO (hPrint, stderr)
import Text.Trifecta (Result(..), _errDoc)

main :: IO ()
main = do
  args <- getArgs
  case args of
    [] -> getContents >>= run
    ["--help"] -> putStrLn "Usage: tinfer [EXPRESSION]\nWith no arguments, read one expression from stdin."
    _ -> run (unwords args)

run :: String -> IO ()
run source = case parseTerm source of
  Failure err -> hPrint stderr (_errDoc err) >> exitFailure
  Success term -> case evaluate term of
    Left message -> die message
    Right (value, ty) -> putStrLn (showValue value ++ " : " ++ showType ty)

showValue :: Value -> String
showValue (Boolean True) = "true"
showValue (Boolean False) = "false"
showValue Closure {} = "<function>"
