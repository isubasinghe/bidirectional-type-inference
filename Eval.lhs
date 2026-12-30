\documentclass[a4paper,11pt]{article}

\usepackage[margin=2.5cm]{geometry}
\usepackage{hyperref}
\usepackage[altpo]{backnaur}

%include polycode.fmt
%format alpha = "\alpha"
%format Set.empty = "\emptyset"
%format `Set.union` = "\cup"
%format `Set.difference` = "~\backslash~"
%format Set.singleton n = "\{" n "\}"
%format <+> = "\left<+\right>"

\title{\bf Bidirectional Type Inference and Checking (Draft)}
\author{Isitha Subasinghe}
\date{\today{} (Draft)}

%if False
\begin{code}
module Eval (module STLC) where
import STLC
\end{code}
%endif

\begin{document}
\maketitle

\begin{abstract}\noindent
Type theory is infamously considered difficult to get started in. 
There is simply too much to learn and this information is scattered all over the place. 
This paper addresses this issue by providing the basics for building a state of the art type inference and checking 
algorithm based on bidirectional type inference as described by Dunfield and Krishnaswami.
\end{abstract}

%include paper/Introduction.tex
%include paper/RelatedWork.tex
%include paper/Setup.tex
%include paper/LambdaCalculus.tex
%include paper/MathematicalPreliminaries.tex
%include paper/TypeTheory.tex
%include STLC.lhs
%include DunfieldKrishnaswami.lhs
%include paper/Appendix.tex

\end{document}
