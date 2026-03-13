#!/usr/bin/env bash
# =============================================================================
# install.sh
# Mono Player — GBA-style Conky Theme
# https://github.com/mirzamstar/mono-player
#
# Installs all theme files to ~/.conky/Mono Player/
# Detects the active network interface and patches panel_left.lua.
# =============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Colours for output
# ---------------------------------------------------------------------------
GREEN='\033[0;32m'
AMBER='\033[0;33m'
RED='\033[0;31m'
RESET='\033[0m'

ok()   { echo -e "${GREEN}  ✓${RESET}  $*"; }
warn() { echo -e "${AMBER}  !${RESET}  $*"; }
fail() { echo -e "${RED}  ✗${RESET}  $*"; exit 1; }
info() { echo -e "     $*"; }

# ---------------------------------------------------------------------------
# Header
# ---------------------------------------------------------------------------
echo ""
echo "  ┌─────────────────────────────────────┐"
echo "  │        MONO PLAYER — installer       │"
echo "  │         GBA-style Conky theme        │"
echo "  └─────────────────────────────────────┘"
echo ""

# ---------------------------------------------------------------------------
# Check dependencies
# ---------------------------------------------------------------------------
echo "  Checking dependencies..."

command -v conky >/dev/null 2>&1 || fail "Conky is not installed. Install it with: sudo apt install conky-all"

CONKY_FEATURES=$(conky --version 2>&1)
echo "$CONKY_FEATURES" | grep -qi "lua"   || fail "Your Conky build does not include Lua support. Install conky-all: sudo apt install conky-all"
echo "$CONKY_FEATURES" | grep -qi "cairo" || fail "Your Conky build does not include Cairo support. Install conky-all: sudo apt install conky-all"
ok "Conky with Lua + Cairo found"

command -v python3 >/dev/null 2>&1 && ok "python3 found" || fail "python3 not found. Install: sudo apt install python3"
command -v vnstat >/dev/null 2>&1 && ok "vnstat found"  || warn "vnstat not found — left panel data will be empty. Install: sudo apt install vnstat"
command -v mocp   >/dev/null 2>&1 && ok "MOCP found"    || warn "MOCP not found — center panel player will show STOP. Install: sudo apt install moc"

echo ""

# ---------------------------------------------------------------------------
# Detect script directory (works when run from any location)
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------------------------------------------------------------------------
# Create destination directory
# ---------------------------------------------------------------------------
DEST="$HOME/.conky/Mono Player"
echo "  Installing to: $DEST"
echo ""

mkdir -p "$DEST/lua"
ok "Created $DEST/lua"

# ---------------------------------------------------------------------------
# Copy files
# ---------------------------------------------------------------------------
echo "  Copying files..."

cp "$SCRIPT_DIR/lua/gba_core.lua"     "$DEST/lua/gba_core.lua"
ok "lua/gba_core.lua"

cp "$SCRIPT_DIR/lua/panel_left.lua"   "$DEST/lua/panel_left.lua"
ok "lua/panel_left.lua"

cp "$SCRIPT_DIR/lua/panel_center.lua" "$DEST/lua/panel_center.lua"
ok "lua/panel_center.lua"

cp "$SCRIPT_DIR/lua/panel_right.lua"  "$DEST/lua/panel_right.lua"
ok "lua/panel_right.lua"

cp "$SCRIPT_DIR/conkyrc_left"         "$DEST/conkyrc_left"
ok "conkyrc_left"

cp "$SCRIPT_DIR/conkyrc_center"       "$DEST/conkyrc_center"
ok "conkyrc_center"

cp "$SCRIPT_DIR/conkyrc_right"        "$DEST/conkyrc_right"
ok "conkyrc_right"

cp "$SCRIPT_DIR/vnstat_data.py"       "$DEST/vnstat_data.py"
chmod +x "$DEST/vnstat_data.py"
ok "vnstat_data.py"

cp "$SCRIPT_DIR/mocp_data.py"         "$DEST/mocp_data.py"
chmod +x "$DEST/mocp_data.py"
ok "mocp_data.py"

echo ""

# ---------------------------------------------------------------------------
# Create symlink (lua_load does not support paths with spaces)
# ---------------------------------------------------------------------------
echo "  Creating symlink ~/.conky/MonoPlayer ..."

ln -sfn "$DEST" "$HOME/.conky/MonoPlayer"
ok "~/.conky/MonoPlayer -> $DEST"

echo ""

# ---------------------------------------------------------------------------
# Verify hwmon sensors (informational)
# ---------------------------------------------------------------------------
echo "  Checking CPU temperature sensors..."

CORETEMP_IDX=""
for d in /sys/class/hwmon/hwmon*; do
    if [[ "$(cat $d/name 2>/dev/null)" == "coretemp" ]]; then
        CORETEMP_IDX="${d##*hwmon}"
        break
    fi
done

if [[ -n "$CORETEMP_IDX" ]]; then
    ok "coretemp found at hwmon${CORETEMP_IDX}"
    if [[ "$CORETEMP_IDX" != "0" ]]; then
        info "Patching panel_right.lua with hwmon index ${CORETEMP_IDX}..."
        sed -i "s|\${hwmon [0-9]* temp|\${hwmon ${CORETEMP_IDX} temp|g" \
            "$DEST/lua/panel_right.lua"
        ok "panel_right.lua patched (hwmon ${CORETEMP_IDX})"
    fi
else
    warn "coretemp hwmon device not found"
    warn "Run: grep -r '' /sys/class/hwmon/hwmon*/name"
    warn "Then update hwmon index in lua/panel_right.lua"
fi

echo ""

# ---------------------------------------------------------------------------
# Optional: Press Start 2P font
# ---------------------------------------------------------------------------
echo "  Checking for Press Start 2P font (optional)..."

if fc-list | grep -qi "Press Start 2P"; then
    ok "Press Start 2P detected"
    info "To enable it: set USE_PIXEL_FONT = true in lua/gba_core.lua"
else
    info "Press Start 2P not installed (using DejaVu Sans Mono — no action needed)"
    info "To install the pixel font:"
    info "  1. Download PressStart2P-Regular.ttf from fonts.google.com"
    info "  2. cp PressStart2P-Regular.ttf ~/.local/share/fonts/"
    info "  3. fc-cache -fv"
    info "  4. Set USE_PIXEL_FONT = true in lua/gba_core.lua"
fi

echo ""

# ---------------------------------------------------------------------------
# Done — print launch instructions
# ---------------------------------------------------------------------------
echo "  ┌─────────────────────────────────────┐"
echo "  │           Installation complete       │"
echo "  └─────────────────────────────────────┘"
echo ""
echo "  Launch all panels:"
echo ""
echo '    conky -c ~/.conky/Mono\ Player/conkyrc_left   &'
echo '    conky -c ~/.conky/Mono\ Player/conkyrc_center &'
echo '    conky -c ~/.conky/Mono\ Player/conkyrc_right  &'
echo ""
echo "  Or open Conky Manager and enable the three Mono Player entries."
echo ""
echo "  If a panel shows no data, run it from the terminal to see Lua errors:"
echo ""
echo '    conky -c ~/.conky/Mono\ Player/conkyrc_right'
echo ""
info "See README.md for full configuration options."
echo ""
