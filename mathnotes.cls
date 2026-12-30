%%
%% mathnotes.cls -- a modern class for mathematical course notes
%% ---------------------------------------------------------------------------
%% Somewhere between lecture notes and a textbook: chapters for the main
%% topics, sections for the subtopics, a single shared counter for every
%% theorem-like environment, and colour-coded environments with a rule on
%% the left.
%%
%% The theorem environments themselves live in mathnotes-envs.sty, which this
%% class loads for you. Blocks up to ten lines prefer an even split.
%% A short block can use three lines per side when four would not fit.
%% Longer blocks fill the page while reserving four lines at the end.
%% To change the defaults in your preamble (measured in body lines):
%%   \renewcommand{\mnminlines}{4}       preferred minimum
%%   \renewcommand{\mnbalancelines}{10}  balance blocks up to this height
%%
%% Compile with pdfLaTeX (twice, for cross-references and the table of
%% contents).  Overleaf-compatible; no shell-escape, no external tools.
%%
%% Optional section scores go immediately after \section and its \label:
%%   \sectionmetadata{A3}{V2}
%% A full build writes <jobname>-outline.md. Selective builds leave it alone.
%%
%% Class options
%% -------------
%%   10pt / 11pt / 12pt   base size                      (default 11pt)
%%   letterpaper/a4paper  paper size                     (default letterpaper)
%%   oneside / twoside    page layout                    (default oneside)
%%   openany / openright  chapters start on any/odd page (default openany)
%%   libertinus / nofont  font setup                     (default libertinus)
%%   parskip              blank line between paragraphs instead of indenting
%%   mathscr              load a calligraphic \mathscr alphabet
%%   italic               italic bodies for theorem/lemma/proposition/...
%%   runinhead            body runs on from the name instead of starting on a
%%                        new line                      (default: breakhead)
%%   hidelinks            black links, for printing
%%
%% Version 1.3, 2026/12/30.  Public domain / CC0 -- do what you like with it.
%%

\NeedsTeXFormat{LaTeX2e}[2020/10/01]
\ProvidesClass{mathnotes}[2026/12/30 v1.3 Modern mathematical course notes]

\RequirePackage{etoolbox}

% ---------------------------------------------------------------------------
% 1.  Class options
% ---------------------------------------------------------------------------

\newif\ifmn@libertinus \mn@libertinustrue
\newif\ifmn@mathscr    \mn@mathscrfalse
\newif\ifmn@twoside    \mn@twosidefalse
\newif\ifmn@openright  \mn@openrightfalse
\newif\ifmn@parskip    \mn@parskipfalse
\newif\ifmn@hidelinks  \mn@hidelinksfalse

\def\mn@paper{letterpaper}
\def\mn@ptsize{11pt}

\DeclareOption{libertinus}{\mn@libertinustrue}
\DeclareOption{nofont}{\mn@libertinusfalse}
\DeclareOption{mathscr}{\mn@mathscrtrue}
\DeclareOption{parskip}{\mn@parskiptrue}
\DeclareOption{hidelinks}{\mn@hidelinkstrue}
\DeclareOption{oneside}{\mn@twosidefalse}
\DeclareOption{twoside}{\mn@twosidetrue}
\DeclareOption{openany}{\mn@openrightfalse}
\DeclareOption{openright}{\mn@openrighttrue}
\DeclareOption{letterpaper}{\def\mn@paper{letterpaper}}
\DeclareOption{a4paper}{\def\mn@paper{a4paper}}
\DeclareOption{10pt}{\def\mn@ptsize{10pt}}
\DeclareOption{11pt}{\def\mn@ptsize{11pt}}
\DeclareOption{12pt}{\def\mn@ptsize{12pt}}
% These belong to mathnotes-envs; pass them straight through.
\DeclareOption{italic}{\PassOptionsToPackage{italic}{mathnotes-envs}}
\DeclareOption{runinhead}{\PassOptionsToPackage{runinhead}{mathnotes-envs}}
\DeclareOption{breakhead}{\PassOptionsToPackage{breakhead}{mathnotes-envs}}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{book}}
\ProcessOptions\relax

