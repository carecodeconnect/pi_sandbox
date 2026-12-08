#!/usr/bin/env bash
# Python-only benchmark: the 34 Python tasks of Aider Polyglot (Exercism) via Harbor,
# run with pi on one local model. Same harness as bench/terminal-bench.sh.
#   bench/python-bench.sh MODEL [extra harbor args]          ollama model (needs scripts/ollama-docker-bridge)
#   ENDPOINT=http://172.17.0.1:8080 bench/python-bench.sh ALIAS   llama-server bound to the docker bridge
#   HARNESS=terminus-2 bench/python-bench.sh MODEL         other harness: pi (default) | opencode | aider | terminus-2
#   bench/python-bench.sh MODEL --ak reasoning_effort=medium  thinking on (pi runs with it off by default)
#   bench/python-bench.sh oracle                             reference solutions, checks the setup
# Task list: bench/python-tasks.txt. Results go to $OUT (default ./jobs-python/<model>).
set -euo pipefail
export DATASET=aider-polyglot@1.0
model="${1:?usage: $0 MODEL|oracle [harbor args]}"; shift
here="$(cd "$(dirname "$0")" && pwd)"
I=(); while read -r t; do [ -n "$t" ] && I+=(-i "$t"); done < "$here/python-tasks.txt"
out="${OUT:-jobs-python/$model}"
if [ "$model" = oracle ]; then
  exec "$here/terminal-bench.sh" oracle none "${I[@]}" -y -o "$out" "$@"
fi
exec "$here/terminal-bench.sh" "${HARNESS:-pi}" "$model" "${I[@]}" -y \
  --agent-setup-timeout-multiplier 5 -o "$out" "$@"
