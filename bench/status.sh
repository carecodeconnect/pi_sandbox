#!/usr/bin/env bash
# One-screen progress of the benchmark runs: which run is active, and passed/done per run.
#   bench/status.sh [RUN_DIR]     default: newest /mnt/data/pi_sandbox-run-*
set -u
D="${1:-$(ls -d /mnt/data/pi_sandbox-run-* 2>/dev/null | tail -1)}"
[ -d "$D" ] || { echo "no run directory found" >&2; exit 1; }
date '+%a %d %b %H:%M'
active=$(ps -eo etime,args | grep '[h]arbor run' | head -1)
if [ -n "$active" ]; then
  echo "running: $(echo "$active" | grep -o -E '\-a [a-z0-9-]+ -m [^ ]+') for $(echo "$active" | awk '{print $1}')"
else echo "running: nothing"; fi
printf '%-34s %6s %5s %8s\n' run passed done timeouts
for d in "$D"/jobs-python/*; do
  [ -d "$d" ] || continue
  case "$(basename "$d")" in oracle|preflight*) continue ;; esac
  n=$(find "$d" -name reward.txt | wc -l)
  p=$(find "$d" -name reward.txt -exec cat {} + 2>/dev/null | grep -c '^1')
  t=$(find "$d" -name exception.txt -exec grep -l -m1 AgentTimeoutError {} + 2>/dev/null | wc -l)
  printf '%-34s %6s %5s %8s\n' "$(basename "$d")" "$p" "$n/34" "$t"
done
nvidia-smi --query-gpu=utilization.gpu,memory.used,temperature.gpu --format=csv,noheader 2>/dev/null | sed 's/^/gpu: /'
