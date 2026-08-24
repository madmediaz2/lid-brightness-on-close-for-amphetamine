#!/bin/bash
# Watches lid (clamshell) state. While Amphetamine has an active keep-awake
# session (a power assertion, not just the app being open), closing the lid
# sets display brightness to 0 and reopening it restores the prior value.

DSB="$HOME/.local/bin/dsbrightness"
STATE_DIR="$HOME/.local/share/lid-brightness"
SAVED_FILE="$STATE_DIR/saved_brightness"
mkdir -p "$STATE_DIR"

get_lid_state() {
    ioreg -r -k AppleClamshellState -d 4 2>/dev/null | grep -m1 '"AppleClamshellState"' | awk -F'= ' '{print $2}'
}

is_amphetamine_session_active() {
    # True only when Amphetamine holds an active power assertion (i.e. a
    # keep-awake session is running), not merely when the app is open.
    pmset -g assertions 2>/dev/null | grep -qE 'pid [0-9]+\(Amphetamine\):'
}

last_state="$(get_lid_state)"

while true; do
    sleep 1
    state="$(get_lid_state)"
    [ -z "$state" ] && continue

    if [ "$state" != "$last_state" ]; then
        if [ "$state" = "Yes" ] && [ "$last_state" = "No" ]; then
            # Lid just closed
            if is_amphetamine_session_active; then
                current="$("$DSB")"
                if [ -n "$current" ]; then
                    echo "$current" > "$SAVED_FILE"
                    "$DSB" 0
                fi
            fi
        elif [ "$state" = "No" ] && [ "$last_state" = "Yes" ]; then
            # Lid just opened
            if [ -f "$SAVED_FILE" ]; then
                saved="$(cat "$SAVED_FILE")"
                if [ -n "$saved" ]; then
                    "$DSB" "$saved"
                fi
                rm -f "$SAVED_FILE"
            fi
        fi
        last_state="$state"
    fi
done
