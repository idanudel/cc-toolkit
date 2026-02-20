#!/bin/bash

# Sends a macOS native notification using osascript.
# No external dependencies or API keys required.

# Reads hook JSON from stdin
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

osascript -e "display notification \"$MESSAGE\" with title \"$TITLE\""
