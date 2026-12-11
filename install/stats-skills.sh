#!/usr/bin/env bash
# Install third-party statistical skill sets next to the skore-skills harness (docs/22).
# Each is pinned to a commit and copied into .agents/skills/<name>/, which is not committed.
# Only SKILL.md and its reading material (references/, assets/, templates/) are copied:
# bundled scripts are left out, so nothing third-party runs unless you add it on purpose.
#   install/stats-skills.sh
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DST="$REPO_ROOT/.agents/skills"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

fetch() {  # fetch REPO REV SRC_DIR NAME
  local repo=$1 rev=$2 src=$3 name=$4
  local dir="$tmp/${repo//\//_}"
  if [ ! -d "$dir" ]; then
    git clone -q "https://github.com/$repo" "$dir"
    git -C "$dir" checkout -q "$rev"
  fi
  rm -rf "${DST:?}/$name"; mkdir -p "$DST/$name"
  cp "$dir/$src/SKILL.md" "$DST/$name/"
  for sub in references assets templates; do
    [ -d "$dir/$src/$sub" ] && cp -r "$dir/$src/$sub" "$DST/$name/"
  done
  mkdir -p "$REPO_ROOT/.claude/skills"
  ln -sfn "../../.agents/skills/$name" "$REPO_ROOT/.claude/skills/$name"
  echo "$name: $repo@${rev:0:12}"
}

# PyMC Labs: Bayesian modelling, priors, diagnostics (MIT).
PYMC=267cfaf43f7aaa19c6abfbc77d8edc183c228bb9   # pymc-devs/pymc-agent-skills main on 2026-12-11
for s in pymc-modeling prior-elicitation arviz-diagnostics; do
  fetch pymc-devs/pymc-agent-skills "$PYMC" "skills/$s" "$s"
done

# Statistical methodology: test choice, experimental design, causal inference, regression (MIT).
MAGNUS=40d68483ff04e9f34487df1f06927aa717593cda  # magnus919/agent-skills main on 2026-12-11
fetch magnus919/agent-skills "$MAGNUS" data-scientist data-scientist

# Analytics checks: data quality, assumptions log, A/B tests (MIT).
NIMROD=9449d363e1ae43cf1706c73bebc16774e339c427  # nimrodfisher/data-analytics-skills main on 2026-12-11
fetch nimrodfisher/data-analytics-skills "$NIMROD" 01-data-quality-validation/data-quality-audit data-quality-audit
fetch nimrodfisher/data-analytics-skills "$NIMROD" 02-documentation-knowledge/analysis-assumptions-log analysis-assumptions-log
fetch nimrodfisher/data-analytics-skills "$NIMROD" 03-data-analysis-investigation/ab-test-analysis ab-test-analysis
