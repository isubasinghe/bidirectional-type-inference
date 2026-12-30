\section{Higher-Rank Polymorphism}
We can now turn to Dunfield and Krishnaswami's algorithm.
In order for this to be seperate, it is in a new file so that the various pieces can
be viewed individually.

\begin{code}
module DunfieldKrishnaswami where
import qualified Data.Set as S
\end{code}

\subsection{Expressions}
Let's define the expressions in our language.

\begin{code}
newtype TermName = TermName String
  deriving(Show, Eq, Ord)

data Expr = Unit
          | Var TermName
          | Abstraction TermName Expr
          | Application Expr Expr
          | Annotate Expr Type
  deriving(Show, Eq)
\end{code}

\subsection{Types and Monotypes}

\begin{code}
newtype TypeName = TypeName String
  deriving(Show, Eq, Ord)

data Type
  = TUnit
  | TVar TypeName
  | TForall TypeName Type
  | TArrow Type Type
  deriving(Show, Eq)

isMonotype :: Type -> Bool
isMonotype t = False

freeTypeVars :: Type -> S.Set TypeName
freeTypeVars t = undefined

substitute :: TypeName -> Type -> Type -> Type
substitute tname t1 t2 = undefined
\end{code}

\subsection{Typing Contexts}
Now we can get started on the type inference. There is a slight difference in the
context of the Dunfield paper and that is that we can now store both type variables
as well as a term, type pair.

\begin{code}
-- Given:
-- id :: forall a. a -> a
-- id x = x
data ContextEntry
  = TypeVariable TypeName -- a is the type variable here
  | TermVariable TermName Type -- x is the term variable
  deriving(Show, Eq)
-- In our definition it would be
-- [ TypeVariable (TypeName "a")
-- , TermVariable (TermName "x") (TVar (TypeName "a"))
-- ]

type Context = [ContextEntry]
\end{code}

\subsection{Well-Formedness}
The first function we can implement here is a wel formedness function.
Given a particular Context and a Type, is that type well formed.
As you can imagine, this must therefore return a boolean.

\begin{code}
wellFormed :: Context -> Type -> Bool
wellFormed c TUnit = True
wellFormed c (TVar s) = any (\entry -> case entry of
                                        TypeVariable tname -> tname == s
                                        TermVariable term ty -> False) c
wellFormed c (TArrow a b) = (wellFormed c a) && (wellFormed c b)
wellFormed c (TForall s t) = wellFormed (c ++ [TypeVariable s]) t
\end{code}

\subsection{Type Substitution}

\subsection{Declarative Subtyping}

\subsection{Declarative Typing}

\subsection{Algorithmic Contexts}

\subsection{Instantiation}

\subsection{Algorithmic Subtyping}

\subsection{Algorithmic Typing}
