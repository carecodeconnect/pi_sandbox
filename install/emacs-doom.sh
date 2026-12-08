#!/usr/bin/env bash
# Doom Emacs + agent-shell + pi. Idempotent. Needs emacs, git, node and pi.
# Fresh machine: installs pinned Doom and this repo's config.
# Existing Doom config: only adds pi-local.el, python-local.el, voice-local.el, ui-local.el, lang-local.el, ds-local.el and their load! lines (with backup);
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
for f in pi-local python-local voice-local ui-local lang-local ds-local; do
  dst="$DOOMDIR/$f.el"
  if [[ "$(readlink -f "$dst" 2>/dev/null)" != "$SRC/$f.el" ]]; then
    if [[ -e "$dst" || -L "$dst" ]]; then mv "$dst" "$dst.backup-$(date +%Y%m%dT%H%M%S)"; fi
    ln -s "$SRC/$f.el" "$dst"
  fi
done
if ! grep -qF '(load! "pi-local")' "$DOOMDIR/config.el"; then
  cp "$DOOMDIR/config.el" "$DOOMDIR/config.el.backup-$(date +%Y%m%dT%H%M%S)"
  printf '\n;; pi + local models via agent-shell: SPC o p / o P / o M\n(load! "pi-local")\n' >> "$DOOMDIR/config.el"
fi
if ! grep -qF '(load! "python-local")' "$DOOMDIR/config.el"; then
  cp "$DOOMDIR/config.el" "$DOOMDIR/config.el.backup-$(date +%Y%m%dT%H%M%S)"
  printf '\n;; Python: Eglot with ty + Ruff (uv projects)\n(load! "python-local")\n' >> "$DOOMDIR/config.el"
fi
if ! grep -qF '(load! "voice-local")' "$DOOMDIR/config.el"; then
  cp "$DOOMDIR/config.el" "$DOOMDIR/config.el.backup-$(date +%Y%m%dT%H%M%S)"
  printf '\n;; Voice: dictate with whisper.el, SPC o v (build with install/whisper-el.sh)\n(load! "voice-local")\n' >> "$DOOMDIR/config.el"
fi
if ! grep -qF '(load! "ui-local")' "$DOOMDIR/config.el"; then
  cp "$DOOMDIR/config.el" "$DOOMDIR/config.el.backup-$(date +%Y%m%dT%H%M%S)"
  printf '\n;; Sidebar (SPC o e) and emoji images\n(load! "ui-local")\n' >> "$DOOMDIR/config.el"
fi
if ! grep -qF '(load! "lang-local")' "$DOOMDIR/config.el"; then
  cp "$DOOMDIR/config.el" "$DOOMDIR/config.el.backup-$(date +%Y%m%dT%H%M%S)"
  printf '\n;; Go, Rust, TypeScript and web: language servers and test keys\n(load! "lang-local")\n' >> "$DOOMDIR/config.el"
fi
if ! grep -qF '(load! "ds-local")' "$DOOMDIR/config.el"; then
  cp "$DOOMDIR/config.el" "$DOOMDIR/config.el.backup-$(date +%Y%m%dT%H%M%S)"
  printf '\n;; Data science files: code cells, CSV, Quarto\n(load! "ds-local")\n' >> "$DOOMDIR/config.el"
fi
# Python language servers for python-local.el: ty, Ruff, and rass to combine them
if command -v uv >/dev/null; then
  for t in ty ruff rassumfrassum; do uv tool install -q "$t"; done
else
  echo "warning: uv not found; install ty, ruff and rassumfrassum yourself for Python LSP" >&2
fi
for p in shell-maker acp agent-shell eglot-python-preset whisper all-the-icons emojify jest-test-mode code-cells csv-mode quarto-mode mermaid-mode feature-mode; do
  if ! grep -qE "^\(package! $p[ )]" "$DOOMDIR/packages.el"; then
    grep -E "^\(package! $p[ )]" "$SRC/packages.el" >> "$DOOMDIR/packages.el"
    new_doom=1
  fi
done
# Magit is a Doom module, not a package: it only needs to be switched on in init.el.
if ! grep -qE '^[[:space:]]*\(?magit' "$DOOMDIR/init.el"; then
  echo "note: Magit is off in $DOOMDIR/init.el; uncomment 'magit' under :tools, then run 'doom sync'" >&2
fi
# Language modules are switched on in init.el too; list the ones that are off.
for m in '(lsp +eglot)' '(go +lsp)' '(rust +lsp)' '(javascript +lsp)' web json yaml docker debugger format; do
  if ! grep -qE "^[[:space:]]*${m//[()+]/.}" "$DOOMDIR/init.el"; then
    echo "note: Doom module $m is off in $DOOMDIR/init.el; switch it on, then run 'doom sync'" >&2
  fi
done
# Treemacs (project sidebar, SPC o e) is a Doom module too.
if ! grep -qE '^[[:space:]]*\(?treemacs' "$DOOMDIR/init.el"; then
  echo "note: treemacs is off in $DOOMDIR/init.el; uncomment 'treemacs' under :ui, then run 'doom sync'" >&2
fi
if ! grep -qE "^\(package! nose :disable t\)" "$DOOMDIR/packages.el"; then
  echo "(package! nose :disable t)" >> "$DOOMDIR/packages.el"; new_doom=1
fi
if [[ "$new_doom" == 1 ]]; then DOOMDIR="$DOOMDIR" "$EMACSDIR/bin/doom" sync --force; fi
# Icon fonts for the sidebar, modeline and file lists: the same as running
# M-x nerd-icons-install-fonts and M-x all-the-icons-install-fonts. Downloads into
# ~/.local/share/fonts, once.
if [[ ! -e "$HOME/.local/share/fonts/NFM.ttf" || ! -e "$HOME/.local/share/fonts/all-the-icons.ttf" ]]; then
  icon_paths=()
  for d in "$EMACSDIR"/.local/straight/build-*/nerd-icons "$EMACSDIR"/.local/straight/build-*/all-the-icons; do
    [[ -d "$d" ]] && icon_paths+=(-L "$d")
  done
  emacs --batch "${icon_paths[@]}" \
    --eval "(progn (require 'nerd-icons) (nerd-icons-install-fonts t) (require 'all-the-icons) (all-the-icons-install-fonts t))" \
    || echo "warning: could not install icon fonts; run the two M-x commands above in Emacs" >&2
fi
# Emoji images for emojify: the same as running M-x emojify-download-emoji. Once.
emoji_dir="$EMACSDIR/.local/cache/emojis"
if ! ls "$emoji_dir"/*/ >/dev/null 2>&1; then
  emoji_paths=()
  for d in "$EMACSDIR"/.local/straight/build-*/emojify "$EMACSDIR"/.local/straight/build-*/ht \
           "$EMACSDIR"/.local/straight/build-*/dash; do
    [[ -d "$d" ]] && emoji_paths+=(-L "$d")
  done
  emacs --batch "${emoji_paths[@]}" \
    --eval "(progn (require 'emojify) (setq emojify-emojis-dir \"$emoji_dir/\") (emojify-download-emoji emojify-emoji-set))" \
    || echo "warning: could not download emoji images; run M-x emojify-download-emoji in Emacs" >&2
fi
echo "done. For Go, Rust and TypeScript tools run install/emacs-langs.sh."
echo "Restart Emacs (or M-x doom/reload), then SPC o p"
