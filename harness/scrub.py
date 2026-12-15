#!/usr/bin/env python3
"""Keep machine and account details out of results/.

The harness writes Claude Code's raw output (stdout, stderr) only to the scratch directory, which
never leaves the machine. What goes into results/ passes through `Scrubber`:
  - machine paths (the scratch and repository directories, $HOME, $ELAN_HOME, the temp directory)
    become placeholders such as <scratch> and <home>; so do the host name, its domain, the user
    name, URLs, e-mail and IP addresses;
  - transcript lines that are not Claude Code JSON events (e.g. a wrapper's banner) are dropped;
  - rate_limit_event lines (the account's limits and usage) are dropped, and the init event keeps
    only the model, tools, MCP server names and the Claude Code version.

    python3 harness/scrub.py results/<tag>     # leak check: exits 1 if any detail survives

Run the leak check before pushing results.
"""
from __future__ import annotations

import gzip
import json
import os
import re
import socket
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

URL = re.compile(r"\b[a-z][a-z0-9+.-]*://[^\s\"'<>)\]]+", re.I)
EMAIL = re.compile(r"\b[\w.+-]+@[\w-]+(?:\.[\w-]+)+\b")
# not inside a dotted name: Lean projections such as h.2.2.2.1 are not addresses
IPV4 = re.compile(r"(?<![\w.])(?:\d{1,3}\.){3}\d{1,3}(?![\w.])")
INIT_KEEP = {"type", "subtype", "session_id", "uuid", "tools", "model", "permissionMode",
             "claude_code_version", "output_style"}
VERSION = re.compile(r"\b\d+\.\d+\.\d+ \(Claude Code\)")


def scratch_root() -> str:
    return os.environ.get("LEAN_CUTS_SCRATCH", os.path.expanduser("~/lean_cuts_scratch"))


def _variants(path: str | None) -> set[str]:
    if not path:
        return set()
    out = {os.path.abspath(path), os.path.realpath(path)}
    return {p.rstrip(os.sep) for p in out if len(p.rstrip(os.sep)) > 1}


def claude_version(text: str) -> str:
    """Only Claude Code's own version line (a wrapper may print its own version too)."""
    m = VERSION.search(text)
    return m.group(0) if m else "unrecognized"


class Scrubber:
    def __init__(self, extra_paths: dict[str, str] | None = None):
        lits: dict[str, str] = {}
        named = {"<scratch-root>": scratch_root(), "<repo>": ROOT, "<home>": os.path.expanduser("~"),
                 "<elan>": os.environ.get("ELAN_HOME"), "<tmp>": tempfile.gettempdir()}
        named.update(extra_paths or {})
        for ph, p in named.items():
            for v in _variants(p):
                lits[v] = ph
        host = socket.gethostname()
        fqdn = socket.getfqdn()
        for h in {host, fqdn, host.split(".")[0], fqdn.split(".")[0]}:
            if len(h) >= 3 and h not in ("localhost",):
                lits[h] = "<host>"
        domain = fqdn.split(".", 1)[1] if "." in fqdn else ""
        if domain.count(".") >= 1:
            lits[domain] = "<domain>"
        # never ask the password database (it is not always reachable); the environment suffices
        users = {os.environ.get(v) for v in ("USER", "LOGNAME", "USERNAME")}
        users.add(os.path.basename(os.path.expanduser("~").rstrip(os.sep)))
        self.users = sorted(u for u in users if u and len(u) >= 3)
        self.literals = sorted(lits.items(), key=lambda kv: -len(kv[0]))
        # a path cut short with "..." (pydantic shortens long values in validation errors this way):
        # any prefix of a machine path longer than its first component, followed by "..."
        self.truncated = []
        for lit, ph in self.literals:
            if lit.startswith(os.sep):
                first = lit.find(os.sep, 1)
                if first > 0:
                    self.truncated.append((lit, ph, first + 2))
        self.user_re = (re.compile(r"(?<![\w.-])(?:" + "|".join(map(re.escape, self.users)) + r")(?![\w-])")
                        if self.users else None)
        # a path flattened into one dash-joined name, as in Claude Code's project folders
        # (/a/b/<user>/c -> -a-b-<user>-c), where the dashes hide the user from user_re
        self.slug_re = (re.compile(r"(?<![\w-])-(?:[\w.]+-)*?(?:" + "|".join(map(re.escape, self.users))
                                   + r")(?![A-Za-z0-9])") if self.users else None)

    def _cut(self, s: str) -> list[tuple[str, str]]:
        found = []
        if "..." in s:
            for lit, ph, m in self.truncated:
                for k in range(len(lit) - 1, m - 1, -1):
                    if lit[:k] + "..." in s:
                        found.append((lit[:k] + "...", ph + "..."))
                        break
        return found

    def text(self, s: str) -> str:
        for lit, ph in self.literals:
            s = s.replace(lit, ph)
        for cut, rep in self._cut(s):
            s = s.replace(cut, rep)
        s = URL.sub("<url>", s)
        s = EMAIL.sub("<email>", s)
        s = IPV4.sub("<ip>", s)
        if self.slug_re:
            s = self.slug_re.sub("<path-slug>", s)
        if self.user_re:
            s = self.user_re.sub("<user>", s)
        return s

    def obj(self, x):
        """Scrub every string in a JSON-like value."""
        if isinstance(x, str):
            return self.text(x)
        if isinstance(x, list):
            return [self.obj(v) for v in x]
        if isinstance(x, dict):
            return {self.text(k): self.obj(v) for k, v in x.items()}
        return x

    def event(self, line: str) -> str | None:
        """One transcript line for results/, or None to drop it."""
        try:
            ev = json.loads(line)
        except json.JSONDecodeError:
            return None
        if not isinstance(ev, dict) or "type" not in ev or ev["type"] == "rate_limit_event":
            return None
        if ev["type"] == "system" and ev.get("subtype") == "init":
            kept = {k: v for k, v in ev.items() if k in INIT_KEEP}
            kept["mcp_servers"] = [{"name": s.get("name"), "status": s.get("status")}
                                   for s in ev.get("mcp_servers") or [] if isinstance(s, dict)]
            ev = kept
        return json.dumps(self.obj(ev), ensure_ascii=False)

    def leaks(self, s: str) -> list[str]:
        """What in `s` the scrubber would have replaced (placeholders themselves are fine)."""
        hits = [ph for lit, ph in self.literals if lit in s] + [ph for _, ph in self._cut(s)]
        for rx, what in ((URL, "<url>"), (EMAIL, "<email>"), (IPV4, "<ip>")):
            if rx.search(s):
                hits.append(what)
        if self.slug_re and self.slug_re.search(s):
            hits.append("<path-slug>")
        if self.user_re and self.user_re.search(s):
            hits.append("<user>")
        return sorted(set(hits))


def leak_check(path: str, scrubber: Scrubber | None = None) -> dict[str, list[str]]:
    """Files under `path` (recursively) that still contain a machine or account detail."""
    sc = scrubber or Scrubber()
    found = {}
    for dirpath, _, files in os.walk(path):
        for fn in files:
            p = os.path.join(dirpath, fn)
            opener = gzip.open if fn.endswith(".gz") else open
            with opener(p, "rt", errors="replace") as f:
                hits = sc.leaks(f.read())
            if hits:
                found[os.path.relpath(p, ROOT)] = hits
    return found


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    bad = {}
    for p in sys.argv[1:]:
        bad.update(leak_check(p))
    for f, hits in sorted(bad.items()):
        print(f"LEAK  {f}: {', '.join(hits)}")
    print("leak check: " + ("FAILED (do not push)" if bad else "clean"))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
