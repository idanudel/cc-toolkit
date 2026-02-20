#!/bin/bash

# Sends a push notification via the Pushover API.
# Requires environment variables:
#   PUSHOVER_API_TOKEN - your Pushover application API token
#   PUSHOVER_USER_KEY  - your Pushover user key

API_TOKEN="${PUSHOVER_API_TOKEN:?Set PUSHOVER_API_TOKEN environment variable}"
USER_KEY="${PUSHOVER_USER_KEY:?Set PUSHOVER_USER_KEY environment variable}"

# Reads hook JSON from stdin and sends a push notification
INPUT=$(cat)

TITLE=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print(d.get('title', 'Claude Code'))
" 2>/dev/null || echo "Claude Code")

MESSAGE=$(echo "$INPUT" | python3 -c "
import sys, json, os
d = json.load(sys.stdin)
msg = d.get('message', '')
cwd = d.get('cwd', '')
project = os.path.basename(cwd) if cwd else ''

lines = [msg]
if project:
    lines.append(f'Project: {project}')

print('\n'.join(lines))
" 2>/dev/null)

[ -z "$MESSAGE" ] && MESSAGE="Claude Code needs your attention"

curl -s \
  --form-string "token=${API_TOKEN}" \
  --form-string "user=${USER_KEY}" \
  --form-string "title=${TITLE}" \
  --form-string "message=${MESSAGE}" \
  https://api.pushover.net/1/messages.json
