\section{Complete and Easy Bidirectional Typechecking for Higher-Rank Polymorphism}
We can now turn to Dunfield and Krishnaswami's algorithm. A separate module
lets us reuse names such as \texttt{Type} and \texttt{checkType} while
keeping the simply typed calculus in \texttt{Eval}.

\begin{code}
module DunfieldKrishnaswami where
\end{code}

\subsection{Expressions}
Let's define the expressions in our language.
