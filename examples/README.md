# luasinhala templates

| Folder | Document |
| --- | --- |
| `thesis/` | Sinhala-medium thesis / dissertation (report class, multi-file) |
| `article/` | Research article or report |
| `beamer/` | Beamer presentation |
| `flyer/` | A4 flyer / society notice |

Each folder compiles with LuaLaTeX (`latexmk` or Overleaf use the included
`latexmkrc`). Replace everything in [square brackets].

`make templates` builds Overleaf-ready zips (with `luasinhala.sty`,
`luasinhala.lua` and the fonts) in `docs/templates/`; `make site` also
rebuilds the PDFs and preview images for the website in `docs/`.

University names and crests are placeholders: add an official crest only if
you are allowed to use it, and follow your university's thesis guidelines.
