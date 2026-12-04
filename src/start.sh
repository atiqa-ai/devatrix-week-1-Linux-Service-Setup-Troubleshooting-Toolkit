#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_user
require_commands python3 curl ss flock nohup sleep
validate_port
require_setup
umask 077
lock_lifecycle
[[ -r "$WEB_DIR/index.html" ]] || fail 'Sample page missing/unreadable; inspect setup and permissions.'
if identity=$(python3 "$GUARD" check); then
    read -r active_pid active_port <<< "$identity"
    printf 'Service already running (PID %s, port %s).\n' "$active_pid" "$active_port"
    exit 0
else
    rc=$?
    [[ $rc == 3 ]] || fail 'Cannot safely validate PID record.'
fi
# Only a known missing/stale record may be removed.
rm -f -- "$PID_FILE"
listeners=$(ss -H -ltn "sport = :$PORT") || fail 'Unable to inspect listening ports.'
[[ -z $listeners ]] || fail "TCP port $PORT is already in use."
nohup python3 -u -m http.server "$PORT" --bind "$HOST" --directory "$WEB_DIR" \
    >> "$LOG_FILE" 2>&1 < /dev/null 9>&- &
pid=$!
recorded=0
# Wait briefly for the background process to exec Python and record its identity.
for ((i=0; i<30; i++)); do
    if python3 "$GUARD" record "$pid" "$PORT"; then
        recorded=1
        break
    else
        rc=$?
        [[ $rc == 3 ]] || fail 'Unable to write process identity; inspect the service manually.'
    fi
    sleep 0.1
done
(( recorded == 1 )) || fail "Service identity could not be recorded (PID $pid); inspect $LOG_FILE and the process manually."
for ((i=0; i<20; i++)); do
    if python3 "$GUARD" check >/dev/null && http_ok "$PORT" 2>/dev/null; then
        printf 'Service started: http://%s:%s/ (PID %s)\nLog: %s\n' "$HOST" "$PORT" "$pid" "$LOG_FILE"
        exit 0
    fi
    sleep 0.2
done
# Clean up only the verified service if readiness fails.
if python3 "$GUARD" stop; then
    printf 'Unready service stopped.\n' >&2
else
    printf 'Automatic cleanup could not be confirmed; inspect PID record and logs.\n' >&2
fi
fail "Service did not become ready; inspect $LOG_FILE."
