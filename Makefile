HH = ghc 

all: tex pdf tinfer

tex:
	lhs2TeX Eval.lhs > eval.tex

pdf:tex
	pdflatex eval.tex

tinfer: Main.hs Eval.lhs DunfieldKrishnaswami.lhs
	$(HH) -o tinfer $^

clean:
	rm *.hi *.o *.tex *.aux *.log *.out *.pdf *.ptb tinfer
