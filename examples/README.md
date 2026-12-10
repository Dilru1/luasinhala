# luasinhala templates

| Folder | Document |
| --- | --- |
| `thesis/` | Sinhala-medium humanities thesis (report class, multi-file): a sociolinguistic study of diglossia |
| `article/` | Humanities research paper: Sinhala–English code-mixing (Singlish) |
| `beamer/` | Scientific Beamer talk on cosmology, with figures (`beamer/fig/`) and equations |
| `alphysics/` | G.C.E. (A/L)-style physics model paper: ten multiple-choice questions with equations and diagrams |
| `flyer/` | A4 flyer / society notice: Milky Way over Sigiriya and four cosmology tiles (artwork drawn by `flyer/make_art.py`) |

Each folder compiles with LuaLaTeX (`latexmk` or Overleaf use the included
`latexmkrc`). Replace everything in [square brackets] and the dummy names (John Doe,
Jane Doe). Body text from `\silipsum` is dummy text: delete it and write
your own.

`make templates` builds Overleaf-ready zips (with `luasinhala.sty`,
`luasinhala.lua` and the fonts) in `docs/templates/`; `make site` also
rebuilds the PDFs and preview images for the website in `docs/`.

University names and crests are placeholders: add an official crest only if
you are allowed to use it, and follow your university's thesis guidelines.

The A/L paper is a model-paper layout for teachers; do not present it as an
official paper of the Department of Examinations.
