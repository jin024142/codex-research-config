#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
dest="${HOME:?}/.agents/skills"
mkdir -p "$dest"

failures=0
# Install shared user-level instructions even if a later skill download fails.
if ! python3 "$root/scripts/install-global-agents.py" "$root/AGENTS.md"; then
    failures=$((failures + 1))
fi

# Fetch the exact third-party revisions recorded in this repository.
git -C "$root" submodule update --init --depth 1 --checkout -- \
    vendor/academic-research-skills-codex \
    vendor/nature-skills \
    vendor/supervisor-skills

installed=0
marker_name=".codex-research-config-source"

install_external() {
    local skill="$1" source_id="$2" revision="$3"
    local name target marker expected stage legacy
    name="${skill##*/}"
    target="$dest/$name"
    marker="$target/$marker_name"
    expected="$source_id@$revision"
    legacy="$HOME/.codex/skills/$name"

    if [[ ! -f "$skill/SKILL.md" ]]; then
        echo "Missing SKILL.md: $skill" >&2
        failures=$((failures + 1))
        return
    fi

    # Do not register the same skill under both global discovery roots.
    if [[ ( -e "$legacy" || -L "$legacy" ) && ! "$legacy" -ef "$target" ]]; then
        echo "Conflict (existing legacy install, not changed): $legacy" >&2
        failures=$((failures + 1))
        return
    fi

    if [[ -e "$target" || -L "$target" ]]; then
        if [[ ! -L "$target" && -f "$target/SKILL.md" && -f "$marker" && "$(cat -- "$marker")" == "$expected" ]]; then
            echo "Already installed: $name"
            installed=$((installed + 1))
        else
            echo "Conflict (existing path, not changed): $target" >&2
            echo "Review or back up that installation before rerunning setup." >&2
            failures=$((failures + 1))
        fi
        return
    fi

    stage="$(mktemp -d "$dest/.research-skill.XXXXXXXX")"
    if ! cp -a -- "$skill/." "$stage/" || ! printf '%s\n' "$expected" > "$stage/$marker_name" || ! mv -T -- "$stage" "$target"; then
        rm -rf -- "$stage"
        echo "Installation failed: $name" >&2
        failures=$((failures + 1))
        return
    fi
    echo "Installed: $name"
    installed=$((installed + 1))
}

ars="$root/vendor/academic-research-skills-codex"
nature="$root/vendor/nature-skills"
supervisor="$root/vendor/supervisor-skills"

ars_rev="$(git -C "$ars" rev-parse HEAD)"
nature_rev="$(git -C "$nature" rev-parse HEAD)"
supervisor_rev="$(git -C "$supervisor" rev-parse HEAD)"

install_external "$ars/skills/academic-research-suite" "Imbad0202/academic-research-skills-codex" "$ars_rev"

# Install the Nature shared support package alongside all Nature skills.
for skill in "$nature"/skills/nature-*; do
    install_external "$skill" "Yuan1z0825/nature-skills" "$nature_rev"
done

# Install the core Supervisor skills (not optional third-party extensions).
for skill in "$supervisor"/skills/*; do
    [[ -d "$skill" ]] || continue
    install_external "$skill" "HKUSTDial/Supervisor-Skills" "$supervisor_rev"
done

# Preserve the existing behavior for locally authored skills.
for skill in "$root"/skills/*; do
    [[ -f "$skill/SKILL.md" ]] || continue
    target="$dest/${skill##*/}"
    if [[ -L "$target" && "$target" -ef "$skill" ]]; then
        echo "Already linked: $target"
    elif [[ -e "$target" || -L "$target" ]]; then
        echo "Conflict (existing path, not changed): $target" >&2
        failures=$((failures + 1))
    else
        ln -s "$skill" "$target"
        echo "Linked: $target"
    fi
done

echo "External skill packages installed/available: $installed"
if (( failures )); then
    echo "Setup completed with $failures unresolved conflict(s) or error(s)." >&2
    exit 1
fi
echo "Setup complete. Start a new Codex task and verify global instructions and skill discovery."
