# Bidirectional Type Inference and Checking 
Type inference is at the core of modern programming languages. 
One way to achieve type inference is through Hindley-Milner inference. 
Another way is ''bidirectional type inference''. 
# WARNING: INCOMPLETE

## What? 
A tutorial into Dunfield and Krishnaswami's work on Bidirectional Type Checking/Inference for higher rank polymorphism. 

## Why?
Dunfield and Krishnaswami outline:
  * Error Reporting
  * Scalability 
  * Relative ease of implementation

## How to compile?
Simple run `make` to generate the pdf, tex and executable files. 
If you just want to obtain the pdf run `make pdf`. 
If you just want to obtain the executable run `make tinfer`.

A detailed, from scratch tutorial is provided here [here](./eval.pdf)

## Editing the tutorial

Each top-level section has its own source file. [Eval.lhs](Eval.lhs) holds
the preamble, abstract and section order. Edit the prose sections in
[paper/](paper/), the simply typed calculus in [STLC.lhs](STLC.lhs) and the
higher-rank calculus in [DunfieldKrishnaswami.lhs](DunfieldKrishnaswami.lhs).
Run `make pdf` to regenerate `eval.tex` and `eval.pdf`.

GHC compiles the two literate sections as separate modules. `Eval`
re-exports `STLC` for existing callers.

## Running the simply typed lambda calculus

Run `make tinfer` in the development shell, or use `nix run . -- 'true'`.
The executable reads one expression from its arguments or standard input.

```console
$ ./tinfer '(λx. if x then false else true : Bool → Bool) true'
false : Bool
$ ./tinfer '(\f. f true : (Bool -> Bool) -> Bool) (\x. x)'
true : Bool
$ echo 'if false then true else false' | ./tinfer
false : Bool
```

Write lambdas as `\x. x`, `\x -> x` or `λx. x`. Application associates to
the left and type arrows associate to the right. A trailing annotation
covers the whole expression. Use parentheses to annotate a subexpression.

The evaluator checks closed terms using the rules in `STLC.lhs` before
running them. A lambda in function position needs a type annotation.
A lambda passed as an argument can use the parameter's expected type.
A top-level conditional defaults to `Bool` unless annotated. Evaluation
uses call by value and lexical scope. Function results print as
`<function>` followed by their type.

Trifecta reports syntax errors with the input line and a caret.
Run `make test` to check the parser and evaluator.

## References 
  * https://www.cl.cam.ac.uk/~nk480/bidir.pdf
