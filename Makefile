.PHONY: doc examples ctan paper paper-figure

EXAMPLES = contributor-credits-example contributor-credits-example-granular contributor-credits-example-text
PDFLATEX = pdflatex -no-shell-escape -interaction=nonstopmode -halt-on-error -output-directory=build

doc:
	mkdir -p build
	$(PDFLATEX) contributor-credits-doc.tex
	$(PDFLATEX) contributor-credits-doc.tex

examples:
	mkdir -p build
	for f in $(EXAMPLES); do $(PDFLATEX) $$f.tex || exit 1; done

ctan: doc examples
	rm -rf build/contributor-credits
	mkdir -p build/contributor-credits/assets
	cp contributor-credits.sty contributor-credits-doc.tex README.md LICENSE.md Makefile CITATION.cff build/contributor-credits/
	for f in $(EXAMPLES); do cp $$f.tex build/$$f.pdf build/contributor-credits/; done
	cp assets/contributor-credits-*.png build/contributor-credits/assets/
	cp build/contributor-credits-doc.pdf build/contributor-credits/
	rm -f build/contributor-credits.zip
	cd build && zip -r contributor-credits.zip contributor-credits

paper-figure: assets/paper-io.pdf assets/paper-io.png assets/paper-options.pdf assets/paper-options.png assets/paper-contributions.pdf assets/paper-contributions.png

assets/paper-%.pdf: assets/paper-%.tex assets/paper-named.tex assets/paper-numeric.tex contributor-credits.sty Makefile
	mkdir -p build
	$(PDFLATEX) $<
	cp build/paper-$*.pdf $@

assets/paper-%.png: assets/paper-%.pdf Makefile
	pdftoppm -singlefile -r 300 -png $< assets/paper-$*

paper: paper.html paper.pdf

paper.html: paper.md paper.bib paper-preview.lua assets/paper-io.png assets/paper-options.png assets/paper-contributions.png Makefile
	pandoc paper.md --standalone --citeproc --embed-resources --lua-filter=paper-preview.lua -o $@

paper.pdf: paper.md paper.bib paper-preview.lua assets/paper-io.pdf assets/paper-options.pdf assets/paper-contributions.pdf Makefile
	pandoc paper.md --citeproc --lua-filter=paper-preview.lua --pdf-engine=pdflatex -V geometry:margin=25mm -V papersize:a4 -V fontsize=10pt -V colorlinks=true -o $@
