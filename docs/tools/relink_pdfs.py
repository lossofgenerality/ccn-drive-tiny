#!/usr/bin/env python3
"""Makes the links between the separate manual PDFs relative (GoToR to the sibling PDF), so they
work wherever the folder is copied. Chrome writes them as absolute file:// addresses.
Usage: python3 relink_pdfs.py docs/man/pdf
(c) Computational Classnotes - CC BY-NC-SA 4.0
"""
import os, sys
from urllib.parse import unquote
from pypdf import PdfReader, PdfWriter
from pypdf.generic import NameObject, DictionaryObject, TextStringObject, ArrayObject, NumberObject

folder = sys.argv[1]
names = set(os.listdir(folder))
changed = 0
for fn in sorted(names):
    if not fn.endswith(".pdf"):
        continue
    path = os.path.join(folder, fn)
    r = PdfReader(path)
    w = PdfWriter(clone_from=r)
    for page in w.pages:
        for a in page.get("/Annots", []) or []:
            a = a.get_object()
            act = a.get("/A")
            if not act:
                continue
            act = act.get_object()
            uri = act.get("/URI")
            if not uri or not str(uri).startswith("file://"):
                continue
            target = os.path.basename(unquote(str(uri)))
            if target in names:
                a[NameObject("/A")] = DictionaryObject({
                    NameObject("/S"): NameObject("/GoToR"),
                    NameObject("/F"): TextStringObject(target),
                    NameObject("/D"): ArrayObject([NumberObject(0), NameObject("/Fit")]),
                })
                changed += 1
    with open(path, "wb") as f:
        w.write(f)
print("links made relative:", changed)
