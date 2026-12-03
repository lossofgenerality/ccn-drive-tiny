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

# web pages of the documents, for GitHub Pages (self-contained)
web() { pandoc -f markdown+hard_line_breaks-yaml_metadata_block-multiline_tables-simple_tables "$1" -s --embed-resources \
  --resource-path=. --css "$CSS" --metadata title="$2" -V title= -o "${1%.md}.html"; }
web ccn-drive-tiny-runbook.md "CCN Drive Tiny: the complete process"
web functional-specification.md "CCN Drive Tiny: functional specification"
web implementation-specification.md "CCN Drive Tiny: implementation specification"
web system-requirements-and-limitations.md "CCN Drive Tiny: system requirements and limitations"
web wolfram-and-notebooks.md "CCN Drive Tiny: the Wolfram side and the notebooks"
web customer-installation-guide.md "CCN Drive: installation and use"

# manual: one PDF per page (links between pages), and all pages in one PDF (links inside it)
MCSS="$DOCS/tools/man.css"
mpdf() {   # $1 markdown, $2 pdf, $3 title, $4 resource dir
  pandoc -f markdown+hard_line_breaks-yaml_metadata_block-multiline_tables-simple_tables "$1" -s --embed-resources \
    --resource-path="$4" --css "$MCSS" --metadata title="$3" -V title= -o /tmp/ccn-man.html
  "$CHROME" --headless --no-sandbox --disable-gpu --no-pdf-header-footer --print-to-pdf="$2" /tmp/ccn-man.html 2>/dev/null
}
# manual as separate HTML pages (self-contained: style and logo inside each page; links between pages)
mkdir -p man/html
cd man/html-src
for f in *.md; do
  t="${f%.md}"; [ "$t" = index ] && t="CCN Drive Tiny manual"
  pandoc -f markdown+hard_line_breaks-yaml_metadata_block-multiline_tables-simple_tables "$f" -s --embed-resources \
    --resource-path=. --css "$MCSS" --metadata title="$t" -V title= -o "../html/${f%.md}.html"
done
cd ../..
mkdir -p man/pdf
cd man/pdf-src
for f in *.md; do mpdf "$f" "../pdf/${f%.md}.pdf" "${f%.md}" .; done
cd ..
python3 "$DOCS/tools/relink_pdfs.py" pdf
cp all.md.src .all.md
mpdf .all.md ../ccn-drive-tiny-manual.pdf "CCN Drive Tiny manual" .
rm -f .all.md
echo built
# the landing page
cd "$DOCS"
pandoc -f markdown-yaml_metadata_block tools/index.md -s --embed-resources --resource-path=. --css "$CSS" \
  --metadata title="CCN Drive Tiny: documentation" -V title= -o index.html
