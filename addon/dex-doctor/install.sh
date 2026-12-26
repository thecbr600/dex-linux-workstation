#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

if [ -f "/etc/debian_version" ] || [ ! -d "/data/data/com.termux/files/usr" ]; then
  echo "Please run this script directly in the Termux app (not inside Debian PRoot)."
  exit 1
fi

REPO_RAW="${DEX_REPO_RAW:-https://raw.githubusercontent.com/thecbr600/dex-linux-workstation/main/addon/dex-doctor}"
SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

echo "[1/3] Installing dex-doctor and dex-repair on Termux host..."
mkdir -p "$HOME/bin"
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/bin/dex-doctor" ]; then
  cp -f "$SCRIPT_DIR/bin/dex-doctor" "$HOME/bin/dex-doctor"
else
  curl -fsSL "$REPO_RAW/bin/dex-doctor" -o "$HOME/bin/dex-doctor"
fi
chmod +x "$HOME/bin/dex-doctor"
ln -sf dex-doctor "$HOME/bin/dex-repair"

if ! grep -qxF 'export PATH="$HOME/bin:$PATH"' "$HOME/.bashrc" 2>/dev/null; then
  if [ -s "$HOME/.bashrc" ] && [ -n "$(tail -c 1 "$HOME/.bashrc" 2>/dev/null || true)" ]; then
    printf '\n' >> "$HOME/.bashrc"
  fi
  printf 'export PATH="$HOME/bin:$PATH"\n' >> "$HOME/.bashrc"
fi

echo "[2/3] Installing dex-doctor and dex-repair in PRoot Debian..."
if command -v proot-distro >/dev/null 2>&1 && proot-distro login debian -- true >/dev/null 2>&1; then
  proot-distro login debian --shared-tmp -- bash -euo pipefail -c '
    cp -f /data/data/com.termux/files/home/bin/dex-doctor /usr/local/bin/dex-doctor
    chmod +x /usr/local/bin/dex-doctor
    ln -sf dex-doctor /usr/local/bin/dex-repair
  '
else
  echo "Note: Debian PRoot container not found, skipping guest installation."
fi

echo "[3/3] Running initial preflight check..."
"$HOME/bin/dex-doctor" --all || true
echo ""
echo "DeX Doctor installed! Available commands in Termux and Debian:"
echo "  dex-doctor [--all] [--report]   Read-only diagnostics"
echo "  dex-repair [--all]              Safe auto-repair with verification"