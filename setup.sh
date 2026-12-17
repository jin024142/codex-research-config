#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
dest="${HOME:?}/.agents/skills"
mkdir -p "$dest"

found=0
for skill in "$root"/skills/*; do
    [[ -f "$skill/SKILL.md" ]] || continue
    found=1
    target="$dest/${skill##*/}"
    if [[ -L "$target" && "$target" -ef "$skill" ]]; then
        echo "Already linked: $target"
    elif [[ -e "$target" || -L "$target" ]]; then
        echo "Skipped existing path: $target" >&2
    else
        ln -s "$skill" "$target"
        echo "Linked: $target"
    fi
done
if (( ! found )); then
    echo "No skills found in $root/skills"
fi
