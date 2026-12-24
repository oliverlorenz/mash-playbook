#!/bin/sh
# SPDX-FileCopyrightText: 2026 Oliver Lorenz
#
# SPDX-License-Identifier: AGPL-3.0-or-later
set -eu
umask 077

: "${AW_API_KEY:?}"
config=/tmp/aw-server.toml
# Browser origins besides localhost, comma separated. Without them the web UI gets 403.
cors=""
for origin in $(printf '%s' "${AW_CORS_ORIGINS:-}" | tr ',' ' '); do cors="$cors\"$origin\","; done
printf 'address = "0.0.0.0"\nport = 5600\ncors = [%s]\n\n[auth]\napi_key = "%s"\n' "$cors" "$AW_API_KEY" > "$config"

aw-server-rust --config "$config" --dbpath /data/sqlite.db --no-legacy-import &
server=$!
trap 'kill "$server" 2>/dev/null; exit 0' TERM INT

(
  sleep 10
  while :; do
    aw-sync --config "$config" --sync-dir /sync sync || echo "aw-sync failed" >&2
    sleep "${AW_SYNC_INTERVAL:-300}"
  done
) &

wait "$server"
