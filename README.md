# Mono Player

A GBA-inspired Conky theme for Ubuntu — three panels, pixel-art frames, retro palette, fully Cairo-rendered.

![Mono Player preview](preview.png)

---

## Panels

**Left — Network monitor**
vnstat daily RX/TX totals, hourly stats (avg/max/min), scrolling 10-hour sparkline histogram, per-hour log table, monthly totals, live download/upload speed bars with KB/s readout, IP address. Data collected by `vnstat_data.py` (single Python call every 60 s).

**Center — Calendar · Player · System**
Full-month calendar with today highlighted. MOCP player: state indicator, title/artist/album, segmented progress bar, elapsed/total time. Battery: charge bar, status, health %. Disk: usage bar, used/free. Hardware: fan RPM, NVMe temperature. Top 5 processes by RAM. Data collected by `mocp_data.py`.

**Right — System status**
Large live clock, date, CPU package + core temperatures with dynamic heat colouring, top 5 processes by CPU, RAM/SWAP/CPU HP bars, uptime, frequency, process count.

---

## Requirements

| Package | Purpose | Check |
|---|---|---|
| `conky` ≥ 1.10 with Lua + Cairo | rendering engine | `conky --version \| grep -E "lua\|cairo"` |
| `python3` | vnstat + mocp data scripts | `python3 --version` |
| `vnstat` | network statistics | `vnstat --version` |
| `iproute2` | interface auto-detection | `ip --version` |
| `mocp` | music player (optional) | `mocp --version` |
| `lm-sensors` | CPU temperatures (optional) | `sensors` |

Both `lua` and `cairo` must appear in `conky --version` output.

Install dependencies on Ubuntu/Debian:

```bash
sudo apt install conky-all python3 vnstat mocp lm-sensors iproute2
sudo sensors-detect   # one-time hardware detection for lm-sensors
```

---

## Installation

```bash
bash install.sh
```

