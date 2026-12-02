#!/usr/bin/env bash
# Qwen3.6-35B-A3B for pi on the P53. Idempotent.
#   install/qwen36.sh              ollama (~23 GB)
#   install/qwen36.sh --llamacpp   also the GGUF for llama-server (~22 GB more)
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v ollama >/dev/null || { echo "error: install ollama first" >&2; exit 1; }
ollama pull qwen3.6:35b
tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
# 64k context; sampling = Qwen's "precise coding" settings.
cat > "$tmp" <<'M'
FROM qwen3.6:35b
PARAMETER num_ctx 65536
PARAMETER temperature 0.6
PARAMETER top_p 0.95
PARAMETER top_k 20
PARAMETER presence_penalty 0
M
ollama create qwen3.6-35b-64k -f "$tmp"

src="$REPO_ROOT/config/models.json"; dst="$HOME/.pi/agent/models.json"
mkdir -p "$(dirname "$dst")"
if [[ "$(readlink -f "$dst" 2>/dev/null)" != "$src" ]]; then
  if [[ -e "$dst" || -L "$dst" ]]; then mv "$dst" "$dst.backup-$(date +%Y%m%dT%H%M%S)"; fi
  ln -s "$src" "$dst"
fi

if [[ "${1:-}" == --llamacpp ]]; then
  dir="${MODEL_DIR:-/mnt/data/models}"; f=Qwen3.6-35B-A3B-UD-Q4_K_M.gguf
  mkdir -p "$dir"
  if [[ ! -f "$dir/$f" ]]; then
    curl -fL -C - -o "$dir/$f.part" "https://huggingface.co/unsloth/Qwen3.6-35B-A3B-GGUF/resolve/main/$f"
    mv "$dir/$f.part" "$dir/$f"
  fi
fi
echo "done: pi --provider local-ollama --model qwen3.6-35b-64k"
