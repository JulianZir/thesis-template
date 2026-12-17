#!/bin/sh
# Compiles the thesis in a temporary folder and writes paper/main.pdf and .cache/main.log.
#   sh tools/compile.sh          tables, figures and numbers from paper/
#   sh tools/compile.sh --fake   tables, figures and numbers of the last run on synthetic data
# Uses biber as Overleaf does. Where biber does not run (e.g. in Claude's sandbox), bibtex does the same job.
set -e
cd "$(git rev-parse --show-toplevel 2> /dev/null || pwd)"
root=$(pwd)
build=$(mktemp -d "${TMPDIR:-/tmp}/thesis.XXXXXX")
trap 'rm -rf "$build"' EXIT
cp -R paper/. "$build"
[ "$1" = "--fake" ] && cp -R output/fake/. "$build"
mkdir -p .cache
cd "$build"

run() {
  pdflatex -interaction=nonstopmode -halt-on-error -jobname=main "\\def\\bibbackend{$1}\\input{main}" > run.txt ||
    { cp main.log "$root/.cache/main.log"; grep -A 3 '^!' main.log; exit 1; }
}
run biber
if biber main > biber.txt 2>&1; then backend=biber
else
  backend=bibtex
  rm -f main.aux main.bcf main.bbl
  run bibtex
  bibtex main > bibtex.txt || true
fi
run $backend; run $backend; run $backend

cp main.pdf "$root/paper/main.pdf"
cp main.log "$root/.cache/main.log"
echo "Done: paper/main.pdf (bibliography with $backend)"
grep -E "undefined|multiply defined" main.log | sort -u || true
