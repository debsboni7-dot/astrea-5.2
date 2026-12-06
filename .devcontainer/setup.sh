#!/usr/bin/env bash
set -euo pipefail

echo "== ASTREA Codespace setup =="

if ! command -v mammouth >/dev/null 2>&1; then
  echo "Installing Mammouth Code from its official installer..."
  curl -fsSL "https://code.mammouth.ai/install.sh" | bash
else
  echo "Mammouth Code is already installed."
fi

if ! grep -q 'export PATH="$HOME/.mammouth/bin:$PATH"' "$HOME/.bashrc" 2>/dev/null; then
  printf '\nexport PATH="$HOME/.mammouth/bin:$PATH"\n' >> "$HOME/.bashrc"
fi

echo
echo "Setup complete."
echo "Next: open a NEW terminal, run: mammouth"
echo "Mammouth Code will ask you to configure its Mammouth API access."
echo "Never commit API keys or paste them into repository files."
