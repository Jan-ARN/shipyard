import os, pathlib, re, subprocess


def read_config():
    base = os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")
    entries = []
    try:
        lines = (pathlib.Path(base) / "shipyard" / "config").read_text(encoding="utf-8").splitlines()
    except FileNotFoundError:
        return entries
    for line in lines:
        key, sep, value = line.strip().partition("=")
        if sep and not key.startswith("#"):
            entries.append((key.strip(), value.strip()))
    return entries


def remote_urls(folder, seen):
    real = os.path.realpath(folder)
    if real in seen:
        return []
    seen.add(real)
    result = subprocess.run(
        ["git", "-C", folder, "remote", "-v"],
        capture_output=True, text=True, timeout=3, env={**os.environ, "LC_ALL": "C"},
    )
    if result.returncode != 0:
        if "not a git repository" in result.stderr:  # English because of LC_ALL=C
            return []
        raise RuntimeError(result.stderr)
    urls = {fields[1] for fields in map(str.split, result.stdout.splitlines()) if len(fields) >= 2}
    found = list(urls)
    # A clone of a local checkout (as review-before-merge makes) has that checkout as its origin; follow it.
    for url in urls:
        path = os.path.join(folder, url.removeprefix("file://"))
        if os.path.isdir(path):
            found += remote_urls(path, seen)
    return found


def is_excluded_repo(cwd):
    # Any failure (unreadable config, bad regex, git error) counts as excluded: the guard blocks when unsure.
    try:
        patterns = [value for key, value in read_config() if key == "EXCLUDE_ORIGIN" and value]
        if not patterns:
            return False
        urls = remote_urls(cwd or ".", set())
        return any(re.search(pattern, url, re.I) for pattern in patterns for url in urls)
    except Exception:
        return True
