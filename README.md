# cc-toolkit

A collection of custom skills and hooks for Claude Code.

## Skills

### setup-idle-notifier

Guides you through setting up idle notifications for Claude Code. When Claude is waiting for input (permission prompts, questions) and you don't respond within a configurable time, it sends a notification.

**Notifier options:**
- **Pushover** — push notifications to phone/desktop via the Pushover API
- **macOS Native** — native notification banners via `osascript`
- **Custom** — editable template for Slack, Discord, email, sound, etc.

**Usage:** Copy the `skills/setup-idle-notifier/` directory to `~/.claude/skills/` and invoke the skill from Claude Code. It will walk you through the setup interactively.

## Installation

```bash
cp -r skills/setup-idle-notifier ~/.claude/skills/
```

Then start a Claude Code session and ask it to set up idle notifications.
