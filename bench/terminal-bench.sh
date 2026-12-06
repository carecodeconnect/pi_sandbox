#!/usr/bin/env bash
# Terminal-Bench 2.0 via Harbor: pi vs Claude Code on one local ollama model.
#   bench/terminal-bench.sh HARNESS MODEL [extra harbor args]
#   e.g. bench/terminal-bench.sh pi qwen3.6-35b-64k -l 5      (first 5 tasks)
# HARNESS: pi | claude-code | oracle. Agents run in containers, so ENDPOINT must be
# reachable from them (ollama listens on 127.0.0.1 only by default); see docs/15.
# Runs one task at a time: one model server, and scores must not depend on queueing.
set -euo pipefail
harness="${1:?usage: $0 HARNESS MODEL [harbor args]}"; model="${2:?model name}"; shift 2
endpoint="${ENDPOINT:-http://172.17.0.1:11434}"
common=(--dataset terminal-bench@2.0 -n 1)
case "$harness" in
  pi)
    export OPENAI_API_KEY=local
    export OPENAI_BASE_URL="$endpoint/v1"
    exec harbor run "${common[@]}" -a pi -m "openai/$model" --api-format openai_chat_completions "$@" ;;
  claude-code)
    export ANTHROPIC_API_KEY=ollama
    export ANTHROPIC_BASE_URL="$endpoint"
    exec harbor run "${common[@]}" -a claude-code -m "$model" "$@" ;;
  oracle) exec harbor run "${common[@]}" -a oracle "$@" ;;   # checks the setup, no model
  *) echo "unknown harness: $harness" >&2; exit 1 ;;
esac
