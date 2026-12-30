HH = ghc

.PHONY: all tex pdf test clean

all: tex pdf tinfer

tex:
	lhs2TeX Eval.lhs > eval.tex

pdf:tex
	pdflatex eval.tex

tinfer: Main.hs Eval.lhs STLC.lhs DunfieldKrishnaswami.lhs STLC/Parser.hs STLC/Evaluator.hs
	$(HH) -o tinfer $^

test: tinfer
	runghc test/Spec.hs

clean:
	rm -f *.hi *.o STLC/*.hi STLC/*.o *.tex *.aux *.log *.out *.pdf *.ptb tinfer
