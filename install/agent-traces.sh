#!/usr/bin/env bash
# Agent traces in the local MLflow server: each Claude Code, OpenCode and pi session
# becomes a trace (steps, tool calls, tokens, timing) in the MLflow experiment "agents".
# Nothing leaves the machine. Needs scripts/ds-serve running. Idempotent.
#   ./install/agent-traces.sh          set up all three
#   ./install/agent-traces.sh off      turn Claude Code tracing off again
# Traces hold prompts and tool output (Claude Code, OpenCode) and are visible to anyone
# who can open the MLflow UI, including over scripts/ds-share.
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MLFLOW_URL="${MLFLOW_URL:-http://127.0.0.1:5000}"
export MLFLOW_DISABLE_TELEMETRY=true DO_NOT_TRACK=true

if [ "${1:-}" = off ]; then
  (cd "$REPO_ROOT/ds" && uv run mlflow autolog claude -d "$REPO_ROOT" --disable)
  echo "OpenCode: remove \"@mlflow/opencode\" from ~/.config/opencode/opencode.json"
  echo "pi: unset PI_OTEL_ENABLE, or delete config/agent-traces.env"
  exit 0
fi
curl -sf "$MLFLOW_URL/health" >/dev/null || { echo "MLflow is not running: scripts/tmux-run ds scripts/ds-serve" >&2; exit 1; }

# 1. Claude Code: MLflow's own plugin. Settings go in .claude/settings.local.json, which
#    is not committed, because the server address and experiment id are per machine.
(cd "$REPO_ROOT/ds" && uv run mlflow autolog claude -d "$REPO_ROOT" -u "$MLFLOW_URL" -n agents --local -y) | grep -E "Experiment|plugin"
exp="$(curl -sf "$MLFLOW_URL/api/2.0/mlflow/experiments/get-by-name?experiment_name=agents" | sed -n 's/.*"experiment_id": *"\([0-9]*\)".*/\1/p')"
[ -n "$exp" ] || { echo "could not read the id of the agents experiment" >&2; exit 1; }

# 2. OpenCode: MLflow's plugin, plus a two-line local plugin that gives it the server
#    address and experiment id, so no shell profile has to export them.
oc="$HOME/.config/opencode"
if [ -f "$oc/opencode.json" ] && command -v npm >/dev/null; then
  (cd "$oc" && npm install --silent @mlflow/opencode@0.5.0)
  mkdir -p "$oc/plugins"
  cat > "$oc/plugins/mlflow-env.js" <<JS
// Written by agentic-ds-workbench install/agent-traces.sh: where @mlflow/opencode sends traces.
process.env.MLFLOW_TRACKING_URI ??= "$MLFLOW_URL";
process.env.MLFLOW_EXPERIMENT_ID ??= "$exp";
export const MlflowEnv = async () => ({});
JS
  tmp="$(mktemp)"
  jq '.plugin = ((.plugin // []) + ["@mlflow/opencode"] | unique)' "$oc/opencode.json" > "$tmp" && cat "$tmp" > "$oc/opencode.json"; rm -f "$tmp"
  echo "OpenCode: @mlflow/opencode enabled"
else
  echo "OpenCode: no ~/.config/opencode/opencode.json, skipped (run install/opencode.sh first)"
fi

# 3. pi: a community OpenTelemetry extension (@desek/pi-opentelemetry, Apache-2.0),
#    installed for this project. It sends nothing until the variables below are set.
#    MLflow accepts traces only, over HTTP, so metrics and logs are switched off.
if command -v pi >/dev/null; then
  (cd "$REPO_ROOT" && pi install npm:@desek/pi-opentelemetry@0.1.1 -l --approve >/dev/null)
  cat > "$REPO_ROOT/config/agent-traces.env" <<ENV
# Written by install/agent-traces.sh. Sourced by scripts/t3-serve; for a terminal:
#   source config/agent-traces.env && pi
# pi sends one trace per prompt to the local MLflow server. Prompt and tool content
# are not included unless you also set OTEL_LOG_USER_PROMPTS=1 and OTEL_LOG_TOOL_DETAILS=1.
export PI_OTEL_ENABLE=1
export OTEL_METRICS_EXPORTER=none
export OTEL_LOGS_EXPORTER=none
export OTEL_EXPORTER_OTLP_TRACES_PROTOCOL=http/protobuf
export OTEL_EXPORTER_OTLP_TRACES_ENDPOINT=$MLFLOW_URL/v1/traces
export OTEL_EXPORTER_OTLP_HEADERS=x-mlflow-experiment-id=$exp
ENV
  echo "pi: extension installed; settings in config/agent-traces.env"
else
  echo "pi: not found, skipped"
fi
echo "Traces: $MLFLOW_URL/#/experiments/$exp/traces"
