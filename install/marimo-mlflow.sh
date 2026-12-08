#!/usr/bin/env bash
# Data science workspace for local agents, in ds/: marimo (with `marimo pair`), MLflow,
# scikit-learn + skrub + skore, and the skore-skills ML harness (probabl-ai/skore-skills).
# The mlflow skill is in .agents/skills/ at the repo root. This script fetches the two
# third-party skill sets, which are not committed: marimo-pair (marimo-team, Apache-2.0,
# pinned commit) into .agents/skills/marimo-pair/, and the skore skills (probabl, BSD-3,
# latest release) into ds/.agents/skills/.
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
command -v uv >/dev/null || { echo "uv not found; run install/base.sh first" >&2; exit 1; }
cd "$REPO_ROOT/ds"
uv sync
uv run marimo --version
uv run mlflow --version
uv run marimo pair --help >/dev/null && echo "marimo pair: ok"
uv run skore --version

# marimo-pair skill, pinned. Only SKILL.md and reference/ are kept; its scripts/ are deprecated.
MP_REV=f7b86bdceddbeb868cdde3343cf964762438117e  # marimo-team/marimo-pair main on 2026-12-08
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
git clone -q https://github.com/marimo-team/marimo-pair "$tmp/src"
git -C "$tmp/src" checkout -q "$MP_REV"
dst="$REPO_ROOT/.agents/skills/marimo-pair"
rm -rf "$dst"; mkdir -p "$dst"
cp "$tmp/src/skills/marimo-pair/SKILL.md" "$dst/"; cp -r "$tmp/src/skills/marimo-pair/reference" "$dst/"
echo "marimo-pair skill: $MP_REV"

# model pack: frame, build, smoke-test, evaluate, audit. data_analysis pack: explore.
uv run skore skills install model data_analysis --agent pi
uv run skore skills install model data_analysis --agent claude-code   # ds/.claude/skills/
# Claude Code reads .claude/skills/: link the marimo-pair and mlflow skills there too.
mkdir -p "$REPO_ROOT/.claude/skills"
ln -sfn ../../.agents/skills/marimo-pair "$REPO_ROOT/.claude/skills/marimo-pair"
ln -sfn ../../.agents/skills/mlflow "$REPO_ROOT/.claude/skills/mlflow"
echo "Start with: scripts/ds-serve, then run pi from ds/"
