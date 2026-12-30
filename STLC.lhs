\section{\bf{Simply Typed Lambda Calculus}}
Simply Typed Lambda Calculus can be given by the following grammar presented in BNF form.
\begin{bnf*}
  \bnfprod{\textit{t}}
  \bnfts{x} \bnfsk \bnfts{z} \bnftd{ -- Variables} \\
  \bnfmore \bnfor \bnfpn{\textit{t} \textit{t}} \bnftd{ -- Application} \\
  \bnfmore \bnfor \bnfpn{$\lambda$ x . \textit{t}} \bnftd{ -- Abstraction} \\
  \bnfmore \bnfor true \bnfor false \\
  \bnfmore \bnfor \textbf{if} \textit{ t } \textbf{then} \textit{ t } \textbf{else} \textit{ t } \\
  \bnfmore \bnfor t : \tau \\
  \bnfprod{$\tau$}
  \bnfpn{Bool} \\
  \bnfmore \bnfor \bnfpn{$\tau \rightarrow \tau$}
\end{bnf*}


The data structures used for evaluating the presented lambda calculus is provided below.
Note that the grammar has been slighly augmented
to account for typing judgements, the constructor `TypeAnnotation` is this augmentation.
\begin{code}
module STLC where

import qualified Data.Map as M

data T
  = Var String
  | Application T T
  | Abstraction T T
  | TTrue --  Avoid conflict with Haskell's `True'
  | TFalse  --  Avoid conflict with Haskell's `False'
  | IfElse T T T -- If [Expr] Then [T1] Else [T2] where T1 == T2
  | TypeAnnotation T Type -- Type annotation to mark that `T' is of type `Type'
  deriving(Show, Eq)

data Type
  = TBool
  | TApp Type Type
  deriving(Show, Eq)

\end{code}

Now we can finally start on type inference. First let's define our type signature for our inference function.

\begin{code}
\end{code}
The above definition is quite simple, it defines a function that accepts a `Context' (`M.Map String Type'), an expression (`T') and returns an algebraic data structure wrapping a type(`Type'), this ADT is `Maybe Type'. The usage of the `Maybe'
ADT is because the return value of the function could be nothing (`Nothing' is the function that constructs the Maybe ADT in this case) or something (`Just(x)' is the function that constructs the Maybe ADT in this case).
This `Context' corresponds directly to the $\Gamma$ symbol seen in type theory literature.
\paragraph{Note}
It is important to note two symbols that are needed to understand literature on bidirectional type inference/checking.
\begin{itemize}
  \item $\Rightarrow$ This is used in the form of x $\Rightarrow$ ty, it means ``x is infered to be of type ty''.
  \item $\Leftarrow$ This is used in the form of x $\Leftarrow$ ty, it means "x type checks against type ty".
\end{itemize}
\paragraph{Variables}
Let's define the rule for synthesis of a type of a variable.
$$
\frac{(x : \tau) \in \Gamma}{\Gamma \vdash x \Rightarrow \tau }
$$
This is quite simple to infer the type for, since the type annotation already exists in our context.
\paragraph{Booleans}
Another simple construct to type check are the boolean literals `true' and false'. The rules for inference are given below.
$$\frac{}{\Gamma \vdash \textbf{true} \Rightarrow \textbf{Bool}}$$ \vspace{1pt}
$$\frac{}{\Gamma \vdash \textbf{false} \Rightarrow \textbf{Bool}}$$

The below code is all we need for dealing with boolean literals.
\begin{code}
inferType :: M.Map String Type -> T -> Maybe Type
inferType ctx (Var s) = lookupTy s ctx
inferType ctx (TTrue) = Just TBool
inferType ctx (TFalse) = Just TBool
\end{code}


\paragraph{Annotation}
Now we examine how we can verify type annotated expression.
The grammar for inference/checking is shown below.
$$
\frac{\Gamma \vdash t \Leftarrow \tau}{\Gamma \vdash : \tau \Rightarrow}
$$
\begin{code}
inferType ctx (TypeAnnotation t ty) = checkType ctx t ty
\end{code}

\paragraph{Application}
$$
\frac{\Gamma \vdash \textit{t}_1 \Rightarrow \tau_1 \rightarrow \tau_2 \ \ \ \ \Gamma \vdash \textit{t}_2 \Leftarrow \tau_1}{\Gamma \vdash \textit{t}_1 \textit{t}_2 \Rightarrow \tau_2 }
$$
\begin{code}
inferType ctx (Application t1 t2) = do
  TApp ty1 ty2 <- inferType ctx t1
  _ <- checkType ctx t2 ty1
  pure ty2
inferType _ _ = Nothing
\end{code}

`lookupTy' is given by the below code:
\begin{code}
lookupTy :: String -> M.Map String Type -> Maybe Type
lookupTy x ctx = M.lookup x ctx
\end{code}



\paragraph{IfElse}
Here we observe how `IfElse' may be checked.
$$
\frac{\Gamma \vdash t_1 \Leftarrow \textbf{Bool } \ \ \ \ \Gamma \vdash t_2 \Leftarrow \tau \ \ \ \ \Gamma \vdash t_3 \Leftarrow \tau}{\Gamma \vdash \textbf{if } t_1 \textbf{ then } t_2 \textbf{ else } t_3 \Leftarrow \tau }
$$

\begin{code}
checkType :: M.Map String Type -> T -> Type -> Maybe Type
checkType ctx (IfElse t1 t2 t3) ty =
  case ( checkType ctx t1 TBool
       , checkType ctx t2 ty
       , checkType ctx t3 ty) of
         (Just bty, Just ty2, Just ty3) -> Just ty
         _ -> Nothing
\end{code}

\paragraph{Abstraction}
$$
\frac{\Gamma, x : \tau_1 \vdash \textit{t} \Leftarrow \tau_2}{\Gamma \vdash \lambda \ x . \ \textit{t} \Leftarrow \tau_1 \rightarrow \tau_2}
$$
\begin{code}
checkType ctx (Abstraction (Var x) t) ty1_2 =
  case ty1_2 of
    (TApp ty1 ty2) -> do
      _ <- checkType (M.insert x ty1 ctx) t ty2
      pure ty1_2
    _ -> Nothing -- invalid type since an Abstraction has to be of type TApp
checkType _ (Abstraction _ _) _ = Nothing
\end{code}

\paragraph{Check Inference}
$$
\frac{\Gamma \vdash \textit{t} \Rightarrow \tau}{\Gamma \vdash \textit{t} \Leftarrow \tau}
$$
\begin{code}
checkType ctx t ty = case inferType ctx t of
                       Just ty' -> if ty' == ty then
                                     Just ty'
                                   else Nothing
                       Nothing -> Nothing
\end{code}
