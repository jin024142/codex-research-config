#!/usr/bin/env python3
"""Install the repository's AGENTS.md as user-level Codex guidance."""

import os
from pathlib import Path
import stat
import sys
import tempfile

BEGIN = b"<!-- BEGIN codex-research-config managed AGENTS.md -->"
END = b"<!-- END codex-research-config managed AGENTS.md -->"


def install(source: Path, codex_home: Path) -> Path:
    content = source.read_bytes()
    if not content.strip() or BEGIN in content or END in content:
        raise ValueError(f"Missing guidance or reserved marker in {source}")
    codex_home.mkdir(parents=True, exist_ok=True)
    target = codex_home / "AGENTS.md"
    if target.is_symlink() or (target.exists() and not target.is_file()):
        raise ValueError(f"Existing non-regular path, not changed: {target}")

    old = target.read_bytes() if target.exists() else b""
    block = BEGIN + b"\n" + content.rstrip(b"\r\n") + b"\n" + END
    begin_count, end_count = old.count(BEGIN), old.count(END)

    if begin_count or end_count:
        if begin_count != 1 or end_count != 1 or old.index(BEGIN) > old.index(END):
            raise ValueError(f"Malformed managed section, not changed: {target}")
        start, finish = old.index(BEGIN), old.index(END) + len(END)
        new = old[:start] + block + old[finish:]
    elif old.rstrip(b"\r\n") == content.rstrip(b"\r\n"):
        # Avoid duplicating an existing, identical copy of the repository guidance.
        new = block + b"\n"
    else:
        # Keep unrelated user guidance exactly as written.
        separator = b"" if not old else (b"\n" if old.endswith(b"\n") else b"\n\n")
        new = old + separator + block + b"\n"

    if new == old:
        print(f"Already installed: {target}")
        return target

    mode = stat.S_IMODE(target.stat().st_mode) if target.exists() else 0o600
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(dir=codex_home, prefix=".agents-setup-", delete=False) as handle:
            temporary = Path(handle.name)
            handle.write(new)
        temporary.chmod(mode)
        os.replace(temporary, target)
    finally:
        if temporary is not None:
            temporary.unlink(missing_ok=True)

    print(f"Installed global guidance: {target}")
    return target


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: install-global-agents.py /path/to/AGENTS.md", file=sys.stderr)
        return 2
    codex_home = Path(os.environ.get("CODEX_HOME") or str(Path.home() / ".codex")).expanduser()
    try:
        install(Path(sys.argv[1]), codex_home)
        override = codex_home / "AGENTS.override.md"
        if override.is_file() and override.read_bytes().strip():
            print(
                f"Warning: {override} takes precedence over AGENTS.md. "
                "Review the override before relying on the installed guidance.",
                file=sys.stderr,
            )
            return 1
    except (OSError, ValueError) as error:
        print(f"Global guidance installation failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
