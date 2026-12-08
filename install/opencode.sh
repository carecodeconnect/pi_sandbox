#!/usr/bin/env bash
# OpenCode on the host, pointed at the local Ollama models. Idempotent; keeps an existing config.
set -euo pipefail
command -v npm >/dev/null || { echo "npm not found" >&2; exit 1; }
npm install -g opencode-ai@latest
cfg="$HOME/.config/opencode/opencode.json"
if [ -e "$cfg" ]; then echo "keeping existing $cfg"; else
  mkdir -p "$(dirname "$cfg")"
  cat > "$cfg" <<'JSON'
{
  "$schema": "https://opencode.ai/config.json",
  "share": "disabled",
  "autoupdate": false,
  "model": "ollama/qwen3.6-35b-64k",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama (local)",
      "options": { "baseURL": "http://127.0.0.1:11434/v1", "apiKey": "ollama" },
      "models": {
        "qwen3.6-35b-64k": { "name": "Qwen3.6 35B (everyday)", "tools": true },
        "qwen4-35b-64k": { "name": "Qwen4 35B (hard tasks)", "tools": true },
        "nemotron-3.5-lightning-64k": { "name": "Nemotron 3.5 Lightning", "tools": true }
      }
    }
  }
}
JSON
fi
opencode --version
