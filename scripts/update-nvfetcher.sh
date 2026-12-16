#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

shopt -s nullglob
configs=(nvfetcher/*.toml)

if ((${#configs[@]} == 0)); then
  echo "No nvfetcher configs found under nvfetcher/" >&2
  exit 1
fi

nvfetcher="$(nix-build '<nixpkgs>' -A nvfetcher --no-out-link)"
for config in "${configs[@]}"; do
  unit="${config#nvfetcher/}"
  "$nvfetcher/bin/nvfetcher" -v --keep-going -c "$config" -o "generated/${unit%.toml}"
done
