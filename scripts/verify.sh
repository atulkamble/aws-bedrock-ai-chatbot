#!/usr/bin/env bash
set -euo pipefail
python -m compileall -q app.py
python -m unittest discover -s tests -v
if [[ "${1:-}" == "--health" ]]; then
  curl -fsS http://127.0.0.1:5000/health
  echo
fi
