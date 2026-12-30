# Mathnotes 1.3

## Adding scores to an existing book

Put `mathnotes.cls`, `mathnotes-envs.sty`, and `sectionmetadata.sty` beside the main TeX file. The class loads both packages. The theorem styles and page-breaking code are unchanged from 1.2.

Place one score pair immediately after each numbered section heading and its optional label.

~~~latex
\section{Hilbert's Nullstellensatz}
\label{sec:nullstellensatz}
\sectionmetadata{A3}{V2}
~~~

Authorship and verification are independent. Use A0 through A4 and V0 through V4. The generated outline contains the full legend. To leave only one score blank, use an empty argument such as `\sectionmetadata{}{V2}`. Omitting the whole command leaves both scores blank. Missing and invalid scores produce a warning with the section number and title. The Markdown shows an em dash in each affected cell. If you supply two pairs for a section, the first pair wins.

## Building the example

Compile from this directory using pdfLaTeX. Two passes resolve the table of contents and references.

~~~sh
pdflatex main.tex
pdflatex main.tex
~~~

A full build writes `main-outline.md` alongside the other build outputs. For another root file the name follows the job name. Commit the generated Markdown to GitHub if you want it visible in the repository. A full build replaces it, so edit your scores in the section files.

The two chapter files use `\include` and each chapter reads its sections with `\input`. The demonstration scores are fictional examples of the notation. They do not certify human verification or describe the production of the sample text. Section 2.4 deliberately omits both scores to demonstrate the warning and placeholders.

After the first full build, uncomment `\includeonly{chapters/maps}` in the preamble to compile the second chapter alone. While `\includeonly` is active, the Markdown file is never opened for writing. Run another full build to refresh it. A selective build in a clean directory cannot reconstruct an outline that does not yet exist. The usual `\nofiles` switch also suppresses output.

## Headings and math

The outline uses the full printed heading even when a shorter heading appears in the contents. Only numbered sections receive rows. The package reads the numbering decision from the class's `titlesec` formatting code. A project that replaces this code may need a different heading hook.

The converter handles inline math in dollar signs or `\(...\)`, uses the typeset branch of a top-level `\texorpdfstring` command, escapes text pipes for Markdown, and represents mathematical bars with `\vert` and `\Vert`. Use standard math commands in titles for GitHub rendering. Arbitrary private macros and complex text formatting are preserved as TeX where possible and may appear literally. If a custom pdfTeX installation writes accented letters or em dashes as caret sequences, use `pdflatex -8bit main.tex`.

## Checks

For a separate warning test, run `pdflatex tests/validation.tex` from this directory. It deliberately supplies incomplete, invalid, reversed, duplicate and misplaced scores. It also exercises starred headings, an appendix, accented text, pipes and mathematical titles.

The five-page example matched both an unscored build and version 1.2 in rendered pixels at 108 dpi, word coordinates, link targets, bookmarks, contents entries and labels. A selective build preserved the full outline byte for byte, including after a score change. The following full build included the change. Another 109 pages of theorem, proof, list, heading and spacing comparisons matched version 1.2.
