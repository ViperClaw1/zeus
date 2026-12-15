#!/usr/bin/env bash
# /verify — one entry point for all local quality gates (skill .claude/skills/verify).
#
#   tools/verify/verify.sh                 # changed files vs origin/main (default)
#   tools/verify/verify.sh --all           # whole repo
#   tools/verify/verify.sh --only loc,boundaries
#   tools/verify/verify.sh --fix           # auto-fix format/lint where possible
#
# Steps: format · lint · typecheck · loc · boundaries · knip · deps · contract · canaries
# Exit 0 = all green; 1 = at least one step failed. Skipped steps are listed with a reason.
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || dirname "$0"/../..)"

MODE=changed; FIX=0; ONLY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --all) MODE=all ;;
    --fix) FIX=1 ;;
    --only) ONLY="$2"; shift ;;
    --only=*) ONLY="${1#*=}" ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
    *) echo "unknown arg: $1"; exit 2 ;;
  esac; shift
done

# ── Changed files ───────────────────────────────────────────────────────────
CHANGED=""
if [ "$MODE" = changed ]; then
  if git rev-parse --git-dir >/dev/null 2>&1; then
    BASE=$(git merge-base HEAD "${VERIFY_BASE:-origin/main}" 2>/dev/null || git rev-parse HEAD 2>/dev/null || echo "")
    CHANGED=$( { [ -n "$BASE" ] && git diff --name-only --diff-filter=ACMR "$BASE"; git diff --name-only --diff-filter=ACMR; git ls-files --others --exclude-standard; } | sort -u)
  else
    MODE=all
  fi
fi
has() { [ "$MODE" = all ] && return 0; echo "$CHANGED" | grep -Eq "$1"; }
files() { echo "$CHANGED" | grep -E "$1" || true; }
want() { [ -z "$ONLY" ] || [[ ",$ONLY," == *",$1,"* ]]; }
tool() { command -v "$1" >/dev/null 2>&1; }
PY=$(command -v python3 || command -v python || echo python3)  # Windows has only `python`
# Windows (Git Bash): melos is melos.bat in the pub cache, often not on PATH; melos scripts run in cmd.exe.
if ! tool melos && tool dart; then
  for d in "${PUB_CACHE:-}/bin" "${LOCALAPPDATA:-}/Pub/Cache/bin" "$(dirname "$(command -v dart)")/../.pub-cache/bin"; do
    d=$(cygpath -u "$d" 2>/dev/null || echo "$d")  # C:\... would split PATH at the colon
    if [ -f "$d/melos.bat" ]; then PATH="$d:$PATH"; melos() { melos.bat "$@"; }; export -f melos; break; fi
  done
