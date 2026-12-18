#!/bin/sh
# Alertmanager entrypoint (prod.yml): its config has no env expansion.
set -eu
f=/etc/alertmanager/alertmanager.yml
if [ -n "${TELEGRAM_BOT_TOKEN:-}" ]; then
  printf %s "$TELEGRAM_BOT_TOKEN" >/tmp/telegram-token
  sed "s/__CHAT_ID__/${TELEGRAM_CHAT_ID:?TELEGRAM_CHAT_ID is not set}/" "$f" >/tmp/am.yml
else
  echo "alertmanager: TELEGRAM_BOT_TOKEN is not set, alerts are not sent" >&2
  sed -e 's/receiver: telegram/receiver: none/' -e '/# telegram/,$d' "$f" >/tmp/am.yml
fi
# Single node: no gossip cluster.
exec /bin/alertmanager --config.file=/tmp/am.yml --storage.path=/alertmanager --cluster.listen-address=
