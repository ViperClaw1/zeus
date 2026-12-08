#!/usr/bin/env bash
# Canaries (/verify step `canaries`): plant a known violation for each checker and
# require the checker to FAIL on it. A canary that passes = the checker went blind
# (broken glob, config, invocation) — fix the checker, never delete the canary.
#
#   tools/verify/canaries.sh
#
# Planted files live in zz_canary folders and are removed on exit.
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || dirname "$0"/../..)"

PY=$(command -v python3 || command -v python)
DART_DIR=apps/mobile/lib/features/zz_canary/presentation
TS_DIR=backend/api/src/zz_canary
TMP=$(mktemp -d)
cleanup() { rm -rf apps/mobile/lib/features/zz_canary "$TS_DIR" "$TMP"; }
trap cleanup EXIT
FAILED=0

expect_fail() { # name, expected-output regex, command... — must fail AND name the rule
  local name=$1 want=$2; shift 2
  if "$@" >"$TMP/out" 2>&1; then
    echo "❌ canary $name: checker accepted a planted violation"; FAILED=1
  elif ! grep -Eq "$want" "$TMP/out"; then
    echo "❌ canary $name: checker failed, but not with /$want/ (crashed?):"; tail -5 "$TMP/out"; FAILED=1
  else
    echo "✅ canary $name"
  fi
}
skip() { echo "⏭  canary $1 — $2"; }

mkdir -p "$DART_DIR" "$TS_DIR"

# ── loc: file over 250 lines, build() over 80 ───────────────────────────────
{ echo "const a = ["; for i in $(seq 1 260); do echo "  $i,"; done; echo "];"; } > "$DART_DIR/big_screen.dart"
expect_fail "loc:file" "lines > 250" "$PY" tools/verify/loc_limits.py "$DART_DIR/big_screen.dart"
{ echo "Widget build(BuildContext context) {"; echo "  return Column(children: ["
  for i in $(seq 1 85); do echo "    Text('$i'),"; done; echo "  ]);"; echo "}"; } > "$DART_DIR/long_build.dart"
expect_fail "loc:build" "build\(\) [0-9]+ lines > 80" "$PY" tools/verify/loc_limits.py "$DART_DIR/long_build.dart"

# ── boundaries:dart: DTO in presentation ────────────────────────────────────
echo "import 'package:zeus_api/zeus_api.dart';" > "$DART_DIR/dto_leak.dart"
expect_fail "boundaries:dart" "dto-in-data-only" "$PY" tools/verify/dart_boundaries.py "$DART_DIR/dto_leak.dart"

# ── lint:dart: print() is an info under very_good_analysis, --fatal-infos fails ──
if command -v dart >/dev/null 2>&1; then
  echo "void canary() { print('x'); }" > "$DART_DIR/print.dart"
  expect_fail "lint:dart" "avoid_print" bash -c "cd apps/mobile && dart analyze --fatal-infos lib/features/zz_canary/presentation/print.dart"
else skip "lint:dart" "dart not installed"; fi

# ── backend: depcruise, ESLint, prettier, knip ─────────────────────────────
cat > "$TS_DIR/zz.repository.ts" <<'EOF'
export class ZzRepository {}
EOF
cat > "$TS_DIR/zz.controller.ts" <<'EOF'
import { ZzRepository } from './zz.repository';
export const zz = new ZzRepository();
EOF
{ echo "export function zzLong(): number {"; echo "  let n = 0;"
  for i in $(seq 1 65); do echo "  n += $i;"; done; echo "  console.log(n);"; echo "  return n;"; echo "}"; } > "$TS_DIR/zz.long.ts"
echo "export const   zzUgly =   {a:1,b:2}" > "$TS_DIR/zz.ugly.ts"

if command -v npx >/dev/null 2>&1; then
  expect_fail "boundaries:ts" "controller-no-prisma" npx --yes -p typescript@5 -p dependency-cruiser@16 depcruise "$TS_DIR" --config .dependency-cruiser.cjs --output-type err
  expect_fail "lint:ts" "max-lines-per-function" bash -c "cd backend/api && npx eslint src/zz_canary/zz.long.ts"
  expect_fail "format:prettier" "zz.ugly.ts" npx --yes prettier@3 --check "$TS_DIR/zz.ugly.ts"
  expect_fail "knip" "zz.long.ts|zz.ugly.ts" npx --yes knip@5 --no-progress
  # ── contract: OpenAPI without info/paths ─────────────────────────────────
  printf 'openapi: 3.1.0\n' > "$TMP/openapi.yaml"
  expect_fail "contract:spectral" "info" npx --yes @stoplight/spectral-cli@6 lint "$TMP/openapi.yaml" --fail-severity=error
else skip "backend" "npx not installed"; fi

exit $FAILED
