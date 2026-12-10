VERSION := $(shell sed -n 's/^M.version *= *"\(.*\)"/\1/p' tex/luasinhala.lua)
export TEXINPUTS := $(CURDIR)/tex:$(CURDIR)/fonts:
export LUAINPUTS := $(CURDIR)/tex:
# let fontspec/luaotfload find the fonts in fonts/ (for building the documentation;
# the fonts are NOT part of the CTAN package)
export OSFONTDIR := $(CURDIR)/fonts

.PHONY: test sample doc logo ctan overleaf templates site clean

test:
	texlua tests/run.lua

overleaf:
	rm -f luasinhala-overleaf.zip
	zip -qj luasinhala-overleaf.zip overleaf/main.tex overleaf/latexmkrc tex/luasinhala.sty tex/luasinhala.lua tex/luasinhala-lipsum.lua fonts/*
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
	cp README.md CHANGELOG.md CITATION.cff tex/luasinhala.sty tex/luasinhala.lua tex/luasinhala-lipsum.lua build/luasinhala/
	cp doc/luasinhala-doc.tex doc/luasinhala-doc.pdf doc/luasinhala-sample.tex doc/luasinhala-sample.pdf doc/mapping.md build/luasinhala/
	mkdir -p build/luasinhala/logo && cp logo/luasinhala-* logo/README.md build/luasinhala/logo/
	cd build && zip -qr ../luasinhala-$(VERSION).zip luasinhala
	@echo "built luasinhala-$(VERSION).zip"

# ---------------------------------------------------------------- website
TEMPLATES := thesis article beamer flyer alphysics

# Overleaf-ready zips of the templates (package files and fonts included)
templates:
	rm -rf build/templates && mkdir -p build/templates docs/templates
	for t in $(TEMPLATES); do \
	  mkdir -p build/templates/$$t && cp -r examples/$$t/. build/templates/$$t/ && \
	  cp tex/luasinhala.sty tex/luasinhala.lua tex/luasinhala-lipsum.lua fonts/* build/templates/$$t/ && \
	  (cd build/templates/$$t && rm -f *.aux *.log *.out *.toc *.nav *.snm *.pdf && \
	   rm -f ../../../docs/templates/$$t.zip && zip -qr ../../../docs/templates/$$t.zip .); \
	done
	@echo "built docs/templates/*.zip"

# PDFs and preview images of the templates, plus the manual, for GitHub Pages
site: templates doc
	for t in $(TEMPLATES); do \
	  (cd examples/$$t && lualatex -interaction=nonstopmode main.tex >/dev/null && \
	   lualatex -interaction=nonstopmode main.tex >/dev/null) && \
	  cp examples/$$t/main.pdf docs/pdf/$$t.pdf; \
	done
	pdftoppm -png -singlefile -f 1 -l 1 -scale-to-x 560 -scale-to-y -1 docs/pdf/thesis.pdf  docs/previews/thesis
	pdftoppm -png -singlefile -f 9 -l 9 -scale-to-x 560 -scale-to-y -1 docs/pdf/thesis.pdf  docs/previews/thesis-chapter
	pdftoppm -png -singlefile -f 1 -l 1 -scale-to-x 560 -scale-to-y -1 docs/pdf/article.pdf docs/previews/article
	pdftoppm -png -singlefile -f 11 -l 11 -scale-to-x 720 -scale-to-y -1 docs/pdf/beamer.pdf  docs/previews/beamer
	pdftoppm -png -singlefile -f 1 -l 1 -scale-to-x 560 -scale-to-y -1 docs/pdf/flyer.pdf   docs/previews/flyer
	pdftoppm -png -singlefile -f 1 -l 1 -scale-to-x 560 -scale-to-y -1 docs/pdf/alphysics.pdf docs/previews/alphysics
	cp doc/luasinhala-doc.pdf docs/luasinhala-doc.pdf
	cp logo/luasinhala-logo.svg docs/assets/logo.svg
	cp logo/luasinhala-logo-dark.svg docs/assets/logo-dark.svg
	@echo "website files updated in docs/"

clean:
	rm -rf build luasinhala-*.zip doc/*.aux doc/*.log doc/*.out doc/*.toc
	for t in $(TEMPLATES); do rm -f examples/$$t/*.aux examples/$$t/*.log examples/$$t/*.out examples/$$t/*.toc examples/$$t/*.lof examples/$$t/*.lot examples/$$t/*.nav examples/$$t/*.snm examples/$$t/main.pdf; done
