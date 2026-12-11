# Helpers for docs/runbooks/manual-testing.md. Usage (Git Bash, repo root):
#   source docs/runbooks/manual-testing.sh
#   otp; login verify "{\"phone\":\"$PHONE\",\"code\":\"000000\"}"; conn
API=${API:-http://localhost:3000/v1}
PHONE=${PHONE:-+77001234567}
ZEUS_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)

# Git Bash runs `node` via winpty, which fails inside $(...).
uuid() { node.exe -p 'crypto.randomUUID()'; }

# Dev only: clears OTP rate limits for $PHONE (60 s resend, 5/hour, lock) in the compose Redis.
otpreset() {
  docker compose -f "$ZEUS_ROOT/infra/compose/dev.yml" exec -T redis redis-cli \
    DEL "otp:resend:$PHONE" "otp:hourly:$PHONE" "otp:lock:$PHONE" "otp:attempts:$PHONE"
}

otp() { curl -s -XPOST $API/auth/otp -H 'content-type: application/json' -d "{\"phone\":\"$PHONE\"}" -w '%{http_code}\n'; }

# Tokens are shared by all terminals through this file (outside the repo): a refresh in one
# window is seen by the others, so nobody reuses a spent refresh token (that revokes the chain).
TOKENS_FILE=${TOKENS_FILE:-/tmp/zeus-manual-tokens}
tok() { [ -f "$TOKENS_FILE" ] && . "$TOKENS_FILE"; }

# login verify '<json>' | login refresh '<json>' — stores TOKEN and REFRESH.
login() {
  local r t; r=$(curl -s -XPOST $API/auth/$1 -H 'content-type: application/json' -d "$2")
  t=$(jq -r .accessToken <<<"$r" 2>/dev/null)
  if [ -z "$r" ]; then echo "no response from $API — is the API running?"; return 1; fi
  if [ -z "$t" ] || [ "$t" = null ]; then echo "$r"; return 1; fi
  TOKEN=$t; REFRESH=$(jq -r .refreshToken <<<"$r")
  printf 'TOKEN=%s\nREFRESH=%s\n' "$TOKEN" "$REFRESH" >"$TOKENS_FILE"
  echo "${TOKEN:0:20}…"
}
# 15 min access token expired (401 unauthorized) → refresh. refresh_invalid → otpreset; otp; login verify …
refresh() { tok; login refresh "{\"refreshToken\":\"$REFRESH\"}"; }

# conn [station name] [connector type] — sets STATION and CONN.
conn() {
  tok
  STATION=$(curl -s $API/stations -H "authorization: Bearer $TOKEN" | jq -r --arg n "${1:-Манаса}" '.[] | select(.name==$n) | .id')
  CONN=$(curl -s $API/stations/$STATION -H "authorization: Bearer $TOKEN" | jq -r --arg t "${2:-CCS2}" '.connectors[] | select(.type==$t) | .id')
  echo "STATION=$STATION CONN=$CONN"
}

# charge <limit json> [Idempotency-Key UUID, new by default]. Not `start`: Git Bash has /usr/bin/start.
charge() {
  tok
  curl -s -XPOST $API/sessions -H "authorization: Bearer $TOKEN" -H 'content-type: application/json' \
    -H "idempotency-key: ${2:-$(uuid)}" -d "{\"connectorId\":\"$CONN\",\"limit\":$1}"; echo
}

# watch sessions/<id> | watch stations — prints messages until Ctrl+C. wscat needs a TTY that mintty lacks.
watch() {
  tok
  node.exe -e '
    const [url, token] = process.argv.slice(1);
    const ws = new WebSocket(url);
    ws.onopen = () => ws.send(JSON.stringify({ type: "auth", token }));
    ws.onmessage = (m) => console.log(new Date().toISOString().slice(11, 19), m.data);
    ws.onclose = (e) => console.log("closed", e.code, e.reason);
  ' "ws://${API#http://}/ws/$1" "$TOKEN"
}

bal() {
  docker compose -f "$ZEUS_ROOT/infra/compose/dev.yml" exec -T postgres psql -U zeus zeus -c \
    "SELECT account, sum(amount)/100 AS tenge FROM ledger_entries
     WHERE account LIKE '%' || (SELECT id FROM users WHERE phone='$PHONE' AND role='client') GROUP BY account"
}

tok
