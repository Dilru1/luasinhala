VERSION := $(shell sed -n 's/^M.version *= *"\(.*\)"/\1/p' tex/singlish.lua)
export TEXINPUTS := $(CURDIR)/tex:$(CURDIR)/fonts:
export LUAINPUTS := $(CURDIR)/tex:
# let fontspec/luaotfload find the bundled fonts without installing them
export OSFONTDIR := $(CURDIR)/fonts

.PHONY: test sample doc logo ctan overleaf clean

test:
	texlua tests/run.lua

overleaf:
	rm -f singlish-overleaf.zip
	zip -qj singlish-overleaf.zip overleaf/main.tex overleaf/latexmkrc tex/singlish.sty tex/singlish.lua fonts/*
	@echo "built singlish-overleaf.zip"

sample:
	cd doc && lualatex -interaction=nonstopmode -halt-on-error singlish-sample.tex

doc:
	cd doc && lualatex -interaction=nonstopmode -halt-on-error singlish-doc.tex \
	       && lualatex -interaction=nonstopmode -halt-on-error singlish-doc.tex

logo:
	cd logo && xelatex -interaction=nonstopmode -halt-on-error singlish-logo.tex \
	  && xelatex -interaction=nonstopmode -halt-on-error -jobname=singlish-logo-dark '\def\inkcolor{FFFFFF}\input{singlish-logo.tex}' \
	  && xelatex -interaction=nonstopmode -halt-on-error singlish-icon.tex \
	  && for f in singlish-logo singlish-logo-dark singlish-icon; do pdftocairo -svg $$f.pdf $$f.svg; done \
	  && rsvg-convert -w 1200 singlish-logo.svg -o singlish-logo.png \
	  && rsvg-convert -w 1200 singlish-logo-dark.svg -o singlish-logo-dark.png \
	  && rsvg-convert -w 512 -h 512 singlish-icon.svg -o singlish-icon.png \
	  && rm -f *.aux *.log singlish-logo-dark.pdf

# CTAN wants a single top-level directory named after the package
ctan: test sample doc
	rm -rf build && mkdir -p build/singlish
	cp README.md CHANGELOG.md CITATION.cff tex/singlish.sty tex/singlish.lua build/singlish/
	cp doc/singlish-doc.tex doc/singlish-doc.pdf doc/singlish-sample.tex doc/singlish-sample.pdf doc/mapping.md build/singlish/
	mkdir -p build/singlish/fonts && cp fonts/* build/singlish/fonts/
	mkdir -p build/singlish/logo && cp logo/* build/singlish/logo/
	cd build && zip -qr ../singlish-$(VERSION).zip singlish
	@echo "built singlish-$(VERSION).zip"

clean:
	rm -rf build singlish-*.zip doc/*.aux doc/*.log doc/*.out doc/*.toc
