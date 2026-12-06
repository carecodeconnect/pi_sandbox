#!/usr/bin/env bash
# Doom Emacs + agent-shell + pi. Idempotent. Needs emacs, git, node and pi.
# Fresh machine: installs pinned Doom and this repo's config.
# Existing Doom config: only adds pi-local.el and one load! line (with backup);
# never overwrites your init.el, packages.el or config.el.
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$REPO_ROOT/emacs/doom"
DOOM_REV=6d98984005f85136851613be0541c63547d41dd4
PI_ACP_VERSION=0.0.35
DOOMDIR="${DOOMDIR:-$HOME/.config/doom}"
EMACSDIR="${EMACSDIR:-$HOME/.config/emacs}"

for c in emacs git npm pi; do
  command -v "$c" >/dev/null || { echo "error: $c not on PATH" >&2; exit 1; }
done
if [[ "$(npm ls -g pi-acp --depth=0 2>/dev/null)" != *"pi-acp@$PI_ACP_VERSION"* ]]; then
  npm install -g --ignore-scripts "pi-acp@$PI_ACP_VERSION"
fi

new_doom=0
if [[ ! -x "$EMACSDIR/bin/doom" ]]; then
  [[ ! -e "$EMACSDIR" ]] || { echo "error: $EMACSDIR exists but is not Doom" >&2; exit 1; }
  git clone https://github.com/doomemacs/doomemacs "$EMACSDIR"
  git -C "$EMACSDIR" checkout "$DOOM_REV"
  new_doom=1
fi

if [[ ! -e "$DOOMDIR/init.el" ]]; then
  mkdir -p "$DOOMDIR"
  cp "$SRC"/*.el "$DOOMDIR/"
  new_doom=1
fi
dst="$DOOMDIR/pi-local.el"
if [[ "$(readlink -f "$dst" 2>/dev/null)" != "$SRC/pi-local.el" ]]; then
  if [[ -e "$dst" || -L "$dst" ]]; then mv "$dst" "$dst.backup-$(date +%Y%m%dT%H%M%S)"; fi
  ln -s "$SRC/pi-local.el" "$dst"
fi
if ! grep -qF '(load! "pi-local")' "$DOOMDIR/config.el"; then
  cp "$DOOMDIR/config.el" "$DOOMDIR/config.el.backup-$(date +%Y%m%dT%H%M%S)"
  printf '\n;; pi + local models via agent-shell: SPC o p / o P / o M\n(load! "pi-local")\n' >> "$DOOMDIR/config.el"
fi
for p in shell-maker acp agent-shell; do
  if ! grep -qE "^\(package! $p[ )]" "$DOOMDIR/packages.el"; then
    grep -E "^\(package! $p[ )]" "$SRC/packages.el" >> "$DOOMDIR/packages.el"
    new_doom=1
  fi
done
if [[ "$new_doom" == 1 ]]; then DOOMDIR="$DOOMDIR" "$EMACSDIR/bin/doom" sync --force; fi
echo "done. Restart Emacs (or M-x doom/reload), then SPC o p"
