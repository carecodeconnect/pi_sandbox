#!/usr/bin/env bash
# Tools around the agent workflow. Idempotent.
#   tmux        long runs that survive a closed terminal (scripts/tmux-run)
#   AgentsView  local viewer, search and token stats for pi / Claude Code / OpenCode sessions
#   OpenSpec    spec-first workflow: agree a written spec with the agent before it codes
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
command -v tmux >/dev/null || echo "warning: tmux not found; install it with: sudo apt install tmux" >&2
command -v uv >/dev/null || { echo "uv not found; run install/base.sh first" >&2; exit 1; }
command -v npm >/dev/null || { echo "npm not found" >&2; exit 1; }

# AgentsView (kenn-io/agentsview, MIT). Reads the session files agents already write,
# keeps a local SQLite archive and serves its UI on 127.0.0.1:8080 only.
uv tool install -q agentsview
agentsview --version | head -1

# OpenSpec (Fission-AI/OpenSpec, MIT). Its telemetry is on by default; turn it off first.
export OPENSPEC_TELEMETRY=0
npm install -g --ignore-scripts @fission-ai/openspec@latest
openspec config set telemetry.enabled false
# Skills for pi, OpenCode and Claude Code go to .agents/skills/ and .claude/skills/ (not committed); openspec/ holds the specs.
(cd "$REPO_ROOT" && openspec init --tools pi,opencode,claude --scope project --no-animation --no-copilot-cloud .)
echo "done. AgentsView: agentsview   OpenSpec: /openspec-propose \"your idea\" in pi"
