# Changelog

## 0.4.1 (2026-12-10)

- `\silipsum` now prints real Sinhala words (from the author's own prose,
  shuffled into new sentences) instead of syllable pseudo-words. The 50
  paragraphs are in the new file `luasinhala-lipsum.lua`.
- New templates: an A/L physics model paper, a cosmology Beamer talk with
  figures and equations, and humanities versions of the thesis and article.
- The CTAN zip no longer contains the old `singlish` logo files.

## 0.4.0 (2026-12-04)

- The package is renamed from `singlish` to **`luasinhala`**, following the
  CTAN review ("Singlish" is best known as the colloquial English of
  Singapore). Load it with `\usepackage{luasinhala}`; the files are
  `luasinhala.sty` and `luasinhala.lua`. All commands (`\singlish`,
  `singlishtext`, `\lat`, …) and options are unchanged, so existing
  documents only need the new package name.
- The fonts are no longer part of the CTAN package (CTAN keeps fonts in
  their own packages). Get them from Google Fonts or your system; the
  repository still keeps Abhaya Libre and Noto Sans Sinhala in `fonts/`
  for Overleaf users.
- Messages now read "Package luasinhala Warning/Error".
- Repository moved to https://github.com/Dilru1/luasinhala (the old
  address redirects).
- Templates in `examples/` (humanities thesis and article, a cosmology
  Beamer talk, an A/L physics model paper, a flyer) and a
  website in `docs/` for GitHub Pages, with Overleaf-ready zips
  (`make templates`, `make site`).

## 0.3.0 (2026-12-02)

No input that worked before produces different output, except the fixes marked *fix*.

- *fix*: in `singlishtext`, an argument of `\lat`, `\cite`, `\ref`, `\term`… that continues on the next line was converted from the line break on (`\lat{foreground` / `avoidance}` gave අවොඉඩන්cඑ). Protected arguments now continue across lines.
- *fix*: the bodies of math environments (`equation`, `align`, …) inside `singlishtext` were converted letter by letter; they are now left alone, like `$..$`.
- *fix*: `verbatim`, `lstlisting`, `minted` … blocks and `\verb` inside `singlishtext` are copied unchanged.
- *fix*: `\autoref`, `\cref`, `\Cref` (label keys) and `\qty` arguments are no longer converted.
- New option `check=off|warn|error` (default `warn`): reports letters with no Sinhala mapping and a visarga `H` before a vowel, with line numbers. The command line tool prints the same messages on standard error. New Lua function `singlish.check_convert` returns the text and the list of messages; `singlish.convert` is unchanged.
- New command `\singlishprotect{name}{n}` to protect the arguments of your own commands (replaces `\directlua{singlish.protected.name = n}`).
- hyperref: PDF bookmarks show the Sinhala text without any setup.
- `\MakeUppercase` (running heads) no longer upper-cases the Singlish input inside `\singlish{}`; English text is still upper-cased.
- New option `footnotes`: footnote text in the Sinhala body font.
- New option `slant=<amount>`: fake slant for `\emph`/`\itshape` with Sinhala fonts that have no italic.
- Heading font now also used in `\chapter` titles (standard classes, memoir) and in KOMA-Script headings.
- `singlishtext`: if `\end{singlishtext}` is missing, conversion stops at `\end{document}` with a warning.
- `\singlish`, `\sing`, `\singlishraw` and `\lat` are now defined with `\NewDocumentCommand` (still robust in headings and captions).
- Requires LaTeX 2022-11-01 or newer (needed by the option handling; 0.2.0 wrongly said 2022-06-01).
- New user manual `doc/singlish-doc.pdf`, with an introduction on LaTeX for academic writing and the history of Sinhala in TeX, with references (`make doc`); `make ctan` includes it.
- CI also compiles the sample, the manual and the CTAN zip with LuaLaTeX.
- Logo (`logo/`: SVG, PNG and PDF, light and dark versions, square icon), shown in the README and on the manual's title page.
- `CITATION.cff` and a "Citing" section in the README and manual.
- Maintainer name and bug-report address made consistent in all files; README markdown fixed.

## 0.2.0 (2026-11-09)

- First public version: phonetic input, `singlishtext`, font options, `sinhalanames`, `\silipsum`.