\PassOptionsToClass{\mn@ptsize}{book}
\ifmn@twoside \PassOptionsToClass{twoside}{book}
\else         \PassOptionsToClass{oneside}{book}\fi
\ifmn@openright \PassOptionsToClass{openright}{book}
\else           \PassOptionsToClass{openany}{book}\fi

\LoadClass{book}

% Requested early, so that whoever loads xcolor first gets these options.
\PassOptionsToPackage{dvipsnames,svgnames,table}{xcolor}

% ---------------------------------------------------------------------------
% 2.  Encoding, maths and fonts
% ---------------------------------------------------------------------------

\RequirePackage{iftex}
\ifPDFTeX
  \RequirePackage[T1]{fontenc}
  \RequirePackage[utf8]{inputenc}
\fi

\RequirePackage{mathtools}   % loads amsmath
\RequirePackage{amsthm}      % must precede libertinust1math's `amsthm' option

\newif\ifmn@amssymb   \mn@amssymbtrue
\newif\ifmn@scalable  \mn@scalablefalse  % are the text fonts outline fonts?

\ifmn@libertinus
  \IfFileExists{libertinus.sty}{%
    % The option is passed rather than given at load time, in case some
    % version of `libertinus' pulls in libertinust1math by itself.
    \PassOptionsToPackage{amsthm}{libertinust1math}%
    \RequirePackage{libertinus}%
    \mn@scalabletrue
    \IfFileExists{libertinust1math.sty}{\RequirePackage{libertinust1math}}{}%
    % libertinust1math already provides the AMS symbols.
    \@ifpackageloaded{libertinust1math}{\mn@amssymbfalse}{}%
  }{%
    \ClassWarningNoLine{mathnotes}{%
      Font package `libertinus' not found -- falling back to Latin\MessageBreak
      Modern.  Install `libertinus-type1' and `libertinust1math'\MessageBreak
      (both are on Overleaf), or pass the `nofont' class option%
    }%
    \IfFileExists{lmodern.sty}{\RequirePackage{lmodern}\mn@scalabletrue}{}%
  }
\else
  \IfFileExists{lmodern.sty}{\RequirePackage{lmodern}\mn@scalabletrue}{}%
\fi

\ifmn@amssymb \RequirePackage{amssymb}\fi

% A script alphabet for \mathscr.  mathrsfs is the most widely installed one;
% for a different script swap in, say, \usepackage[scr=boondoxo]{mathalpha}.
\ifmn@mathscr
  \IfFileExists{mathrsfs.sty}{\RequirePackage{mathrsfs}}{%
    \IfFileExists{mathalpha.sty}{\RequirePackage[scr=rsfso]{mathalpha}}{%
      \ClassWarningNoLine{mathnotes}{%
        No script alphabet found, so \string\mathscr\space is unavailable}}}
\fi

% ---------------------------------------------------------------------------
% 3.  Colours
% ---------------------------------------------------------------------------
% Structural colours.  The environment colours (mnResult, mnDefn, ...) are
% defined in mathnotes-envs.sty.  Recolour anything with \colorlet in your
% preamble, e.g.  \colorlet{mnAccent}{purple}

\RequirePackage{xcolor}

\definecolor{mnAccent}{HTML}{1F5AA6}   % headings, numbers, links
\definecolor{mnInk}{HTML}{16191D}      % body text and heading titles
\definecolor{mnMuted}{HTML}{6B7280}    % running heads, captions, folios
\definecolor{mnRule}{HTML}{D8DEE6}     % hairlines

% ---------------------------------------------------------------------------
% 4.  Page geometry -- a classic, centred text block
% ---------------------------------------------------------------------------

\ifdefstring{\mn@paper}{a4paper}
  {\def\mn@tw{140mm}\def\mn@th{212mm}}
  {\def\mn@tw{5.6in}\def\mn@th{8.4in}}

\ifmn@twoside
  \RequirePackage[\mn@paper,textwidth=\mn@tw,textheight=\mn@th,
                  hmarginratio=3:4,vmarginratio=4:5,
                  marginparwidth=0.75in,marginparsep=10pt,
                  headheight=14pt,headsep=16pt,footskip=28pt]{geometry}
\else
  \RequirePackage[\mn@paper,textwidth=\mn@tw,textheight=\mn@th,
                  hmarginratio=1:1,vmarginratio=4:5,
                  marginparwidth=0.75in,marginparsep=10pt,
                  headheight=14pt,headsep=16pt,footskip=28pt]{geometry}
\fi

% ---------------------------------------------------------------------------
% 5.  General typography
% ---------------------------------------------------------------------------

% Font expansion needs outline fonts; protrusion is always safe.
\ifmn@scalable
  \RequirePackage{microtype}
\else
  \RequirePackage[expansion=false]{microtype}
\fi
\RequirePackage{graphicx}
\RequirePackage{booktabs}
\RequirePackage{enumitem}
\RequirePackage[font=small,labelfont={sf,bf},labelsep=period,
                skip=8pt,justification=centering]{caption}

\setlist{topsep=4pt,itemsep=3pt,parsep=0pt,partopsep=0pt,leftmargin=*}
\setlist[enumerate,1]{label=(\roman*)}
\setlist[enumerate,2]{label=(\alph*)}
\setlist[itemize,1]{label=\textbullet}

\ifmn@parskip
  \setlength{\parindent}{0pt}
  \setlength{\parskip}{0.55\baselineskip plus 2pt minus 1pt}
\else
  \setlength{\parindent}{1.2em}
  \setlength{\parskip}{0pt plus 1pt}
\fi

\linespread{1.06}                       % a touch of extra leading
\setlength{\emergencystretch}{2em}      % long inline maths in a narrow measure
\color{mnInk}
\AtBeginDocument{\color{mnInk}}

\setcounter{secnumdepth}{3}
\setcounter{tocdepth}{2}
\numberwithin{equation}{chapter}

% Slightly roomier display maths.
\setlength{\abovedisplayskip}{10pt plus 3pt minus 3pt}
\setlength{\belowdisplayskip}{10pt plus 3pt minus 3pt}
\setlength{\abovedisplayshortskip}{4pt plus 3pt}
\setlength{\belowdisplayshortskip}{7pt plus 3pt minus 3pt}

% Letterspacing, if microtype can do it (pdfTeX/LuaTeX).
\newcommand{\mnls}[1]{#1}
\@ifundefined{textls}{}{\renewcommand{\mnls}[1]{\textls[70]{#1}}}

% ---------------------------------------------------------------------------
% 6.  Headings
% ---------------------------------------------------------------------------

\RequirePackage{titlesec}
\RequirePackage{needspace}
% titlesec uses these break hooks only before a free-standing heading,
% so successive headings retain the usual no-break connection.
\newcommand{\sectionbreak}{\Needspace{6\baselineskip}\addpenalty{\@secpenalty}}
\newcommand{\subsectionbreak}{\Needspace{6\baselineskip}\addpenalty{\@secpenalty}}
\RequirePackage{titletoc}

\newcommand{\mnheadfont}{\sffamily}

% -- chapters ---------------------------------------------------------------
\titleformat{\chapter}[display]
  {\normalfont\mnheadfont}
  {\normalfont\mnheadfont\bfseries\footnotesize\color{mnAccent}%
     \mnls{\MakeUppercase{\chaptertitlename\ \thechapter}}}
  {10pt}
  {\bfseries\Huge\color{mnInk}}
  [\vspace{7pt}{\color{mnAccent}\titlerule[1.1pt]}]

\titleformat{name=\chapter,numberless}[display]
  {\normalfont\mnheadfont}
  {}
  {0pt}
  {\bfseries\Huge\color{mnInk}}
  [\vspace{7pt}{\color{mnAccent}\titlerule[1.1pt]}]

\titlespacing*{\chapter}{0pt}{6pt}{30pt}
\titlespacing*{name=\chapter,numberless}{0pt}{6pt}{30pt}

% -- sections ---------------------------------------------------------------
\titleformat{\section}
  {\normalfont\mnheadfont\bfseries\Large\color{mnInk}\ifvmode\nobreak\fi}
  {\color{mnAccent}\thesection}{0.7em}{}
\titlespacing*{\section}{0pt}{24pt plus 5pt minus 3pt}{9pt}

\titleformat{\subsection}
  {\normalfont\mnheadfont\bfseries\large\color{mnInk}\ifvmode\nobreak\fi}
  {\color{mnAccent}\thesubsection}{0.65em}{}
\titlespacing*{\subsection}{0pt}{18pt plus 4pt minus 2pt}{7pt}

\titleformat{\subsubsection}[runin]
  {\normalfont\mnheadfont\bfseries\normalsize\color{mnInk}}
  {\color{mnAccent}\thesubsubsection}{0.6em}{}[.]
\titlespacing*{\subsubsection}{0pt}{13pt plus 3pt minus 2pt}{0.6em}

\titleformat{\paragraph}[runin]
  {\normalfont\mnheadfont\bfseries\normalsize\color{mnInk}}
  {}{0pt}{}[.]
\titlespacing*{\paragraph}{0pt}{11pt plus 2pt minus 1pt}{0.55em}

% ---------------------------------------------------------------------------
% 7.  Running heads and folios
% ---------------------------------------------------------------------------

\RequirePackage{fancyhdr}

\renewcommand{\chaptermark}[1]{%
  \markboth{\ifnum\value{secnumdepth}>\m@ne
              \if@mainmatter \thechapter.\enspace \fi\fi #1}{}}
\renewcommand{\sectionmark}[1]{%
  \markright{\ifnum\value{secnumdepth}>\z@ \thesection\enspace \fi #1}}

\newcommand{\mn@run}[1]{{\mnheadfont\footnotesize\color{mnMuted}#1}}
\newcommand{\mn@folio}[1]{{\mnheadfont\footnotesize\bfseries\color{mnInk}#1}}

\renewcommand{\headrule}{%
  {\color{mnRule}\hrule height\headrulewidth width\headwidth}%
  \vskip-\headrulewidth}
\renewcommand{\headrulewidth}{0.4pt}
\renewcommand{\footrulewidth}{0pt}

\pagestyle{fancy}
\fancyhf{}
\ifmn@twoside
  \fancyhead[LE]{\mn@folio{\thepage}\hspace{1em}\mn@run{\nouppercase{\leftmark}}}
  \fancyhead[RO]{\mn@run{\nouppercase{\rightmark}}\hspace{1em}\mn@folio{\thepage}}
\else
  \fancyhead[L]{\mn@run{\nouppercase{\leftmark}}}
  \fancyhead[R]{\mn@folio{\thepage}}
\fi

\fancypagestyle{plain}{%
  \fancyhf{}%
  \renewcommand{\headrulewidth}{0pt}%
  \fancyfoot[C]{{\mnheadfont\footnotesize\color{mnMuted}\thepage}}%
}

% Blank versos inserted before a chapter should be genuinely blank.
\renewcommand{\cleardoublepage}{%
  \clearpage
  \if@twoside
    \ifodd\c@page\else
      \hbox{}\thispagestyle{empty}\newpage
      \if@twocolumn\hbox{}\newpage\fi
    \fi
  \fi}

% ---------------------------------------------------------------------------
% 8.  Table of contents
% ---------------------------------------------------------------------------

\renewcommand{\contentsname}{Contents}

\titlecontents{chapter}[0em]
  {\addvspace{14pt}\normalfont\mnheadfont\bfseries\large\color{mnInk}}
  {\color{mnAccent}\makebox[1.9em][l]{\thecontentslabel}}
  {}
  {\normalfont\mnheadfont\normalsize\color{mnMuted}\hfill\contentspage}

\titlecontents{section}[1.9em]
  {\addvspace{3pt}\normalfont\small}
  {{\color{mnMuted}\contentslabel{2.3em}}}
  {}
  {\normalfont\small\color{mnMuted}\titlerule*[0.8pc]{\textperiodcentered}\contentspage}

\titlecontents{subsection}[4.2em]
  {\addvspace{1pt}\normalfont\footnotesize}
  {{\color{mnMuted}\contentslabel{2.6em}}}
  {}
  {\normalfont\footnotesize\color{mnMuted}\titlerule*[0.8pc]{\textperiodcentered}\contentspage}

% ---------------------------------------------------------------------------
% 9.  Title page
% ---------------------------------------------------------------------------

\newcommand{\mn@subtitle}{}
\newcommand{\mn@course}{}
\newcommand{\mn@institution}{}
\newcommand{\subtitle}[1]{\renewcommand{\mn@subtitle}{#1}}
\newcommand{\course}[1]{\renewcommand{\mn@course}{#1}}
\newcommand{\institution}[1]{\renewcommand{\mn@institution}{#1}}

\renewcommand{\maketitle}{%
  \cleardoublepage
  \thispagestyle{empty}%
  \begingroup
    \raggedright
    \parindent=0pt \parskip=0pt
    \vspace*{0.15\textheight}%
    \ifdefempty{\mn@course}{}{%
      {\mnheadfont\bfseries\normalsize\color{mnAccent}%
        \mnls{\MakeUppercase{\mn@course}}\par}%
      \vspace{14pt}%
    }%
    {\mnheadfont\bfseries\fontsize{32}{38}\selectfont\color{mnInk}\@title\par}%
    \ifdefempty{\mn@subtitle}{}{%
      \vspace{10pt}%
      {\mnheadfont\mdseries\LARGE\color{mnMuted}\mn@subtitle\par}%
    }%
    \vspace{22pt}%
    {\color{mnAccent}\rule{4.5em}{1.6pt}}\par
    \vspace{24pt}%
    {\mnheadfont\large\color{mnInk}\@author\par}%
    \ifdefempty{\mn@institution}{}{%
      \vspace{5pt}{\mnheadfont\normalsize\color{mnMuted}\mn@institution\par}}%
    \vspace{9pt}%
    {\mnheadfont\normalsize\color{mnMuted}\@date\par}%
    \vfill\null
  \endgroup
  \clearpage
}

% ---------------------------------------------------------------------------
% 10.  Links
% ---------------------------------------------------------------------------

\RequirePackage{hyperref}
\ifmn@hidelinks
  \hypersetup{hidelinks}
\else
  \hypersetup{colorlinks=true,linkcolor=mnAccent,citecolor=mnAccent,
              urlcolor=mnAccent,filecolor=mnAccent}
\fi
\hypersetup{linktoc=all,breaklinks=true,bookmarksnumbered=true,
            bookmarksopen=true,bookmarksopenlevel=1,
            pdfencoding=auto,psdextra}
\RequirePackage{bookmark}
\urlstyle{same}

% Keep the contents list readable: entries stay clickable, but they are set in
% the text colour rather than the link colour.
\let\mn@tableofcontents\tableofcontents
\renewcommand{\tableofcontents}{%
  \begingroup\hypersetup{linkcolor=mnInk}\mn@tableofcontents\endgroup}

% ---------------------------------------------------------------------------
% 11.  The environments
% ---------------------------------------------------------------------------

% mathnotes-envs loads cleveref itself, at the very end of the preamble (so it
% lands after hyperref, amsthm, every \newtheorem, and your own \usepackage
% lines) and registers a name for each environment.  Add the structural ones
% here, in a hook registered afterwards so that cleveref already exists.
\RequirePackage{mathnotes-envs}
\RequirePackage{sectionmetadata}

\AtEndPreamble{%
  \@ifpackageloaded{cleveref}{%
    \crefname{equation}{}{}%
    \creflabelformat{equation}{(#2#1#3)}%
    \crefname{chapter}{Chapter}{Chapters}%
    \crefname{section}{Section}{Sections}%
    \crefname{figure}{Figure}{Figures}%
    \crefname{table}{Table}{Tables}%
  }{}%
}

\endinput
