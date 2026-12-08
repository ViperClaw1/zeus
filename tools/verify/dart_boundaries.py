#!/usr/bin/env python3
"""Flutter import boundaries (/verify step `boundaries`; ADR-0003, ADR-0011, .cursor/rules/flutter.mdc).

Rules (on `import` / `export` in apps/*/lib and packages/*/lib):
  dto-in-data-only   features/*: only `data/` imports package:zeus_api (widgets never see DTOs).
  feature-via-domain features/A may import features/B only from `features/B/domain/`.
  partner-no-client  features/partner imports only shared features (SHARED) besides itself.
  packages-no-apps   packages/* never import an app.
  packages-no-dto    zeus_core and zeus_ui never import zeus_api.

    python tools/verify/dart_boundaries.py            # all of apps/*/lib, packages/*/lib
    python tools/verify/dart_boundaries.py a.dart     # only these files

Exit 1 on any violation. Changing a rule needs the user's approval (CLAUDE.md rule 8).
"""
import posixpath
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SHARED = {"auth", "support", "settings"}  # ADR-0003: shared by client and partner modes
DIRECTIVE = re.compile(r"""^\s*(?:import|export)\s+['"]([^'"]+)['"]""", re.M)
FEATURE = re.compile(r"^apps/[^/]+/lib/features/([^/]+)/(.*)$")


def app_packages() -> dict[str, str]:
    """package name -> app folder, e.g. zeus_mobile -> apps/mobile."""
    out = {}
    for pubspec in ROOT.glob("apps/*/pubspec.yaml"):
        m = re.search(r"^name:\s*(\S+)", pubspec.read_text(encoding="utf-8"), re.M)
        if m:
            out[m.group(1)] = pubspec.parent.relative_to(ROOT).as_posix()
    return out


def resolve(src: str, uri: str, apps: dict[str, str]) -> str:
    """Repo path for app-internal or relative imports, else the uri itself."""
    if uri.startswith("package:"):
        pkg, _, rest = uri[len("package:"):].partition("/")
        return f"{apps[pkg]}/lib/{rest}" if pkg in apps else uri
    if ":" in uri:
        return uri  # dart:, http:
    return posixpath.normpath(posixpath.join(posixpath.dirname(src), uri))


def check(src: str, target: str, uri: str, apps: dict[str, str]) -> str | None:
    if src.startswith("packages/"):
        if target.startswith("apps/") or any(uri.startswith(f"package:{p}/") for p in apps):
            return "packages-no-apps"
        if src.startswith(("packages/zeus_core/", "packages/zeus_ui/")) and uri.startswith("package:zeus_api/"):
            return "packages-no-dto"
        return None
    own = FEATURE.match(src)
    if not own:
        return None
    feature, rest = own.groups()
    if uri.startswith("package:zeus_api/") and not rest.startswith("data/"):
        return "dto-in-data-only"
    other = FEATURE.match(target)
    if other and other.group(1) != feature:
        if feature == "partner" and other.group(1) not in SHARED:
            return "partner-no-client"
        if not other.group(2).startswith("domain/"):
            return "feature-via-domain"
    return None


def candidates(args: list[str]) -> list[str]:
    if args:
        files = [a.replace("\\", "/") for a in args]
    else:
        files = subprocess.run(["git", "ls-files", "--cached", "--others", "--exclude-standard"],
                               cwd=ROOT, capture_output=True, text=True, check=True).stdout.splitlines()
    return [f for f in files if f.endswith(".dart") and re.match(r"^(apps|packages)/[^/]+/lib/", f)
            and not f.startswith("packages/zeus_api/") and (ROOT / f).is_file()]


def main() -> int:
    apps = app_packages()
    errors = []
    for src in candidates(sys.argv[1:]):
        text = (ROOT / src).read_text(encoding="utf-8", errors="replace")
        for m in DIRECTIVE.finditer(text):
            uri = m.group(1)
            rule = check(src, resolve(src, uri, apps), uri, apps)
            if rule:
                line = text.count("\n", 0, m.start()) + 1
                errors.append(f"{src}:{line}: {rule}: {uri}")
    print("\n".join(errors) if errors else "boundaries:dart: no violations")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
