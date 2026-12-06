#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_user
require_commands python3 curl ss
if ! identity=$(python3 "$GUARD" check); then
    printf 'UNHEALTHY: no verified running service.\n' >&2
    exit 1
fi
read -r pid port <<< "$identity"
printf 'Process: running (PID %s)\n' "$pid"
if ! listeners=$(ss -H -ltn "sport = :$port"); then
    fail 'UNHEALTHY: unable to inspect listening ports.'
fi
if ! grep -Fq "$HOST:$port " <<< "$listeners"; then
    # ss output has variable spacing; inspect the local address field exactly.
    found=0
    while read -r state recv send local_address peer rest; do
        [[ $local_address != "$HOST:$port" ]] || found=1
    done <<< "$listeners"
    (( found == 1 )) || fail "UNHEALTHY: $HOST:$port is not listening."
fi
printf 'Port: listening (%s:%s)\n' "$HOST" "$port"
http_ok "$port" || fail 'UNHEALTHY: HTTP 200 or expected page marker missing.'
printf 'HTTP: 200 OK; expected page verified.\nHEALTHY\n'
