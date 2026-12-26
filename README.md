# Inkstone

Inkstone is a native macOS app for learning LaTeX by writing complete documents. Its eight-day course pairs short explanations with a blank editor and a PDF preview. Each new coding attempt starts from scratch. Unfinished drafts resume locally.

## Build and run

Use a Mac with the Xcode Command Line Tools and [BasicTeX or MacTeX](https://www.tug.org/mactex/). The build has been tested on Apple silicon with macOS 26 and Swift 6.3.

```sh
git clone https://github.com/toktokfly/Inkstone.git
cd Inkstone
./build.sh
open build/Inkstone.app
```

The build script compiles the Swift sources, generates the eight-page reference PDF, assembles the app, and signs it locally. The repository contains no TeX distribution. Inkstone looks for pdflatex in /Library/TeX/texbin, /opt/homebrew/bin and /usr/local/bin. To use a different installation, launch the executable with an absolute path.

```sh
INKSTONE_PDFLATEX=/path/to/pdflatex ./build/Inkstone.app/Contents/MacOS/Inkstone
```

Run `./test.sh` to build the app, check the course structure and compile all 24 lesson examples. This requires a working pdfLaTeX installation with the packages used by the lessons.

## Study plan

| Day | Focus |
| --- | --- |
| 1 | Document boundaries, paragraphs, special characters and type styles |
| 2 | Titles, headings, contents and nested lists |
| 3 | Inline and display math, indices, fractions and roots |
| 4 | Sums, integrals, alignment, matrices and cases |
| 5 | Tables, figures, labels and references |
| 6 | Layout, packages, custom commands and proofs |
| 7 | Links, citations and debugging |
| 8 | A short article, a lab note and a final report |

Start with **Warm-up** to revisit earlier skills. Work through the slides one at a time and use **Day summary** to look up syntax. **Extra practice** offers longer writing tasks. Each daily exam has two concept questions and a coding task, with feedback after submission. **Redo code** opens an unscored retry.

The course includes 97 slides and 32 warm-up steps. The December dates are labels. You can start any day.

## How it works

- SwiftUI and AppKit provide the interface and editor. PDFKit displays the compiled page.
- The app runs pdfLaTeX twice in a temporary directory with shell escape disabled. Use trusted source only. Each compilation starts without external images or bibliography files.
- Progress, drafts and exam history are stored locally in macOS preferences. Learners can export source and PDFs.
- The checker uses local rules and real compilation. It can miss equivalent syntax and cannot assess mathematical reasoning. The grading rules ship with the app, so the exams are for self-study.
- The lessons draw on [LearnLaTeX](https://www.learnlatex.org/en/) and [Overleaf’s introduction](https://www.overleaf.com/learn/latex/Learn_LaTeX_in_30_minutes).
