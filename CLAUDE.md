# cc-toolkit

A collection of Claude Code skills and extensions.

## Repository Structure

- `skills/` — Claude Code skills (each subdirectory contains a `SKILL.md` and supporting scripts)
  - `setup-idle-notifier/` — Interactive setup for idle notifications (Pushover, macOS native, or custom)

## Conventions

- Skills follow the Claude Code skill format: a `SKILL.md` with frontmatter (`name`, `description`, `user_invocable`) and a body with instructions.
- Shell scripts should target `bash` and use `python3` for JSON parsing.
- Scripts that are installed at runtime go to `~/.claude/hooks/<skill-name>/`.
- Configuration is merged into `~/.claude/settings.json` (with backup).
