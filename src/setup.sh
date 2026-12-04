#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_user
require_commands bash python3 git curl ss getent ps chmod stat mkdir cp flock nohup grep cat head tail ls sleep rm
python3 "$GUARD" prerequisites
umask 077
mkdir -p -- "$RUN_DIR" "$LOG_DIR" "$WEB_DIR"
lock_lifecycle
[[ -r "$ROOT/src/web/index.html" ]] || fail 'Sample page template missing or unreadable.'
# Preserve existing runtime content on repeated setup.
if [[ ! -e "$WEB_DIR/index.html" ]]; then
    cp -- "$ROOT/src/web/index.html" "$WEB_DIR/index.html"
    chmod 644 "$WEB_DIR/index.html"
fi
if [[ ! -e "$WEB_DIR/permission-test.txt" ]]; then
    printf 'Devatrix lab permission test\n' > "$WEB_DIR/permission-test.txt"
    chmod 644 "$WEB_DIR/permission-test.txt"
fi
# Append mode creates the log if absent without truncating previous requests.
: >> "$LOG_FILE"
printf 'Setup complete.\nWeb directory: %s\nLog file: %s\n' "$WEB_DIR" "$LOG_FILE"
