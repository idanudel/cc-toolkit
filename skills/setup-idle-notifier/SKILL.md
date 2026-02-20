---
name: setup-idle-notifier
description: Set up idle notifications for Claude Code. Triggers when the user wants push notifications, idle alerts, or to be notified when Claude is waiting for input (permission prompts, questions). Guides through choosing a notifier (Pushover, macOS, or custom) and configuring the wait time.
user_invocable: true
---

# Setup Idle Notifier

You are helping the user set up an idle notification system for Claude Code. When Claude is waiting for user input (permission prompts, questions), the system waits a configurable number of seconds and then sends a notification if the user hasn't responded.

## Important Paths

- **Skill scripts source**: `~/.claude/skills/setup-idle-notifier/scripts/`
- **Runtime install dir**: `~/.claude/hooks/idle-notifier/`
- **Settings file**: `~/.claude/settings.json`

## Setup Workflow

Follow these steps interactively. Ask the user each question and wait for their response before proceeding.

### Step 1: Ask Wait Time

Ask the user how many seconds to wait before sending a notification. Suggest a default of 60 seconds and note the valid range is 10-300. This will be set as the `CLAUDE_IDLE_WAIT_SECONDS` environment variable.

### Step 2: Ask Notifier Type

Ask the user which notification method they want:

1. **Pushover** — Push notifications to phone/desktop via the Pushover API. Requires a Pushover account, API token, and user key.
2. **macOS Native** — Uses `osascript` to show a native macOS notification banner. No setup required, but only works on macOS and only when you're at your Mac.
3. **Custom** — A template script you can edit to send notifications however you want (Slack, Discord, email, sound, etc.). Defaults to logging to `/tmp/claude-notifications.log`.

### Step 3: Collect Pushover Credentials (if applicable)

If the user chose Pushover, ask them for:
- **PUSHOVER_API_TOKEN** — their Pushover application API token
- **PUSHOVER_USER_KEY** — their Pushover user key

Tell them these will need to be exported in their shell profile.

### Step 4: Install Scripts

Run the following commands:

```bash
# Create the runtime directory
mkdir -p ~/.claude/hooks/idle-notifier

# Copy all scripts from the skill source
cp ~/.claude/skills/setup-idle-notifier/scripts/notify-trigger.sh ~/.claude/hooks/idle-notifier/
cp ~/.claude/skills/setup-idle-notifier/scripts/pushover-notifier.sh ~/.claude/hooks/idle-notifier/
cp ~/.claude/skills/setup-idle-notifier/scripts/mac-notifier.sh ~/.claude/hooks/idle-notifier/
cp ~/.claude/skills/setup-idle-notifier/scripts/custom-notifier.sh ~/.claude/hooks/idle-notifier/

# Make all scripts executable
chmod +x ~/.claude/hooks/idle-notifier/*.sh

# Create symlink to chosen notifier
# For Pushover:
ln -sf pushover-notifier.sh ~/.claude/hooks/idle-notifier/notifier.sh
# For macOS:
ln -sf mac-notifier.sh ~/.claude/hooks/idle-notifier/notifier.sh
# For Custom:
ln -sf custom-notifier.sh ~/.claude/hooks/idle-notifier/notifier.sh
```

Use the appropriate `ln -sf` command based on the user's choice from Step 2.

### Step 5: Merge Hook into settings.json

Run this python3 command to safely merge the Notification hook into `~/.claude/settings.json`, preserving all existing settings:

```bash
python3 -c "
import json, os, shutil

settings_path = os.path.expanduser('~/.claude/settings.json')

# Read existing settings or start fresh
if os.path.exists(settings_path):
    with open(settings_path) as f:
        settings = json.load(f)
    # Create backup
    shutil.copy2(settings_path, settings_path + '.backup')
else:
    settings = {}

# Define the hook entry
hook_entry = {
    'matcher': 'permission_prompt|elicitation_dialog',
    'hooks': [
        {
            'type': 'command',
            'command': os.path.expanduser('~/.claude/hooks/idle-notifier/notify-trigger.sh')
        }
    ]
}

# Ensure hooks.Notification exists
settings.setdefault('hooks', {})

# Replace or add the Notification hook list
# Check if an idle-notifier hook already exists and replace it, otherwise append
notif_hooks = settings['hooks'].get('Notification', [])
updated = False
for i, entry in enumerate(notif_hooks):
    for h in entry.get('hooks', []):
        if 'idle-notifier' in h.get('command', ''):
            notif_hooks[i] = hook_entry
            updated = True
            break
    if updated:
        break

if not updated:
    notif_hooks.append(hook_entry)

settings['hooks']['Notification'] = notif_hooks

with open(settings_path, 'w') as f:
    json.dump(settings, f, indent=2)
    f.write('\n')

print('Settings updated successfully.')
if os.path.exists(settings_path + '.backup'):
    print('Backup saved to ' + settings_path + '.backup')
"
```

### Step 6: Configure Environment Variables

Tell the user to add the following to their shell profile (`~/.zshrc`, `~/.bashrc`, or similar):

```bash
export CLAUDE_IDLE_WAIT_SECONDS=<chosen-wait-time>
```

If they chose Pushover, also remind them to add:

```bash
export PUSHOVER_API_TOKEN="<their-token>"
export PUSHOVER_USER_KEY="<their-key>"
```

Remind them to run `source ~/.zshrc` (or their relevant profile) or open a new terminal for changes to take effect.

### Step 7: Verify Installation

Run these commands to verify everything is set up correctly:

```bash
# List installed files and confirm symlink
ls -la ~/.claude/hooks/idle-notifier/

# Show the hook configuration in settings
cat ~/.claude/settings.json
```

Then offer to test the notifier by running:

```bash
echo '{"title":"Test Notification","message":"Idle notifier is working!","session_id":"test","transcript_path":"/dev/null","cwd":"'$(pwd)'"}' | ~/.claude/hooks/idle-notifier/notifier.sh
```

### Step 8: Summary

After setup is complete, summarize what was configured:
- Notifier type
- Wait time in seconds
- Where scripts are installed
- Remind them that changing `CLAUDE_IDLE_WAIT_SECONDS` adjusts the delay without reinstalling
- To switch notifiers, they can re-run this skill or manually change the symlink: `ln -sf <type>-notifier.sh ~/.claude/hooks/idle-notifier/notifier.sh`
