#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_SRC="${REPO_DIR}/plugins/claude-mac-bar.1m.sh"
SWIFTBAR_PLUGINS="$HOME/Documents/SwiftBar"
PLUGIN_LINK="${SWIFTBAR_PLUGINS}/claude-mac-bar.1m.sh"

echo ""
echo "⚡ claude-mac-bar installer"
echo "──────────────────────────"
echo ""

# 1. Install SwiftBar
if ! brew list --cask swiftbar &>/dev/null; then
    echo "→ Installing SwiftBar..."
    brew install --cask swiftbar
    echo "  ✓ SwiftBar installed"
else
    echo "  ✓ SwiftBar already installed"
fi

# 2. Create SwiftBar plugin folder
mkdir -p "$SWIFTBAR_PLUGINS"
echo "  ✓ Plugin folder → $SWIFTBAR_PLUGINS"

# 3. Symlink plugin in
if [[ -L "$PLUGIN_LINK" ]]; then
    rm "$PLUGIN_LINK"
fi
ln -s "$PLUGIN_SRC" "$PLUGIN_LINK"
chmod +x "$PLUGIN_SRC"
echo "  ✓ Symlinked claude-mac-bar.1m.sh"

# 4. Point SwiftBar at the plugin folder
defaults write com.ameba.SwiftBar PluginDirectory "$SWIFTBAR_PLUGINS"
echo "  ✓ SwiftBar plugin folder configured"

# 5. Check for jq
if ! command -v jq &>/dev/null; then
    echo ""
    echo "→ Installing jq (required dependency)..."
    brew install jq
    echo "  ✓ jq installed"
else
    echo "  ✓ jq already installed"
fi

# 6. Check fetch-usage.sh is in place
FETCH_SCRIPT="${REPO_DIR}/fetch-usage.sh"
if [[ ! -f "$FETCH_SCRIPT" ]]; then
    echo ""
    echo "  ⚠  Warning: $FETCH_SCRIPT not found"
    echo "     The plugin will show '⚡ ?' until this file is present."
    echo "     See README.md for details."
else
    echo "  ✓ fetch-usage.sh found"
fi

echo ""
echo "✓ Done. Launch SwiftBar from your Applications folder."
echo "  The ⚡ icon will appear in your menu bar."
echo ""
