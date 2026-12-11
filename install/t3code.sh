#!/usr/bin/env bash
# T3 Code server (pingdotgg/t3code, MIT): drive pi, OpenCode and Claude Code on this machine
# from a phone. Installs a pinned release for this user (no sudo), checks its SHA256, and
# enables the Pi and OpenCode providers. Idempotent. See docs/17-phone-access-t3code.md.
set -euo pipefail
VERSION="${T3CODE_VERSION:-0.1.15}"
case "$(uname -m)" in x86_64) arch=x64 ;; aarch64|arm64) arch=arm64 ;; *) echo "unsupported CPU" >&2; exit 1 ;; esac
name="t3-$VERSION-linux-$arch"; dest="$HOME/.local/share/t3code"; bin="$HOME/.local/bin/t3"
base="https://github.com/pingdotgg/t3code/releases/download/v$VERSION"
for c in curl sha256sum tar jq; do command -v "$c" >/dev/null || { echo "$c not found" >&2; exit 1; }; done

if [ ! -x "$dest/$name/t3" ]; then
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  curl -fsSL -o "$tmp/$name.tar.gz" "$base/$name.tar.gz"
  curl -fsSL -o "$tmp/SHA256SUMS" "$base/SHA256SUMS"
  (cd "$tmp" && grep " $name.tar.gz\$" SHA256SUMS | sha256sum -c -)
  mkdir -p "$dest" && tar xzf "$tmp/$name.tar.gz" -C "$dest"
fi
mkdir -p "$(dirname "$bin")" && ln -sfn "$dest/$name/t3" "$bin"
"$bin" --version

# The phone app cannot switch on providers that are off by default, so enable them here.
# Stop the server first (systemctl --user stop t3-serve): it rewrites this file while running.
s="${T3CODE_HOME:-$HOME/.t3}/userdata/settings.json"
mkdir -p "$(dirname "$s")"; [ -e "$s" ] || echo '{}' > "$s"
jq '.providerInstances = ((.providerInstances // {}) + {pi:{driver:"pi",enabled:true}, opencode:{driver:"opencode",enabled:true}})' "$s" > "$s.new"
mv "$s.new" "$s"; chmod 600 "$s"
echo "done. Start it with install/t3-service.sh, then pair a phone with: t3 pair"
