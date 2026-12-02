<img src="ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive Tiny: the documentation

*Version 1.0a2, 2 December 2026. Each document is here in Markdown and in PDF.*

| Document | For | Files |
|---|---|---|
| **Customer installation guide** (Mac and Windows) | customers | `customer-installation-guide.md`, `.pdf` |
| **Functional specification** | CCN | `functional-specification.md`, `.pdf` |
| **Implementation specification** (with diagrams) | CCN | `implementation-specification.md`, `.pdf` |
| **Manual**, one page per function, script, web call and file | CCN | `man/*.md`, `man/pdf/*.pdf`; all in one: `ccn-drive-tiny-manual.pdf`; index: `man/index.md` |
| **System requirements and limitations** | CCN and customers | `system-requirements-and-limitations.md`, `.pdf` |
| **The Wolfram side and the notebooks** | the owner | `wolfram-and-notebooks.md`, `.pdf` |
| **Runbook**: the complete process, to repeat it | the owner | `ccn-drive-tiny-runbook.md`, `.pdf` |
| Diagrams | all | `diagrams/*.svg` |
| Screenshots (Mac, 2 December 2026) | all | `screenshots/*.png` |

The notebooks: `ff_drivekernel.nb` and `notebook_ccn.nb`, in `/Volumes/Seagate Portable Drive/noor/ccn-drive-tiny/` and in `kernel/`.

To rebuild the manual pages and the PDFs: `python3 docs/tools/make_man.py && bash docs/tools/build_pdfs.sh`.

---
© Computational Classnotes · CC BY-NC-SA 4.0
