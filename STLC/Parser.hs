module STLC.Parser (parseTerm) where

import Control.Applicative ((<|>))
import Data.Char (isAlpha, isAlphaNum)
import Eval (T(..), Type(..))
import Text.Trifecta

parseTerm :: String -> Result T
parseTerm = parseString (whiteSpace *> term <* eof) mempty

-- An annotation covers the whole expression, including a lambda or an if.
term :: Parser T
term = do
  t <- expression
  option t (TypeAnnotation t <$> (symbol ":" *> typeExpr))

expression :: Parser T
expression = abstraction <|> conditional <|> application <?> "expression"
  where
    abstraction = do
      _ <- symbol "\\" <|> symbol "λ"
      x <- variable <?> "parameter name"
      _ <- symbol "." <|> arrow
      Abstraction (Var x) <$> expression

    conditional = IfElse
      <$> (keyword "if" *> term)
      <*> (keyword "then" *> term)
      <*> (keyword "else" *> expression)

    application = foldl Application <$> atom <*> many atom
    atom = parens term
       <|> TTrue <$ keyword "true"
       <|> TFalse <$ keyword "false"
       <|> Var <$> variable

typeExpr :: Parser Type
typeExpr = chainr1 base (TApp <$ arrow)
  where
    base = TBool <$ keyword "Bool" <|> parens typeExpr <?> "type (Bool or parenthesised type)"

arrow :: Parser String
arrow = symbol "->" <|> symbol "→"

nameChar :: Parser Char
nameChar = satisfy (\c -> c /= 'λ' && (isAlphaNum c || c == '_' || c == '\''))

keyword :: String -> Parser String
keyword word = token (try (string word <* notFollowedBy nameChar)) <?> show word

variable :: Parser String
variable = token (try name) <?> "variable"
  where
    name = do
      first <- satisfy (\c -> c /= 'λ' && (isAlpha c || c == '_'))
      rest <- many nameChar
      let x = first : rest
      if x `elem` ["if", "then", "else", "true", "false", "Bool"]
        then unexpected ("keyword " ++ show x)
        else pure x
