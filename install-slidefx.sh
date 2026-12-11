#!/usr/bin/env bash

set -euo pipefail

REPO="https://github.com/dhanush777x/bspwm-slidefx.git"
COMMIT="6868e7a82b019af1824b2167ca03a240fde0d03b"
DEST="$HOME/.local/src/bspwm-slidefx"

mkdir -p "$HOME/.local/src"

if [[ ! -d "$DEST" ]]; then
    git clone "$REPO" "$DEST"
fi

cd "$DEST"

git checkout "$COMMIT"
make install

echo "bspwm-slidefx instalado com sucesso!"
