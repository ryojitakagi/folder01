# Claude Code SessionStart hook (auto-detecting)

This folder contains a **SessionStart hook** for Claude Code on the web /
remote sessions. On every cloud session start it auto-detects the project's
tech stack and installs dependencies, so tests and linters work right away.

## Files
- `hooks/session-start.sh` — auto-detects Node/Python/Flutter/Ruby/Go/Rust and installs deps
- `settings.json` — registers the hook with Claude Code

## How to use it in another project (e.g. the AI wife app)
1. Push the target project to GitHub from your desktop.
2. Copy this whole `.claude/` folder into the project root.
3. Commit and push it to the project's **default branch** — after that, every
   future cloud session for that repo runs the hook automatically.

## Notes
- Runs **synchronously**: the session waits until deps are installed (no race
  conditions). Switch to async mode for faster startup if you prefer.
- Idempotent and non-interactive (safe to run repeatedly).
- Once your real stack is confirmed, you can trim the script to just that stack,
  or add project-specific steps (env vars via `$CLAUDE_ENV_FILE`, DB setup, etc.).
