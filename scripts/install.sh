#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN_NAME="deep-focus-plugin"
PLUGIN_DIR="$HOME/plugins/$PLUGIN_NAME"
MARKETPLACE="$HOME/.agents/plugins/marketplace.json"

mkdir -p "$HOME/plugins"
mkdir -p "$HOME/.agents/plugins"
mkdir -p "$HOME/.codex/agents"

npx skills add "$ROOT" -g -a codex -s deep-focus --copy -y --full-depth

if [[ "$ROOT" != "$PLUGIN_DIR" ]]; then
  mkdir -p "$PLUGIN_DIR/.codex-plugin" "$PLUGIN_DIR/skills" "$PLUGIN_DIR/agents"
  cp -R "$ROOT/.codex-plugin/." "$PLUGIN_DIR/.codex-plugin/"
  cp -R "$ROOT/skills/." "$PLUGIN_DIR/skills/"
  cp -R "$ROOT/agents/." "$PLUGIN_DIR/agents/"
  cp "$ROOT/README.md" "$PLUGIN_DIR/"
fi

cp "$ROOT"/agents/deep-*.toml "$HOME/.codex/agents/"

python3 - "$MARKETPLACE" <<'PY'
import json
import sys
from pathlib import Path

path = Path(sys.argv[1]).expanduser()
if path.exists():
    data = json.loads(path.read_text())
else:
    data = {
        "name": "local",
        "interface": {"displayName": "Local Plugins"},
        "plugins": [],
    }

plugins = data.setdefault("plugins", [])
entry = {
    "name": "deep-focus-plugin",
    "source": {
        "source": "local",
        "path": "./plugins/deep-focus-plugin",
    },
    "policy": {
        "installation": "AVAILABLE",
        "authentication": "ON_INSTALL",
    },
    "category": "Research",
}

for index, plugin in enumerate(plugins):
    if plugin.get("name") == entry["name"]:
        plugins[index] = entry
        break
else:
    plugins.append(entry)

path.write_text(json.dumps(data, indent=2) + "\n")
PY

echo "Registered local plugin in $MARKETPLACE"
echo "Plugin directory: $PLUGIN_DIR"
echo "Installed deep-focus skill for Codex with the Skills CLI"
echo "Installed deep-* custom agents to $HOME/.codex/agents"
echo "Next: restart Codex or start a new session so the skill list is rebuilt."
