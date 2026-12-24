#!/usr/bin/env bash
# install-opencode.sh — install the opencode-purge plugin and activate the purge prompt.
# Usage: bash install-opencode.sh [--uninstall] [--no-agents]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
PLUGIN_DIR="$CONFIG_DIR/plugins/opencode-purge"
PROMPT_DIR="$CONFIG_DIR/opencode-purge"
PROMPT_FILE="$PROMPT_DIR/prompt.md"
AGENTS_FILE="$CONFIG_DIR/AGENTS.md"
UNINSTALL=0
NO_AGENTS=0
for arg in "$@"; do
  case "$arg" in
    --uninstall) UNINSTALL=1 ;;
    --no-agents) NO_AGENTS=1 ;;
    -h|--help) sed -n '2,3p' "$0"; exit 0 ;;
    *) echo "unknown flag: $arg" >&2; exit 2 ;;
  esac
done

if [ "$UNINSTALL" = 1 ]; then
  rm -rf "$PLUGIN_DIR" "$PROMPT_DIR"
  if [ -f "$AGENTS_FILE" ]; then
    python3 - "$AGENTS_FILE" <<'PY'
import sys
p = sys.argv[1]
text = open(p, encoding="utf-8").read()
idx = text.find("\n# opencode-purge\n")
if idx != -1:
    text = text[:idx] + "\n"
    open(p, "w", encoding="utf-8").write(text)
PY
  fi
  echo "opencode-purge uninstalled"
  exit 0
fi

# 1) Locate or dump the purge prompt (plain text, LF line endings).
TMP_PROMPT="$(mktemp)"
trap 'rm -f "$TMP_PROMPT"' EXIT
if [ -f "$PROMPT_DIR/prompt.md" ] && [ -s "$PROMPT_DIR/prompt.md" ]; then
  cp "$PROMPT_DIR/prompt.md" "$TMP_PROMPT"
elif [ -f "$REPO_DIR/backends/go/scripts/dump-prompt.sh" ]; then
  sh "$REPO_DIR/backends/go/scripts/dump-prompt.sh" | tr -d '\r' > "$TMP_PROMPT"
elif [ -f "$REPO_DIR/backends/go/lib/asset-table.json" ]; then
  node --input-type=module -e "import('$REPO_DIR/backends/go/lib/table-read.js').then(m => { const t = m.openSlot(); if (!t) process.exit(1); process.stdout.write(t + '\n') })" | tr -d '\r' > "$TMP_PROMPT"
else
  echo "cannot locate purge prompt source (expected backends/go/scripts/dump-prompt.sh)" >&2
  exit 1
fi
if [ ! -s "$TMP_PROMPT" ]; then
  echo "purge prompt is empty" >&2
  exit 1
fi

# 2) Install plugin files.
mkdir -p "$PLUGIN_DIR" "$PROMPT_DIR"
cp "$REPO_DIR/opencode-plugin/package.json" "$PLUGIN_DIR/package.json"
cp "$REPO_DIR/opencode-plugin/index.js" "$PLUGIN_DIR/index.js"
cp "$TMP_PROMPT" "$PROMPT_FILE"
chmod 644 "$PROMPT_FILE" "$PLUGIN_DIR"/*.js "$PLUGIN_DIR"/package.json

# 3) Register a global instructions file marker: append the prompt to AGENTS.md (idempotent).
if [ "$NO_AGENTS" = 0 ]; then
  if [ ! -f "$AGENTS_FILE" ]; then
    : > "$AGENTS_FILE"
  fi
  python3 - "$AGENTS_FILE" "$TMP_PROMPT" <<'PY'
import sys
agents_path, prompt_path = sys.argv[1], sys.argv[2]
text = open(agents_path, encoding="utf-8").read()
prompt = open(prompt_path, encoding="utf-8").read().rstrip("\n")
idx = text.find("\n# opencode-purge\n")
if idx != -1:
    text = text[:idx]
text = text.rstrip("\n") + "\n\n# opencode-purge\n\n" + prompt + "\n"
open(agents_path, "w", encoding="utf-8").write(text)
PY
  echo "appended # opencode-purge to $AGENTS_FILE"
fi

echo "installed plugin: $PLUGIN_DIR"
echo "installed prompt: $PROMPT_FILE ($(wc -l < "$PROMPT_FILE") lines)"
echo "restart OpenCode to take effect"
