#!/usr/bin/env bash
# Language servers, linters, formatters and debuggers for the Emacs language modules
# (Go, Rust, TypeScript/JavaScript; Python is covered by install/emacs-doom.sh).
# No sudo: everything goes under your home directory. Idempotent.
#   ./install/emacs-langs.sh
set -euo pipefail
BIN="$HOME/.local/bin"; mkdir -p "$BIN"

# Go toolchain from go.dev, checksum verified, in ~/.local/go.
if ! command -v go >/dev/null; then
  command -v jq >/dev/null || { echo "error: jq not found" >&2; exit 1; }
  meta="$(curl -fsSL 'https://go.dev/dl/?mode=json')"
  file="$(echo "$meta" | jq -r '.[0].files[] | select(.os=="linux" and .arch=="amd64" and .kind=="archive") | .filename')"
  sum="$(echo "$meta" | jq -r '.[0].files[] | select(.os=="linux" and .arch=="amd64" and .kind=="archive") | .sha256')"
  tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
  curl -fsSL -o "$tmp/$file" "https://go.dev/dl/$file"
  echo "$sum  $tmp/$file" | sha256sum -c - >/dev/null
  rm -rf "$HOME/.local/go"; tar -C "$HOME/.local" -xzf "$tmp/$file"
  ln -sfn "$HOME/.local/go/bin/go" "$BIN/go"; ln -sfn "$HOME/.local/go/bin/gofmt" "$BIN/gofmt"
fi
go version

# Go: language server, debugger, linter, and the helpers Doom's go module calls.
export GOBIN="$BIN" GOFLAGS=-buildvcs=false GOTELEMETRY=off
go telemetry off 2>/dev/null || true
for tool in golang.org/x/tools/gopls@latest \
            github.com/go-delve/delve/cmd/dlv@latest \
            github.com/golangci/golangci-lint/v2/cmd/golangci-lint@latest \
            github.com/fatih/gomodifytags@latest \
            github.com/cweill/gotests/gotests@latest; do
  name="$(basename "${tool%@*}")"
  command -v "$name" >/dev/null || go install "$tool"
done

# Rust: analyzer, linter and formatter through rustup.
if command -v rustup >/dev/null; then
  rustup component add rust-analyzer clippy rustfmt rust-src >/dev/null 2>&1 || true
else
  echo "note: rustup not found; install Rust from https://rustup.rs for the rust module" >&2
fi

# TypeScript and JavaScript: compiler, language server, formatter.
if command -v npm >/dev/null; then
  for pkg in typescript typescript-language-server prettier; do
    npm ls -g "$pkg" --depth=0 >/dev/null 2>&1 || npm install -g --ignore-scripts "$pkg" >/dev/null
  done
else
  echo "note: npm not found; skipped the TypeScript tools" >&2
fi

for c in go gopls dlv golangci-lint rust-analyzer cargo tsc typescript-language-server prettier; do
  if command -v "$c" >/dev/null; then echo "ok  $c"; else echo "MISSING  $c"; fi
done
echo "done. Restart Emacs (or M-x doom/reload)."
