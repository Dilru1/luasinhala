VERSION := $(shell sed -n 's/^M.version *= *"\(.*\)"/\1/p' tex/luasinhala.lua)
export TEXINPUTS := $(CURDIR)/tex:$(CURDIR)/fonts:
export LUAINPUTS := $(CURDIR)/tex:
# let fontspec/luaotfload find the fonts in fonts/ (for building the documentation;
# the fonts are NOT part of the CTAN package)
export OSFONTDIR := $(CURDIR)/fonts

.PHONY: test sample doc logo ctan overleaf clean

test:
	texlua tests/run.lua

overleaf:
	rm -f luasinhala-overleaf.zip
	zip -qj luasinhala-overleaf.zip overleaf/main.tex overleaf/latexmkrc tex/luasinhala.sty tex/luasinhala.lua fonts/*
	@echo "built luasinhala-overleaf.zip"

sample:
	cd doc && lualatex -interaction=nonstopmode -halt-on-error luasinhala-sample.tex

doc:
	cd doc && lualatex -interaction=nonstopmode -halt-on-error luasinhala-doc.tex \
	       && lualatex -interaction=nonstopmode -halt-on-error luasinhala-doc.tex

logo:
	cd logo && xelatex -interaction=nonstopmode -halt-on-error luasinhala-logo.tex \
	  && xelatex -interaction=nonstopmode -halt-on-error -jobname=luasinhala-logo-dark '\def\inkcolor{FFFFFF}\input{luasinhala-logo.tex}' \
	  && xelatex -interaction=nonstopmode -halt-on-error luasinhala-icon.tex \
	  && for f in luasinhala-logo luasinhala-logo-dark luasinhala-icon; do pdftocairo -svg $$f.pdf $$f.svg; done \
	  && rsvg-convert -w 1200 luasinhala-logo.svg -o luasinhala-logo.png \
	  && rsvg-convert -w 1200 luasinhala-logo-dark.svg -o luasinhala-logo-dark.png \
	  && rsvg-convert -w 512 -h 512 luasinhala-icon.svg -o luasinhala-icon.png \
	  && rm -f *.aux *.log luasinhala-logo-dark.pdf

# CTAN wants a single top-level directory named after the package.
# Third-party fonts are not included (CTAN keeps fonts in its own packages).
ctan: test sample doc
	rm -rf build && mkdir -p build/luasinhala
	cp README.md CHANGELOG.md CITATION.cff tex/luasinhala.sty tex/luasinhala.lua build/luasinhala/
	cp doc/luasinhala-doc.tex doc/luasinhala-doc.pdf doc/luasinhala-sample.tex doc/luasinhala-sample.pdf doc/mapping.md build/luasinhala/
	mkdir -p build/luasinhala/logo && cp logo/* build/luasinhala/logo/
	cd build && zip -qr ../luasinhala-$(VERSION).zip luasinhala
	@echo "built luasinhala-$(VERSION).zip"

clean:
	rm -rf build luasinhala-*.zip doc/*.aux doc/*.log doc/*.out doc/*.toc
