# mathnotes — a LaTeX template for mathematical course notes

Between lecture notes and a textbook: chapters for the main topics, sections
for the subtopics, one shared counter for every theorem-like environment, and
colour-coded environments marked by a rule down the left-hand side.

```
mathnotes.cls          the document class: layout, headings, title page, TOC
mathnotes-envs.sty     the environments: colours, shared counter, \newmnthm
main.tex               example document
chapters/              one file per chapter, pulled in with \include
```

Compile with **pdfLaTeX**, twice. Everything it uses is in TeX Live, so it
works on Overleaf as-is — upload the whole folder, keep `mathnotes.cls` and
`mathnotes-envs.sty` in the project root, and set `main.tex` as the main
document.

---

## Numbering

Every numbered environment shares one counter, `mnthm`, reset by chapter and
printed as `[chapter].[n]`. So a chapter can run

> Definition 1.1 · Notation 1.2 · Example 1.3 · Remark 1.4 · Theorem 1.5 …

`\cref`/`\Cref` still print the right word for each one — `\Cref{lem:balls}`
gives “Lemma 1.9”, not “Theorem 1.9” — because each environment re-aliases the
shared counter for the labels made inside it. Equations are numbered
separately, also within the chapter.

## Environments

Numbered, all on the shared counter:

| family | colour | environments |
|---|---|---|
| results | azure `mnResult` | `theorem` `lemma` `proposition` `corollary` `claim` `fact` |
| definitions | teal `mnDefn` | `definition` `notation` `convention` `axiom` `terminology` |
| examples | amber `mnExample` | `example` |
| exercises | moss `mnExercise` | `exercise` `problem` |
| commentary | slate `mnRemark` | `remark` `observation` `note` `motivation` |
| speculation | violet `mnConjecture` | `conjecture` `question` `openproblem` |
| warnings | red `mnWarning` | `warning` |

Each one has an unnumbered twin with a star: `\begin{theorem*}`,
`\begin{remark*}`, and so on.

Head-replacing environments, where the optional argument replaces the word
rather than being added as a note: `proof`, `sketch` (pale slate) and
`solution` (moss).

```latex
\begin{theorem}[Bolzano–Weierstrass]\label{thm:bw}
  Every bounded sequence in $\R^n$ has a convergent subsequence.
\end{theorem}

\begin{proof}[Proof of \Cref{thm:bw}]
  ...
\mnqed
\end{proof}
```

## Proofs and QED

Proofs have **no** automatic end-of-proof symbol. Place one yourself with
`\mnqed` (hollow square, flush right) or `\mnqedfilled` (solid). `\qed` is a
synonym for `\mnqed`. To change the glyph:

```latex
\renewcommand{\mnqedsymbol}{\ensuremath{\blacktriangleleft}}
```

## Adding your own environments

```latex
\newmnthm{principle}{Principle}{mnResult}               % joins the counter
\newmnthm[plural=Heuristics]{heuristic}{Heuristic}{mnRemark}
\newmnthm[body=\itshape]{postulate}{Postulate}{mnDefn}
\newmnthm*{aside}{Aside}{mnRemark}                      % never numbered
\newmnproof{scholium}{Scholium}{mnRemark}               % head-replacing
```

The third argument is any colour name or expression; a new family is one
`\definecolor` away.

## Changing the look

Put any of these in your preamble, after `\documentclass`:

```latex
\colorlet{mnResult}{Maroon}          % recolour a whole family
\colorlet{mnAccent}{Maroon}          % headings, section numbers, links
\setlength{\mnbarwidth}{3pt}         % thickness of the rule
\setlength{\mnbarsep}{14pt}          % gap between rule and text
\setlength{\mnenvskip}{12pt}         % space above and below a block
\renewcommand{\mnheadstyle}{\sffamily\bfseries}   % how the name is set
```

To let the rule hang in the margin so the statement text stays flush with the
body text:

```latex
\tcbset{mn@extra/.style={grow to left by=\mnbarsep}}
```

## Class options

| option | effect |
|---|---|
| `10pt` `11pt` `12pt` | base size (default `11pt`) |
| `letterpaper` `a4paper` | paper (default `letterpaper`) |
| `oneside` `twoside` | page layout (default `oneside`) |
| `openany` `openright` | chapters start on any / on a recto (default `openany`) |
| `italic` | italic bodies for theorem, lemma, proposition, corollary, claim, fact, conjecture |
| `parskip` | blank line between paragraphs instead of an indent |
| `mathscr` | load a script alphabet for `\mathscr` |
| `hidelinks` | black links, for printing |
| `nofont` | skip Libertinus and use Latin Modern |

The class falls back to Latin Modern with a warning if Libertinus is not
installed; the layout is unchanged.

Title page fields: `\title`, `\subtitle`, `\course`, `\author`,
`\institution`, `\date`.

## Using the environments without the class

`mathnotes-envs.sty` stands on its own, on top of `book`, `report` or
`article`:

```latex
\documentclass{article}
\usepackage{amsmath,amsthm,hyperref}
\usepackage[section]{mathnotes-envs}   % number within sections
```

Options: `chapter` / `section` (which counter resets the numbering),
`italic`, `nonumber`, and `nocleveref` (load `cleveref` yourself, then call
`\mncrefnames` at the end of your preamble).
