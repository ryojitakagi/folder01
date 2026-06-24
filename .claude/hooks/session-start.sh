#!/bin/bash
# SessionStart hook for Claude Code (web / remote).
#
# Auto-detects the project's tech stack from dependency manifests and installs
# dependencies so that tests and linters work in a fresh cloud session.
#
# Runs SYNCHRONOUSLY (no async line) so dependencies are guaranteed ready
# before the agent starts working. Safe to run multiple times (idempotent),
# and never prompts for input.
set -uo pipefail

ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cd "$ROOT"

echo "[session-start] Detecting project stack in: $ROOT"
found_any=0

# Run a command, but never let a single failure abort the whole hook.
run() {
  echo "[session-start] -> $*"
  if ! "$@"; then
    echo "[session-start] WARNING: command failed: $*" >&2
  fi
}

have() { command -v "$1" >/dev/null 2>&1; }

# ---- Node.js / JavaScript / TypeScript ----------------------------------
if [ -f package.json ]; then
  found_any=1
  echo "[session-start] Detected Node.js project (package.json)"
  if [ -f pnpm-lock.yaml ] && have pnpm; then
    run pnpm install
  elif [ -f yarn.lock ] && have yarn; then
    run yarn install
  elif have npm; then
    run npm install
  else
    echo "[session-start] WARNING: no npm/pnpm/yarn found" >&2
  fi
fi

# ---- Python --------------------------------------------------------------
if [ -f poetry.lock ] && have poetry; then
  found_any=1
  echo "[session-start] Detected Poetry project"
  run poetry install
elif [ -f requirements.txt ] && have pip; then
  found_any=1
  echo "[session-start] Detected pip requirements.txt"
  run pip install -r requirements.txt
elif [ -f pyproject.toml ] && have pip; then
  found_any=1
  echo "[session-start] Detected pyproject.toml"
  run pip install -e .
fi

# ---- Flutter / Dart ------------------------------------------------------
if [ -f pubspec.yaml ]; then
  found_any=1
  if have flutter; then
    echo "[session-start] Detected Flutter project"
    run flutter pub get
  elif have dart; then
    echo "[session-start] Detected Dart project"
    run dart pub get
  else
    echo "[session-start] WARNING: pubspec.yaml found but no flutter/dart CLI" >&2
  fi
fi

# ---- Ruby ----------------------------------------------------------------
if [ -f Gemfile ] && have bundle; then
  found_any=1
  echo "[session-start] Detected Ruby project (Gemfile)"
  run bundle install
fi

# ---- Go ------------------------------------------------------------------
if [ -f go.mod ] && have go; then
  found_any=1
  echo "[session-start] Detected Go module"
  run go mod download
fi

# ---- Rust ----------------------------------------------------------------
if [ -f Cargo.toml ] && have cargo; then
  found_any=1
  echo "[session-start] Detected Rust crate"
  run cargo fetch
fi

if [ "$found_any" -eq 0 ]; then
  echo "[session-start] No known dependency manifest found - nothing to install."
  echo "[session-start] (Add your stack's install step to this script once the project is in place.)"
fi

echo "[session-start] Done."
