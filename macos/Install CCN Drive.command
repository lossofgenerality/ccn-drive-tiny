#!/bin/bash
# CCN Drive Tiny, macOS: double-click to install (opens Terminal and runs install.sh from this folder).
# © Computational Classnotes · CC BY-NC-SA 4.0
cd "$(dirname "$0")" || exit 1
bash ./install.sh
echo
read -r -p "Press Return to close this window." _
