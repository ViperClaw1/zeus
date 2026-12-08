#!/usr/bin/env python3
"""Size limits (/verify step `loc`): file length and Flutter `build()` length.

Rules: tools/verify/limits.yaml. Counts non-blank, non-comment lines.

    python tools/verify/loc_limits.py                 # all tracked + untracked .dart/.ts
    python tools/verify/loc_limits.py a.dart b.ts     # only these files

Exit 1 if any file breaks its limit.
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LIMITS = Path(__file__).with_name("limits.yaml")
ITEM = re.compile(r'^\s*-\s*\{(.*)\}\s*$')
PAIR = re.compile(r"""(\w+):\s*("[^"]*"|'[^']*'|[^,]+)""")


def glob_re(glob: str) -> re.Pattern:
    out, i = "", 0
    while i < len(glob):
        if glob.startswith("**/", i):
            out, i = out + "(?:.*/)?", i + 3
        elif glob.startswith("**", i):
            out, i = out + ".*", i + 2
        elif glob[i] == "*":
            out, i = out + "[^/]*", i + 1
        else:
            out, i = out + re.escape(glob[i]), i + 1
    return re.compile(out + "$")


def load_limits() -> tuple[list[dict], dict[str, int]]:
    """Minimal parser for the one-mapping-per-line format of limits.yaml."""
    sections: dict[str, list[dict]] = {"rules": [], "exceptions": []}
    current = None
    for line in LIMITS.read_text(encoding="utf-8").splitlines():
        if line.split("#")[0].strip() in ("rules:", "exceptions: []", "exceptions:"):
            current = line.split(":")[0].strip()
            continue
        m = ITEM.match(line)
        if m and current:
            item = {k: v.strip().strip("\"'") for k, v in PAIR.findall(m.group(1))}
            sections[current].append(item)
    rules = [{**r, "re": glob_re(r["glob"]), "max": int(r["max"]),
              "build": int(r.get("build", 0))} for r in sections["rules"]]
    for e in sections["exceptions"]:
        if not e.get("reason") or not e.get("issue"):
            sys.exit(f"limits.yaml: exception {e.get('path')} needs `reason` and `issue`")
    return rules, {e["path"]: int(e["max"]) for e in sections["exceptions"]}


def code_lines(text: str) -> list[tuple[int, str]]:
    """(line number, line) for lines that are neither blank nor comments."""
    out, in_block = [], False
    for no, raw in enumerate(text.splitlines(), 1):
        s = raw.strip()
        if in_block:
            in_block = "*/" not in s
            continue
        if not s or s.startswith("//"):
            continue
        if s.startswith("/*"):
            in_block = "*/" not in s
            continue
        out.append((no, raw))
    return out


def build_lengths(lines: list[tuple[int, str]]) -> list[tuple[int, int]]:
    """(line number, length) of every `Widget build(` body, by brace counting."""
    found = []
    for idx, (no, raw) in enumerate(lines):
        if not re.search(r"\bWidget\s+build\s*\(", raw):
            continue
        depth, opened = 0, False
        for count, (_, body) in enumerate(lines[idx:], 1):
            depth += body.count("{") - body.count("}")
            opened = opened or "{" in body
            if opened and depth <= 0:
                found.append((no, count))
                break
    return found


def candidates(args: list[str]) -> list[str]:
    if args:
        return [a.replace("\\", "/") for a in args]
    out = subprocess.run(["git", "ls-files", "--cached", "--others", "--exclude-standard"],
                         cwd=ROOT, capture_output=True, text=True, check=True).stdout
    return out.splitlines()


def main() -> int:
    rules, exceptions = load_limits()
    errors = []
    for path in candidates(sys.argv[1:]):
        if not path.endswith((".dart", ".ts")) or not (ROOT / path).is_file():
            continue
        rule = next((r for r in rules if r["re"].match(path)), None)
        if not rule or rule["max"] == 0:
            continue
        lines = code_lines((ROOT / path).read_text(encoding="utf-8", errors="replace"))
        limit = exceptions.get(path, rule["max"])
        if len(lines) > limit:
            errors.append(f"{path}: {len(lines)} lines > {limit} ({rule['glob']})")
        for no, n in build_lengths(lines) if rule["build"] else []:
            if n > rule["build"]:
                errors.append(f"{path}:{no}: build() {n} lines > {rule['build']}")
    print("\n".join(errors) if errors else "loc: all files within limits")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
