#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"
if [ -d "$SCRIPT_DIR/src" ]; then
  HERE="$SCRIPT_DIR"
else
  HERE="$(cd "$SCRIPT_DIR/.." && pwd -P)"
fi

PYTHON_BIN="$HERE/.venv/bin/python3"
if [ ! -x "$PYTHON_BIN" ]; then
  if command -v python3 >/dev/null 2>&1; then
    PYTHON_BIN="$(command -v python3)"
  else
    echo "HX Edit Unbound is not set up yet. Run ./macos/setup-macos.sh first." >&2
    exit 1
  fi
fi

LAUNCHER="$HERE/src/workbench_demo.py"
if [ ! -f "$LAUNCHER" ]; then
  echo "Workbench demo launcher was not found: $LAUNCHER" >&2
  exit 1
fi

ARGS=("$LAUNCHER")
HAS_RES=0
for arg in "$@"; do
  if [ "$arg" = "--resources" ]; then
    HAS_RES=1
  fi
  ARGS+=("$arg")
done

if [ "$HAS_RES" -eq 0 ]; then
  if [ -f "/Applications/Line6/HX Edit.app/Contents/Resources/HelixModelDefs.bin" ]; then
    ARGS+=("--resources" "/Applications/Line6/HX Edit.app/Contents/Resources")
  elif [ -f "$HOME/Applications/Line6/HX Edit.app/Contents/Resources/HelixModelDefs.bin" ]; then
    ARGS+=("--resources" "$HOME/Applications/Line6/HX Edit.app/Contents/Resources")
  fi
fi

export PYTHONPATH="$HERE/src${PYTHONPATH:+:$PYTHONPATH}"
exec "$PYTHON_BIN" "${ARGS[@]}"
