#!/usr/bin/env bash
# Prints an environment's version.yaml as key=value lines (for GITHUB_OUTPUT).
set -euo pipefail
file=${1:?version.yaml}
[[ -f "$file" ]] || { echo "nothing is deployed there yet ($file is missing)" >&2; exit 1; }
sed -n -E 's/^(version|chartVersion|repository|digest|sourceSha): "?([^"]*)"?$/\1=\2/p' "$file"
