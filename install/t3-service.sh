#!/usr/bin/env bash
# Run the T3 Code server as a systemd user service, so it starts at boot and is restarted
# if it dies. Bound to the Tailscale address only, telemetry off (scripts/t3-serve
# --foreground). No sudo. Idempotent. See docs/17-phone-access-t3code.md.
#   install/t3-service.sh            write and enable the unit; start it if T3 is not running
#   systemctl --user status t3-serve       journalctl --user -u t3-serve -f
#   systemctl --user restart t3-serve      (this ends the agent sessions T3 is running)
#   undo: systemctl --user disable --now t3-serve && rm ~/.config/systemd/user/t3-serve.service
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
command -v t3 >/dev/null || { echo "t3 not found; run install/t3code.sh" >&2; exit 1; }
unit="$HOME/.config/systemd/user/t3-serve.service"
mkdir -p "$(dirname "$unit")"
[ -e "$unit" ] && cp -p "$unit" "$unit.bak-$(date +%Y%m%dT%H%M%S)"
# A login shell starts it, so the server and the agents it launches get the same PATH as a
# terminal (t3, pi, opencode, claude, node). No secrets are written here.
cat > "$unit" <<UNIT
[Unit]
Description=T3 Code server (agentic-ds-workbench scripts/t3-serve --foreground, Tailscale only)
# Tailscale may not have an address yet right after boot: retry for about five minutes.
StartLimitIntervalSec=600
StartLimitBurst=20

[Service]
Type=exec
WorkingDirectory=$REPO_ROOT
ExecStart=${SHELL:-/bin/bash} -lic 'exec $REPO_ROOT/scripts/t3-serve --foreground'
Restart=on-failure
RestartSec=15

[Install]
WantedBy=default.target
UNIT
systemctl --user daemon-reload
systemctl --user enable t3-serve.service
# Without lingering, user services start at login, not at boot.
[ "$(loginctl show-user "$USER" -p Linger --value 2>/dev/null)" = yes ] ||
  echo "to start at boot without a login: sudo loginctl enable-linger $USER"
if tmux has-session -t '=t3' 2>/dev/null; then
  echo "T3 is still running in tmux session t3. To switch over (this ends running agent sessions):"
  echo "  tmux kill-session -t t3 && systemctl --user restart t3-serve"
else
  systemctl --user start t3-serve.service
  systemctl --user --no-pager status t3-serve.service | head -5
fi
