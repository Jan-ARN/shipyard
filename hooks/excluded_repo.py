import os, pathlib, re, subprocess


def read_config():
    base = os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")
    entries = []
    try:
        lines = (pathlib.Path(base) / "shipyard" / "config").read_text().splitlines()
    except OSError:
        return entries
    for line in lines:
        key, sep, value = line.strip().partition("=")
        if sep and not key.startswith("#"):
            entries.append((key.strip(), value.strip()))
    return entries


def is_excluded_repo(cwd):
    patterns = [value for key, value in read_config() if key == "EXCLUDE_ORIGIN" and value]
    if not patterns:
        return False
    try:
        origin = subprocess.run(
            ["git", "-C", cwd or ".", "remote", "get-url", "origin"],
            capture_output=True, text=True, timeout=3,
        ).stdout
    except (OSError, subprocess.SubprocessError):
        return False
    return any(re.search(pattern, origin, re.I) for pattern in patterns)
