#!/usr/bin/env bash
# Shared configuration; source this file from the executable scripts.
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
RUN_DIR="$ROOT/run"
LOG_DIR="$ROOT/logs"
WEB_DIR="$RUN_DIR/www"
PID_FILE="$RUN_DIR/service.pid"
LOG_FILE="$LOG_DIR/service.log"
HOST=127.0.0.1
PORT=${SERVICE_PORT:-8080}
GUARD="$ROOT/src/process_guard.py"
MARKER='Devatrix Linux Service'

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
require_commands() {
    local cmd
    for cmd in "$@"; do
        command -v "$cmd" >/dev/null 2>&1 || fail "Missing command: $cmd"
    done
}
require_user() {
    (( EUID != 0 )) || fail 'Run as a normal lab user, not root.'
}
validate_port() {
    [[ $PORT =~ ^[1-9][0-9]{3,4}$ ]] && (( PORT >= 1024 && PORT <= 65535 )) || fail 'SERVICE_PORT must be an integer from 1024 to 65535.'
}
require_setup() {
    [[ -d $RUN_DIR && -d $LOG_DIR && -d $WEB_DIR ]] || fail 'Run ./src/setup.sh first.'
}
lock_lifecycle() {
    # All lifecycle writers use the same lock. The service must not inherit it.
    exec 9>"$RUN_DIR/lifecycle.lock"
    flock -x 9
}
http_ok() {
    local port=$1 response code
    response=$(curl --noproxy '*' --silent --show-error --max-time 2 \
        --write-out '\n%{http_code}' "http://$HOST:$port/") || return 1
    code=${response##*$'\n'}
    [[ $code == 200 && $response == *"$MARKER"* ]]
}