fi
DART_FILES() { git ls-files --cached --others --exclude-standard '*.dart' | grep -v -e '^packages/zeus_api/' -e '\.g\.dart$' -e '\.freezed\.dart$' -e '/l10n/app_localizations'; }
has_dart() { [ -f melos.yaml ] && ls apps/*/pubspec.yaml packages/*/pubspec.yaml >/dev/null 2>&1; }
has_ts() { [ -f pnpm-workspace.yaml ] && ls backend/*/package.json >/dev/null 2>&1; }

DART_RX='\.dart$|pubspec\.yaml$|analysis_options\.yaml$'
TS_RX='^(backend|tools/ocpp-sim)/.*\.(ts|json)$|^package\.json$|pnpm-lock\.yaml$|tsconfig|eslint\.config'

declare -a RESULTS; FAILED=0
run() { # name, command...
  local name=$1; shift
  printf '\n\033[1m▶ %s\033[0m\n' "$name"
  if "$@"; then RESULTS+=("✅ $name"); else RESULTS+=("❌ $name"); FAILED=1; fi
}
skip() { RESULTS+=("⏭  $1 — $2"); }
# dart <subcommand> <flags...> <files...> in batches of 50 files; fails if any batch fails.
xargs_dart() {
  local args=() files=()
  for a in "$@"; do if [[ $a == *.dart ]]; then files+=("$a"); else args+=("$a"); fi; done
  printf '%s\0' "${files[@]}" | xargs -0 -n 50 dart "${args[@]}"
}
why() { # kind(dart|ts) — reason a stack step is skipped
  if [ "$1" = dart ] && ! has_dart; then echo "no Flutter packages yet"
  elif [ "$1" = ts ] && ! has_ts; then echo "no backend packages yet"
  else echo "no $1 changes"; fi
}

# ── 1. format ───────────────────────────────────────────────────────────────
if want format; then
  if has "$DART_RX" && has_dart; then
    # dart format directly: melos scripts run in cmd.exe on Windows, where $(...) does not work
    mapfile -t DF < <(DART_FILES)
    # In chunks: on Windows `dart` is dart.bat, and cmd.exe caps a command line at 8191 chars.
    if [ $FIX = 1 ]; then run "format:dart" xargs_dart format "${DF[@]}"
    else run "format:dart" xargs_dart format --output=none --set-exit-if-changed "${DF[@]}"; fi
  else skip "format:dart" "$(why dart)"; fi
  if has "$TS_RX|\.(json|ya?ml)$" && tool npx; then
    PF=$( [ "$MODE" = all ] && echo "." || files '\.(ts|json|ya?ml|mjs|cjs)$' | grep -v '^packages/zeus_api/' | tr '\n' ' ')
    if [ -n "$PF" ]; then
      # shellcheck disable=SC2086
      if [ $FIX = 1 ]; then run "format:prettier" npx --yes prettier@3 --write --log-level warn $PF
      else run "format:prettier" npx --yes prettier@3 --check --log-level warn $PF; fi
    fi
  fi
fi

# ── 2. lint ─────────────────────────────────────────────────────────────────
if want lint; then
  if has "$DART_RX" && has_dart; then run "lint:dart" melos run analyze --no-select; else skip "lint:dart" "$(why dart)"; fi
  if has "$TS_RX" && has_ts; then
    if [ $FIX = 1 ]; then run "lint:ts" pnpm -r lint -- --fix; else run "lint:ts" pnpm -r lint; fi
  else skip "lint:ts" "$(why ts)"; fi
  if has '\.md$' && tool npx; then
    MD=$( [ "$MODE" = all ] && echo '"docs/**/*.md" "*.md"' || files '\.md$' | tr '\n' ' ')
    # shellcheck disable=SC2086
    run "lint:markdown" bash -c "npx --yes markdownlint-cli2 $MD"
  fi
fi

# ── 3. typecheck ────────────────────────────────────────────────────────────
if want typecheck; then
  if has "$TS_RX" && has_ts; then run "typecheck" pnpm -r typecheck; else skip "typecheck" "$(why ts); Dart is typechecked by lint:dart"; fi
fi

# ── 4. loc — size limits (tools/verify/limits.yaml) ────────────────────────
if want loc; then
  if [ "$MODE" = all ]; then run "loc" "$PY" tools/verify/loc_limits.py
  elif has '\.(dart|ts)$|limits\.yaml$'; then
    if has 'limits\.yaml$'; then run "loc" "$PY" tools/verify/loc_limits.py
    else mapfile -t F < <(files '\.(dart|ts)$'); run "loc" "$PY" tools/verify/loc_limits.py "${F[@]}"; fi
  else skip "loc" "no source changes"; fi
fi

# ── 5. boundaries — imports (dart_boundaries.py, dependency-cruiser) ───────
if want boundaries; then
  if has "\.dart$"; then
    if [ "$MODE" = all ]; then run "boundaries:dart" "$PY" tools/verify/dart_boundaries.py
    else mapfile -t F < <(files '\.dart$'); run "boundaries:dart" "$PY" tools/verify/dart_boundaries.py "${F[@]}"; fi
  else skip "boundaries:dart" "no Dart changes"; fi
  if has "$TS_RX|dependency-cruiser" && has_ts; then
    # whole graph: a change in one file can create a cycle elsewhere
    TS_DIRS=$(ls -d backend tools/ocpp-sim 2>/dev/null | tr '\n' ' ')
    # shellcheck disable=SC2086
    run "boundaries:ts (depcruise)" npx --yes -p typescript@5 -p dependency-cruiser@16 depcruise $TS_DIRS --config .dependency-cruiser.cjs --output-type err
  else skip "boundaries:ts" "$(why ts)"; fi
fi

# ── 6. knip — unused files/exports/deps (TS) ────────────────────────────────
if want knip; then
  if has "$TS_RX|knip\.json" && has_ts; then
    if [ $FIX = 1 ]; then run "knip" npx --yes knip@5 --fix --no-progress; else run "knip" npx --yes knip@5 --no-progress; fi
  else skip "knip" "$(why ts)"; fi
fi

# ── 7. deps — Dart: unused/missing pubspec deps ─────────────────────────────
if want deps; then
  if has 'pubspec\.yaml$|\.dart$' && has_dart; then run "deps:dart" melos run deps:check
  else skip "deps:dart" "$(why dart)"; fi
fi

# ── 8. contract — OpenAPI lint + generated client fresh ─────────────────────
if want contract; then
  if has '^docs/specs/api/|^\.spectral\.yaml$|^packages/zeus_api/'; then
    run "contract:spectral" npx --yes @stoplight/spectral-cli@6 lint docs/specs/api/openapi.yaml --fail-severity=error
    if has_dart; then
      run "contract:zeus_api fresh" bash -c 'melos run gen:api >/dev/null && git diff --quiet -- packages/zeus_api || { echo "packages/zeus_api is stale: commit the regenerated client"; exit 1; }'
    fi
  else skip "contract" "API contract unchanged"; fi
fi

# ── 9. canaries — prove the checkers still catch known violations ──────────
if want canaries; then
  if [ "$MODE" = all ] || has '^tools/verify/|limits\.yaml$|dependency-cruiser|\.spectral\.yaml$|analysis_options\.yaml$|eslint\.config'; then
    run "canaries" bash tools/verify/canaries.sh
  else skip "canaries" "checker configs unchanged"; fi
fi

# ── Summary ─────────────────────────────────────────────────────────────────
printf '\n\033[1m/verify (%s)\033[0m\n' "$MODE"
printf '  %s\n' "${RESULTS[@]}"
exit $FAILED
