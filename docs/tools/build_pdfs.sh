#!/bin/bash
# Builds the PDFs of CCN Drive Tiny's documents (pandoc + headless Chrome).
# (c) Computational Classnotes - CC BY-NC-SA 4.0
set -e
DOCS="$(cd "$(dirname "$0")/.." && pwd)"
CSS="$DOCS/tools/doc.css"
CHROME="${CHROME:-google-chrome}"
pdf() {   # $1 markdown, $2 pdf, $3 title, $4 resource dir
  pandoc -f markdown+hard_line_breaks-yaml_metadata_block-multiline_tables-simple_tables "$1" -s --embed-resources --resource-path="$4" --css "$CSS" \
    --metadata title="$3" -V title= -o /tmp/ccn-doc.html
  "$CHROME" --headless --no-sandbox --disable-gpu --no-pdf-header-footer --print-to-pdf="$2" /tmp/ccn-doc.html 2>/dev/null
}
cd "$DOCS"
pdf ccn-drive-tiny-runbook.md ccn-drive-tiny-runbook.pdf "CCN Drive Tiny: the complete process" .
pdf functional-specification.md functional-specification.pdf "CCN Drive Tiny: functional specification" .
pdf implementation-specification.md implementation-specification.pdf "CCN Drive Tiny: implementation specification" .
pdf system-requirements-and-limitations.md system-requirements-and-limitations.pdf "CCN Drive Tiny: system requirements and limitations" .
pdf wolfram-and-notebooks.md wolfram-and-notebooks.pdf "CCN Drive Tiny: the Wolfram side and the notebooks" .
pdf customer-installation-guide.md customer-installation-guide.pdf "CCN Drive: installation and use" .

# manual: one PDF per page, and all pages in one PDF, each on its own page
mkdir -p man/pdf
cd man
for f in *.md; do
  [ "$f" = index.md ] && continue
  pdf "$f" "pdf/${f%.md}.pdf" "${f%.md}" .
done
{
  cat index.md
  for f in $(grep -o '([^)]*\.md)' index.md | tr -d '()'); do
    printf '\n\n<div style="page-break-before: always"></div>\n\n'
    cat "$f"
  done
} > /tmp/ccn-man-all.md
cp /tmp/ccn-man-all.md ./.all.md
pdf .all.md ../ccn-drive-tiny-manual.pdf "CCN Drive Tiny manual" .
rm -f ./.all.md
echo built
