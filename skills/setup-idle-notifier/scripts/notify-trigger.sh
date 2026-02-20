#!/bin/bash

# Idle notification trigger for Claude Code hooks.
# Waits CLAUDE_IDLE_WAIT_SECONDS (default 60) before sending a notification.
# Polls every 5 seconds, watching the transcript file for changes.
# If the user responds before the timer expires, the notification is cancelled.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

WAIT_SECONDS="${CLAUDE_IDLE_WAIT_SECONDS:-60}"
POLL_INTERVAL=5
ITERATIONS=$(( WAIT_SECONDS / POLL_INTERVAL ))
[ "$ITERATIONS" -lt 1 ] && ITERATIONS=1

INPUT=$(cat)
SESSION_ID=$(echo "$INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('session_id','unknown'))" 2>/dev/null)
TRANSCRIPT=$(echo "$INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('transcript_path',''))" 2>/dev/null)
PID_FILE="/tmp/claude-waiting-pid-${SESSION_ID}"

# Kill any previous pending notification for this session
if [ -f "$PID_FILE" ]; then
  kill "$(cat "$PID_FILE")" 2>/dev/null
  rm -f "$PID_FILE"
fi

# Spawn a background process: poll until timer expires, checking if the user
# responded by watching the transcript file for modifications
(
  INITIAL_MTIME=$(stat -f%m "$TRANSCRIPT" 2>/dev/null)

  for i in $(seq 1 "$ITERATIONS"); do
    sleep "$POLL_INTERVAL"
    CURRENT_MTIME=$(stat -f%m "$TRANSCRIPT" 2>/dev/null)
    if [ "$CURRENT_MTIME" != "$INITIAL_MTIME" ]; then
      # Transcript changed - user responded, cancel notification
      rm -f "$PID_FILE"
      exit 0
    fi
  done

  # Timer expired with no activity, send notification
  echo "$INPUT" | "$SCRIPT_DIR/notifier.sh"
  rm -f "$PID_FILE"
) &

echo $! > "$PID_FILE"
