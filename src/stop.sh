#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_user
require_commands python3 flock
if [[ ! -d $RUN_DIR ]]; then
    printf 'Service is not initialized; nothing to stop.\n'
    exit 0
fi
lock_lifecycle
if python3 "$GUARD" stop; then
    printf 'Service stopped safely.\n'
else
    rc=$?
    if [[ $rc == 3 ]]; then
        printf 'No verified running service; no process signalled.\n'
    else
        fail 'Unable to confirm safe shutdown. PID record retained; inspect manually.'
    fi
fi
