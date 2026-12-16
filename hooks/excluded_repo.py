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


def git(folder, *args):
    return subprocess.run(
        ["git", "-C", folder, *args],
        capture_output=True, text=True, timeout=3, env={**os.environ, "LC_ALL": "C"},
    )


def remote_urls(folder, seen):
    real = os.path.realpath(folder)
    if real in seen:
        return []
    seen.add(real)
    top = git(folder, "rev-parse", "--show-toplevel")
    if top.returncode != 0 and "not a git repository" in top.stderr:  # English because of LC_ALL=C
        return []
    top.check_returncode()
    # Raw config, not `git remote -v`: a url.insteadOf rewrite would hide the real URL.
    config = git(folder, "config", "--get-regexp", r"^remote\..*\.url$")
    if config.returncode != 1:  # 1 means no remotes
        config.check_returncode()
    urls = {line.split(maxsplit=1)[1] for line in config.stdout.splitlines() if " " in line}
    found = list(urls)
    # A clone of a local checkout (as review-before-merge makes) has that checkout as its origin; follow it.
    for url in urls:
        path = os.path.join(folder, url.removeprefix("file://"))
        if os.path.isdir(path):
            found += remote_urls(path, seen)
    # A new repo with no remotes nested inside another one belongs to the outer repo.
    if not urls:
        found += remote_urls(os.path.dirname(top.stdout.strip()), seen)
    return found


def is_excluded_repo(cwd, when_unsure=True):
    # when_unsure is the answer on any failure: an unreadable config, a bad regex, a git error or timeout.
    try:
        patterns = [value for key, value in read_config() if key == "EXCLUDE_ORIGIN" and value]
        if not patterns:
            return False
        urls = remote_urls(cwd or ".", set())
        return any(re.search(pattern, url, re.I) for pattern in patterns for url in urls)
    except Exception:
        return when_unsure
