#!/usr/bin/env bash
#
#  claude-heartbeat.sh
#
#  Created by Man Tran on 8/1/26.
#

# Reset 5h limit before each work session
# claude           starts at 08:00
# claude-crossian  starts at 06:00

# Format: "HH:MM|command"
JOBS=(
    "06:00|claude-crossian --model haiku -p 'hi'"
    "08:00|claude --model haiku -p 'hi'"
)

LOOP_INTERVAL=60
declare -A last_run

echo "[claude-heartbeat] watching ${#JOBS[@]} job(s):"
for job in "${JOBS[@]}"; do
    IFS='|' read -r t cmd <<< "$job"
    echo "  [$t] $cmd"
done

while true; do
    now_time="$(date '+%H:%M')"
    today="$(date '+%Y-%m-%d')"

    for job in "${JOBS[@]}"; do
        IFS='|' read -r t cmd <<< "$job"
        key="${today} ${t}"

        if [[ "$now_time" == "$t" && "${last_run[$key]}" != "done" ]]; then
            last_run[$key]="done"
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] Sending heartbeat → $cmd"
            eval "$cmd" >/dev/null 2>&1 \
                && echo "✔ [$t] responded" \
                || echo "✘ [$t] failed"
        fi
    done

    sleep "$LOOP_INTERVAL"
done