The script:
1. Creates `~/.conky/Mono Player/` and copies all files
2. Creates the symlink `~/.conky/MonoPlayer → ~/.conky/Mono Player` (required — Conky's `lua_load` does not support paths with spaces)
3. Prints launch instructions

### Manual installation

```bash
mkdir -p ~/.conky/Mono\ Player/lua

cp lua/gba_core.lua      ~/.conky/Mono\ Player/lua/
cp lua/panel_left.lua    ~/.conky/Mono\ Player/lua/
cp lua/panel_center.lua  ~/.conky/Mono\ Player/lua/
cp lua/panel_right.lua   ~/.conky/Mono\ Player/lua/

cp conkyrc_left          ~/.conky/Mono\ Player/
cp conkyrc_center        ~/.conky/Mono\ Player/
cp conkyrc_right         ~/.conky/Mono\ Player/

cp vnstat_data.py        ~/.conky/Mono\ Player/
cp mocp_data.py          ~/.conky/Mono\ Player/

# Required symlink
ln -sf ~/.conky/Mono\ Player ~/.conky/MonoPlayer
```

---

## Launch

```bash
conky -c ~/.conky/Mono\ Player/conkyrc_left   &
conky -c ~/.conky/Mono\ Player/conkyrc_center &
conky -c ~/.conky/Mono\ Player/conkyrc_right  &
```

To stop all panels:

```bash
pkill -f conkyrc_
```

---

## Configuration

### Screen resolution

The default layout targets **1920×1080**. Each panel is positioned via `gap_x` / `gap_y` in its `conkyrc_*` file:

| File | `alignment` | `gap_x` | Position |
|---|---|---|---|
| `conkyrc_left` | `top_left` | `10` | Left edge, 10 px margin |
| `conkyrc_center` | `top_right` | `360` | Adjacent to right panel (10 + 340 + 10) |
| `conkyrc_right` | `top_right` | `10` | Right edge, 10 px margin |

The center panel sits adjacent to the right panel, leaving the left portion of the desktop free. To reposition it, adjust `gap_x` in `conkyrc_center` (formula for centered layout: `(screen_width - 320) / 2`).

### CPU temperature sensors

Temperatures use `${hwmon N temp M}` where N is the hwmon device index. Find the coretemp device on your system:

```bash
grep -r "" /sys/class/hwmon/hwmon*/name
```

Look for the entry named `coretemp`, note its number (e.g. `hwmon4`), then update `panel_right.lua`:

```lua
local t_pkg_raw = conky_parse("${hwmon 4 temp 1}")   -- Package
local t_c0_raw  = conky_parse("${hwmon 4 temp 2}")   -- Core 0
-- etc.
```

Verify readings live:

```bash
conky -e "${hwmon 4 temp 1}"
```

### Network interface

The left panel auto-detects the active interface via `ip route get 1.1.1.1`. No manual configuration is needed. To force a specific interface, edit `vnstat_data.py` and replace the `get_iface()` call at the bottom with a hardcoded string:

```python
IFACE = "eth0"   # override auto-detection
```

### Transparency

Background opacity is controlled by the last argument to `pixel_box` in each panel file. Default is `0.82` (≈ 80% opaque):

```lua
core.pixel_box(cr, PX, PY, PW, PH, NOTCH, BG, ACC, 0.82)
```

Range: `0.0` = fully transparent · `1.0` = fully opaque. Requires `own_window_argb_visual = true` in the conkyrc (already set by default).

### Live speed scale

The download/upload bars in the left panel default to a 10 MB/s maximum. Adjust in `panel_left.lua`:

```lua
local bar_max = 10240   -- KB/s
```

### Optional pixel font

The theme uses **DejaVu Sans Mono** — native on all Ubuntu installs, no setup needed.

For the full pixel-art look with **Press Start 2P**:

1. Download `PressStart2P-Regular.ttf` from [Google Fonts](https://fonts.google.com/specimen/Press+Start+2P)
2. Install it:
   ```bash
   mkdir -p ~/.local/share/fonts
   cp PressStart2P-Regular.ttf ~/.local/share/fonts/
   fc-cache -fv
   ```
3. In `lua/gba_core.lua` set:
   ```lua
   local USE_PIXEL_FONT = true
   ```

---

## File structure

```
mono-player/
├── README.md
├── install.sh
├── preview.png
├── conkyrc_left          left panel config
├── conkyrc_center        center panel config
├── conkyrc_right         right panel config
├── vnstat_data.py        network data collector (called every 60 s)
├── mocp_data.py          MOCP player data collector (called every 2 s)
└── lua/
    ├── gba_core.lua      shared drawing library — palette, primitives, helpers
    ├── panel_left.lua    network monitor
    ├── panel_center.lua  calendar · player · battery · disk · hardware · top RAM
    └── panel_right.lua   clock · temperatures · processes · system stats
```

---

## Palette

| Role | Hex | Panel |
|---|---|---|
| Moss green | `#5A7A4A` | Left accent |
| Dusty violet | `#8B7BAB` | Center accent |
| Brick orange | `#C86040` | Right accent |
| Dark green | `#0D1A0D` | Left background |
| Dark violet | `#0D0D1A` | Center background |
| Dark red | `#1A0D0D` | Right background |

---

## Troubleshooting

**Panels crash or show nothing on first launch**
Conky 1.12 needs 2–3 update cycles before the Cairo drawable is ready. The panels skip the first 2 cycles automatically. If the issue persists, run from a terminal and read the Lua error:
```bash
conky -c ~/.conky/Mono\ Player/conkyrc_right
```

**`lua_load` fails / symlink error**
Make sure the symlink exists:
```bash
ls -la ~/.conky/MonoPlayer   # should point to Mono Player
ln -sf ~/.conky/Mono\ Player ~/.conky/MonoPlayer
```

**vnstat shows `---` for all values**
vnstat needs time to collect data after a fresh install. Check the daemon is running:
```bash
systemctl status vnstat
vnstat -i wlo1
```

**MOCP fields show `[ STOP ]`**
Start the MOCP server before launching Conky:
```bash
mocp -S
```
`[ STOP ]` is normal when the server is running but nothing is playing.

**Temperature readings are 0 or wrong**
Find the correct hwmon index (see *CPU temperature sensors* above). On some systems hwmon indices can change after a reboot — use the `name` file to identify devices reliably.

**Panels overlap or are mispositioned**
Adjust `gap_x` in the corresponding `conkyrc_*` file. Center panel formula: `gap_x = (screen_width - 320) / 2`.

---

## License

MIT — use freely, modify freely, share with attribution.

---

*Built with [Claude](https://claude.ai) as a collaborative design and coding session.*
