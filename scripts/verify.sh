#!/usr/bin/env bash
set -euo pipefail
python3 -m compileall -q app.py
python3 -m unittest discover -s tests -v
curl -fsS http://127.0.0.1:5000/health || true
