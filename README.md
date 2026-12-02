<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="logo/singlish-logo-dark.svg">
    <img src="logo/singlish-logo.svg" alt="singlish: si → සි" width="360">
  </picture>
</p>

<p align="center">
  <a href="https://doi.org/10.5281/zenodo.24753397"><img src="https://zenodo.org/badge/github/1451316622.svg" alt="DOI"></a>
</p>

# singlish

## *සිංහල phonetic input for LuaLaTeX*

Type සිංහල phonetically ("Singlish", as typed on phones) in your LaTeX source.

Version 0.3.0 (2026-12-02) · LPPL 1.3c · **the mapping may still change**

The full manual is [`singlish-doc.pdf`](https://mirrors.ctan.org/macros/luatex/latex/singlish/singlish-doc.pdf). Requires LuaLaTeX and LaTeX 2022-11-01 or newer.



Write `\singlish{mama}` in LaTeX source and get **මම** in the PDF (just like typing with Helakuru). The package converts Helakuru-style romanised ("Singlish") input to Sinhala Unicode and typesets it with a proper OpenType Sinhala font.

```latex
\documentclass{article}
\usepackage[font=abhaya, headfont=noto-sans, sinhalanames]{singlish}
\title{\singlish{siigiriya}}
\begin{document}
\maketitle
\section{\singlish{haezdinviima}}           % heading in Noto Sans Sinhala
\singlish{shrii laxkaava}                    % ශ්‍රී ලංකාව, body in Abhaya Libre

\begin{singlishtext}
thaarakaa thuLa sidhu vana nyaShtika prathikriyaa
\end{singlishtext}

\silipsum[1-2]                               % Sinhala dummy text
\end{document}
```

The full manual is [`doc/singlish-doc.pdf`](doc/singlish-doc.pdf). Requires LaTeX 2022-11-01 or newer.

Compile with **LuaLaTeX** (on Overleaf: Menu → Compiler → LuaLaTeX, or add the `latexmkrc` file from [`overleaf/`](overleaf/)).

## Related packages

The older CTAN package [sinhala](https://ctan.org/pkg/sinhala) (1996) uses Metafont fonts and the *samanala* transcription with a preprocessor. singlish is unrelated: Unicode, OpenType fonts, Helakuru-style input, no preprocessor.

## Stability

Beta (0.x): the typing scheme may still change before 1.0, mainly to follow Helakuru more closely. Every change is listed in [`CHANGELOG.md`](CHANGELOG.md), and a minor release never changes what an existing input produces except to fix a bug.

## Package options

| Option | Meaning | Default |
| --- | --- | --- |
| `font=` | Sinhala font for body text: a short name (below) or any font name | `noto-sans` |
| `headfont=` | Sinhala font for the title and all section headings | same as `font` |
| `scale=` | Size of body Sinhala, relative (`1.1` = 10% larger) | `1` |
| `headscale=` | The same for headings | `1` |
| `sinhalanames` | Contents, Figure, Table, References… printed in Sinhala (පටුන, රූපය, වගුව, ආශ්‍රිත ග්‍රන්ථ…) | off |
| `footnotes` | Footnote text in the Sinhala body font | off |
| `slant=` | Fake slant for `\emph`/`\itshape` when the Sinhala font has no italic (e.g. `slant=0.2`). Without it, italic Sinhala stays upright | none |
| `check=` | `warn`: a warning (with line number) for letters that have no Sinhala mapping, such as `c` or `q`, and for a visarga `H` before a vowel. `error`: the same as errors. `off`: silent | `warn` |

The body text **size** itself is the usual class option: `\documentclass[11pt]{article}`.

## Commands

| Command | What it does |
| --- | --- |
| `\singlish{text}` | Convert and typeset in the Sinhala font. Robust: works in `\section{}`, captions, etc. |
| `\sing{text}` | Short form of `\singlish` |
| `\begin{singlishtext} ... \end{singlishtext}` | Convert every line of a whole passage. Start the text on the line after `\begin`. |
| `\lat{text}` | Latin text inside Sinhala, left unconverted |
| `\singlishraw{text}` | Convert only, no font change |
| `\singlishsetfont[opts]{font}` | Change the body Sinhala font mid-document (short name or any font name) |
| `\singlishsetheadfont[opts]{font}` | Change the heading font mid-document |
| `\singlishprotect{name}{n}` | Never convert the first *n* braced arguments of `\name`, e.g. `\singlishprotect{term}{1}` for your own `\term{English}{sinhala}` |
| `\singlishheading` | Put in a custom heading format (e.g. titlesec, sectsty, `\part`) to use the heading font there |
| `\silipsum[2-4]` | Sinhala dummy text, like `\lipsum` (meaningless pseudo-words; paragraph *n* is always the same). `\silipsum*` runs paragraphs together |

TeX commands, math (`$...$`, `\(...\)`, `\[...\]`, and environments such as `equation` and `align`), `\verb`, verbatim blocks (`verbatim`, `lstlisting`, `minted`…) and comments pass through untouched. Arguments of `\cite`, `\ref`, `\cref`, `\label`, `\url`, `\textcolor`, `\si`, `\SI`, `\qty`, `\lat` and similar commands are never converted, even when they continue on the next line.

### Working with other packages

- **hyperref**: PDF bookmarks show the Sinhala text. Nothing to set up.
- **Running heads / `\MakeUppercase`**: the Singlish inside `\singlish{...}` is never upper-cased (that would change `n` into `N`), while English text around it still is.
- **Headings**: the heading font is used automatically in `\section`… `\subparagraph`, `\chapter`, `\maketitle` (standard classes and memoir) and in KOMA-Script headings. For `\part`, titlesec or sectsty, add `\singlishheading` to the format, e.g. `\allsectionsfont{\singlishheading}`.

### `singlishtext` safety

- The text after `\begin{singlishtext}` on the same line is not converted: start on the next line.
- If `\end{singlishtext}` is missing, conversion stops at `\end{document}` with a warning instead of converting the rest of the file.
- `\end{singlishtext}` must appear literally in the source (not hidden inside a macro).

## Fonts

| Option | Font | License |
| --- | --- | --- |
| `font=noto-sans` (default) | Noto Sans Sinhala | OFL |
| `font=noto-serif` | Noto Serif Sinhala | OFL |
| `font=abhaya` | Abhaya Libre | OFL |
| `font=yaldevi` | Yaldevi | OFL |
| `font=gemunu` | Gemunu Libre | OFL |
| `font=iskoola` | Iskoola Pota (Windows only) | proprietary |
| `font={Any Font}` | any installed Sinhala font | |

Each known font is already scaled to sit well beside Latin text (`scale=`). Abhaya Libre and Noto Sans Sinhala (Regular and Bold, OFL) are included in [`fonts/`](fonts/). The others are free from [Google Fonts](https://fonts.google.com/?subset=sinhala).

For a known font, files next to your document are used first: with `font=abhaya`, the package looks for `AbhayaLibre-Regular.ttf` and `AbhayaLibre-Bold.ttf` in the project folder, then for an installed *Abhaya Libre*. File stems: `NotoSansSinhala`, `NotoSerifSinhala`, `AbhayaLibre`, `Yaldevi`, `GemunuLibre`.

## Typing guide (summary)

| Type | Get | | Type | Get |
| --- | --- | --- | --- | --- |
| `a aa ae aee` | අ ආ ඇ ඈ | | `k K g G` | ක ඛ ග ඝ |
| `i ii u uu` | ඉ ඊ උ ඌ | | `ch C j J` | ච ඡ ජ ඣ |
| `e ee ai` | එ ඒ ඓ | | `t T d D N` | ට ඨ ඩ ඪ ණ |
| `o oo au` | ඔ ඕ ඖ | | `th Th dh Dh n` | ත ථ ද ධ න |
| `R` | ඍ / ෘ | | `p P b B m` | ප ඵ බ භ ම |
| `x` | ං | | `y r l L v` | ය ර ල ළ ව |
| `H` | ඃ | | `sh S s h f` | ශ ෂ ස හ ෆ |
| `zg zj zD zd zb` | ඟ ඦ ඬ ඳ ඹ | | `Ng Ny GN` | ඞ ඤ ඥ |

- A consonant without a vowel gets hal kirima: `amma` → අම්ම
- Consonant + `y` / `r` → yansaya / rakaransaya automatically: `vidhyaava` → විද්‍යාව, `prashnaya` → ප්‍රශ්නය
- `^` joins letters: `Dhar^maya` → ධර්‍මය (repaya), `k^Sa` → ක්‍ෂ
- `|` separates letters and prints nothing: `k|ya` → ක්ය. Use it also to keep two vowels apart, since `ai` and `au` are single vowels: `a|i` → අඉ (not ඓ), `ka|u` → කඋ (not කෞ)
- Already-Sinhala Unicode text passes through unchanged.

The full mapping is in [`doc/mapping.md`](doc/mapping.md); every rule is checked by [`tests/words.tsv`](tests/words.tsv).

## Command line

```sh
texlua tex/singlish.lua "shrii laxkaava"     # ශ්‍රී ලංකාව
texlua tex/singlish.lua < input.txt          # convert a file line by line
```

Warnings about unknown letters are written to standard error with their line number, so the command line is also a quick spell check.

## Installing before it is on CTAN

Copy `tex/singlish.sty` and `tex/singlish.lua` next to your `.tex` file.

**Overleaf:** upload `singlish.sty`, `singlish.lua`, `latexmkrc` and the four `.ttf` files from `fonts/` to the project's main folder, then use `\usepackage[font=abhaya, headfont=noto-sans]{singlish}`. A ready-made project is in [`overleaf/`](overleaf/): upload its zip via *New Project → Upload Project*.

## Development

```sh
make test      # run the transliteration test suite
make sample    # build doc/singlish-sample.pdf
make doc       # build the manual, doc/singlish-doc.pdf
make ctan      # build singlish.zip for CTAN upload
```

When changing the mapping, add the affected words to `tests/words.tsv` first. Never change what an existing input produces in a minor release.

## Citing

Using singlish needs no citation. If it helped your work, a citation is appreciated:

```bibtex
@software{singlish,
  author  = {Dehiwalage Don, Dilruwan},
  title   = {singlish: Sinhala phonetic input for {LuaLaTeX}},
  version = {0.3.0},
  year    = {2026},
  url     = {https://github.com/Dilru1/singlish},
  license = {LPPL-1.3c}
}
```

GitHub shows the same reference under *Cite this repository* (from [`CITATION.cff`](CITATION.cff)).

## Changes

See [`CHANGELOG.md`](CHANGELOG.md).

## License

Copyright © 2026 Dehiwalage Don Dilruwan. Bug reports: <https://github.com/Dilru1/singlish/issues>. This work may be distributed and/or modified under the conditions of the LaTeX Project Public License version 1.3c or later. The fonts in `fonts/` are separate works distributed under the SIL Open Font License 1.1 and their license files are next to them.
