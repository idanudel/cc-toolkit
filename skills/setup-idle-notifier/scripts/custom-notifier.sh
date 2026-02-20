#!/bin/bash

# Custom notifier template for Claude Code idle notifications.
#
# This script receives JSON on stdin with the following fields:
#   {
#     "title": "Permission prompt",
#     "message": "Claude wants to run: git status",
#     "session_id": "abc123",
#     "transcript_path": "/path/to/transcript.jsonl",
#     "cwd": "/path/to/project"
#   }
#
# Replace the default behavior below with your own notification logic.
# Examples:
#   - Slack webhook: curl -X POST -d '{"text":"..."}' https://hooks.slack.com/...
#   - Discord webhook: curl -X POST -d '{"content":"..."}' https://discord.com/api/webhooks/...
#   - Play a sound: afplay /System/Library/Sounds/Glass.aiff
#   - Send an email: echo "..." | mail -s "Claude Code" you@example.com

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

# Default: append to log file. Replace this with your own logic.
echo "[$(date '+%Y-%m-%d %H:%M:%S')] $TITLE: $MESSAGE" >> /tmp/claude-notifications.log
