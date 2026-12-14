# GRNVX-theme

> **A minimal, cohesive green rice for Garuda Linux & Arch Linux.**  
> Crafted with a Waybar-style pill topbar, custom status icons, smooth workspace navigation, and curated wallpapers for both **KDE Plasma 6** and **Hyprland**.

## Features

- ** Dark Palette**: Deep earthy tones (`#2d353b`, `#232a2e`) balanced with soft sage (`#a7c080`) and calm cyan (`#70c0ba`) accents.
- **Waybar Aesthetic on Plasma 6**: Floating top pill bar and dock powered by `panel-colorizer` with subtle borders and shadows.
  - **Top-Left App Launcher**: Sleek Garuda-branded launcher pill anchored at the far top-left corner (`x=0`), triggered by standalone <kbd>Super</kbd>.
  - **Dynamic Workspaces**: Workspaces expand seamlessly on demand; pressing <kbd>Super</kbd> + <kbd>1</kbd>..<kbd>9</kbd> jumps to that workspace and auto-creates it if it doesn't already exist.
  - **Clean Status Tray**: Distraction-free top bar with volume, bluetooth, battery, brightness, and network status pills.
- **Custom Clean Status Icons**:
  - 󰕾 **Audio**: Cyan acoustic-wave speaker icon.
  - 󰂯 **Bluetooth**: Pure white Nordic rune with zero visual clutter.
  - 󰁹 **Battery**: Sleek vertical battery gauge without overlapping percentage numbers.
- **Smooth Workspace Switching**:
  - Seamless navigation using <kbd>Super</kbd> + <kbd>→</kbd> / <kbd>←</kbd>.
  - Overview screen on <kbd>Super</kbd> + <kbd>V</kbd> to inspect, add (`+`), or remove (`✕`) desktops manually.
  - Disabled popup arrow OSD transitions and desktop close buttons for a distraction-free workflow.
- **Dual Desktop Experience**:
  - **KDE Plasma 6** mode with native panel styling.
  - **Hyprland + Quickshell** mode for lightweight Wayland tiling:
    - Native Lua config (`hyprland.lua`) for clean, deprecation-free syntax with Hyprland 0.56+.
    - Modern block-syntax `hyprpaper` setup.
    - Custom QML **Quickshell** pill top bar with live telemetry (Volume, Brightness, Battery, WiFi, Clock, and Workspaces).
- **Curated Wallpapers**: 6 high-res wallpapers designed to complement the Everforest color scheme.

---

##  Repository Structure

```text
GRNVX-theme/
├── apply-theme.sh       # All-in-one rice applicator for KDE Plasma
├── plasma.sh            # Safe helper to prepare standalone Hyprland or purge Plasma
├── hyprland.sh          # Hyprland + Quickshell standalone installer & config
├── adapt_waybar.py      # Palette extraction script matching bar colors to wallpaper
├── bin/
│   ├── hypr-status.sh   # High-speed status telemetry provider for Quickshell
│   ├── hypr-launcher.sh # Application launcher dispatcher (rofi/wofi/krunner fallback)
│   └── hypr-screenshot.sh # Screenshot dispatcher (grim+slurp / spectacle fallback)
├── configs/
│   ├── kwin-scripts/    # Dynamic workspaces KWin 6 automation script
│   ├── panel-colorizer/ # 'Everforest Waybar' and 'Everforest Dock' presets
│   ├── hypr/
│   │   ├── hyprland.lua # Modern native Lua configuration for Hyprland
│   │   ├── hyprland.conf# Legacy configuration backup
│   │   └── hyprpaper.conf # Block-syntax wallpaper configuration (Hyprpaper 0.8+)
│   └── quickshell/
│       └── shell.qml    # Modern Waybar-like Quickshell bar configuration
├── icons/               # Pixel-crafted SVG icons (audio, battery, bluetooth)
└── wallpapers/          # Curated high-resolution Everforest backgrounds
```

---

## Installation & Usage

### 1. Apply the Theme on KDE Plasma 6
To apply the entire rice (wallpapers, panel presets, custom icons, and KWin shortcuts):

```bash
git clone https://github.com/moonxplor/GRNVX-theme.git
cd GRNVX-theme
chmod +x *.sh
./apply-theme.sh all
```

### 2. Switch Wallpapers
Easily cycle through included wallpapers:

```bash
./apply-theme.sh wp city       # Neon City Moon
./apply-theme.sh wp subway     # Neon Subway Trails
./apply-theme.sh wp street     # Street Taxi
./apply-theme.sh wp space      # Space is the Place
./apply-theme.sh wp forest     # Misty Forest
./apply-theme.sh wp futuristic # Futuristic Green
```

### 3. Hyprland + Quickshell Mode (Optional)
To install and deploy the standalone Hyprland and Quickshell rice:

```bash
# Automated installer (packages, defaults, Lua configs, Quickshell bar)
./hyprland.sh
```

Or if migrating from KDE Plasma and purging Plasma completely:

```bash
# Step 1: Install standalone tools & enable SDDM
./plasma.sh --prep

# Step 2: Log out, switch session to Hyprland in SDDM, and clean up Plasma
./plasma.sh --purge
```

---

## Keybindings

### KDE Plasma 6

| Shortcut | Action |
| :--- | :--- |
| <kbd>Super</kbd> | Open App Launcher (Top-Left corner) |
| <kbd>Super</kbd> + <kbd>1</kbd> .. <kbd>9</kbd> | **Open & Dynamically Create** Workspace 1 through 9 |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>1</kbd> .. <kbd>9</kbd> | Move Active Window to Workspace 1 through 9 (Auto-creates if needed) |
| <kbd>Super</kbd> + <kbd>V</kbd> | **Workspace Overview** (View all workspaces, add `+` or remove `✕` manually) |
| <kbd>Super</kbd> + <kbd>→</kbd> | Switch to Next Workspace |
| <kbd>Super</kbd> + <kbd>←</kbd> | Switch to Previous Workspace |
| <kbd>Super</kbd> + <kbd>Return</kbd> | Launch Kitty Terminal |
| <kbd>Super</kbd> + <kbd>E</kbd> | Open File Manager (Thunar) |
| <kbd>Super</kbd> + <kbd>Q</kbd> | **Close Active Window / Tab** |
| <kbd>PrtSc</kbd>, then <kbd>F</kbd> *(or <kbd>Ctrl</kbd> + <kbd>PrtSc</kbd>)* | **Record Full Screen** |
| <kbd>PrtSc</kbd>, then <kbd>S</kbd> *(or <kbd>Shift</kbd> + <kbd>PrtSc</kbd>)* | **Record Selected Region** |
| <kbd>PrtSc</kbd>, then <kbd>R</kbd> *(or <kbd>Super</kbd> + <kbd>PrtSc</kbd>)* | **Record Active Window** |

### Hyprland

| Shortcut | Action |
| :--- | :--- |
| <kbd>Super</kbd> *(Tap)* | **Open / Toggle App Launcher** (Rofi / Wofi / KRunner) |
| <kbd>Super</kbd> + <kbd>Space</kbd> | Open / Toggle App Launcher |
| <kbd>Super</kbd> + <kbd>Return</kbd> | Launch Kitty Terminal |
| <kbd>Super</kbd> + <kbd>E</kbd> | Open File Manager (Thunar) |
| <kbd>Super</kbd> + <kbd>D</kbd> | Open Web Browser (Brave / Firefox) |
| <kbd>Super</kbd> + <kbd>Q</kbd> *(or <kbd>Super</kbd> + <kbd>C</kbd>)* | **Close Active Window** |
| <kbd>Super</kbd> + <kbd>F</kbd> | Toggle Fullscreen |
| <kbd>Super</kbd> + <kbd>V</kbd> | Toggle Floating Mode |
| <kbd>Super</kbd> + <kbd>S</kbd> | Toggle Dwindle Split Layout |
| <kbd>Super</kbd> + <kbd>1</kbd> .. <kbd>7</kbd> | Switch to Workspace 1 through 7 |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>1</kbd> .. <kbd>7</kbd> | Move Active Window to Workspace 1 through 7 |
| <kbd>Super</kbd> + <kbd>→</kbd> / <kbd>←</kbd> | Switch to Next / Previous Workspace |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>→</kbd> / <kbd>←</kbd> | Move Active Window to Next / Previous Workspace |
| <kbd>Super</kbd> + <kbd>H</kbd> / <kbd>J</kbd> / <kbd>K</kbd> / <kbd>L</kbd> | Move Window Focus Left / Down / Up / Right (Vim-style) |
| <kbd>Print</kbd> / <kbd>PrtSc</kbd> | **Capture Region Screenshot** (Interactive selection; copied to clipboard & saved to `~/Pictures/Screenshots/`) |
| <kbd>Shift</kbd> + <kbd>Print</kbd> | **Capture Fullscreen Screenshot** (Copied to clipboard & saved to `~/Pictures/Screenshots/`) |
| <kbd>Volume Up / Down / Mute</kbd> | Adjust or Toggle Audio Volume (`wpctl`) |
| <kbd>Brightness Up / Down</kbd> | Adjust Display Brightness (`brightnessctl`) |

---

## License
MIT License. Feel free to use, modify, and rice your setup!

---

## Complete Installation Process (For New Users)

Follow these steps to install **GRNVX-theme** on a fresh **Garuda Linux** or **Arch Linux** system.

### 1. Prerequisites & Dependencies

Install the base packages required by the theming scripts, terminal setup, and Plasma/Hyprland utilities:

```bash
sudo pacman -S --needed \
  git base-devel pkgconf qt6-base lcms2 \
  python python-dbus python-pillow \
  kitty fastfetch ttf-jetbrains-mono-nerd
```

- **If using KDE Plasma 6**, also install `plasma6-applets-panel-colorizer` (for the Waybar-style floating top bar and dock) and `kscreen`:
  ```bash
  sudo pacman -S --needed kscreen
  # From Chaotic-AUR or an AUR helper (paru / yay):
  paru -S --needed plasma6-applets-panel-colorizer
  ```
- **If using Hyprland + Quickshell**, `hyprland.sh` installs the window manager, bar, and file manager automatically, plus you may want `brightnessctl` and `wireplumber` for the status bar telemetry:
  ```bash
  sudo pacman -S --needed brightnessctl wireplumber
  ```

---

### 2. Clone the Repository & Set Permissions

```bash
git clone https://github.com/moonxplor/GRNVX-theme.git
cd GRNVX-theme
chmod +x *.sh adapt_waybar.py bin/*
```

---

### 3. Update User & Repo Paths (Required for Other Users)

A few configuration files and scripts reference the original author's directory (`/home/moonxplor/Downloads/garuda-theme`) and home path (`/home/moonxplor`). Before applying the theme, update those paths to match your own user and clone directory:

```bash
REPO_DIR="$(pwd)"
grep -rl "/home/moonxplor/Downloads/garuda-theme" apply-theme.sh configs/ bin/ | xargs -r sed -i "s|/home/moonxplor/Downloads/garuda-theme|$REPO_DIR|g"
grep -rl "/home/moonxplor" apply-theme.sh configs/ bin/ src/ | xargs -r sed -i "s|/home/moonxplor|$HOME|g"
```

> **Tip:** Before running the installer, back up your existing configurations if you want to revert later:
> ```bash
> cp -r ~/.config ~/.config.bak
> ```

---

### 4. Choose Your Desktop Setup

#### Option A: KDE Plasma 6 Rice

Apply the wallpapers, Everforest Dark color scheme, Panel Colorizer presets, custom SVG icons, compact 5cm × 5cm system tray popups, KWin dynamic workspaces, Kitty, and Fastfetch configs:

```bash
./apply-theme.sh all
```

*(Optionally pass a wallpaper preset name, e.g., `./apply-theme.sh all subway`.)*

**Post-install step:** Log out and log back in (or reboot) so `~/.config/environment.d/10-plasma.conf` (`LD_PRELOAD` and `QML_IMPORT_PATH` overrides for compact popups and display adjustments) is loaded by your Plasma session.

#### Option B: Hyprland + Quickshell Rice

Run the automated Hyprland installer to install `hyprland`, `quickshell`, `hyprpaper`, `thunar`, `rofi`, `grim`, `slurp`, `wl-clipboard`, and deploy the Lua/QML configs and helper scripts:

```bash
./hyprland.sh
```

> **Note:** `hyprland.sh` sets **Kitty** and **Thunar** as defaults and removes `dolphin` and `konsole`. Review `configs/hypr/hyprland.lua` if your primary monitor output or resolution differs from `eDP-1` (`1366x768@60`).

Then log out, select **Hyprland** in your display manager (SDDM), and log back in.

#### Option C: Migrate from KDE Plasma to Standalone Hyprland (Optional)

If you want to remove KDE Plasma completely after setting up Hyprland:

```bash
# 1. Install standalone tools (SDDM, nm-applet, pavucontrol, blueman, polkit-gnome)
./plasma.sh --prep

# 2. Log out, switch to the Hyprland session in SDDM, and open Kitty
# 3. Purge KDE Plasma packages safely from inside Hyprland
./plasma.sh --purge
```

---

### 5. Enable Fastfetch in Your Shell (Optional)

To automatically display the custom Braille logo and icon-only system summary whenever you open a terminal:

- **Bash (`~/.bashrc`):**
  ```bash
  if [[ $- == *i* ]] && command -v fastfetch &>/dev/null; then
      fastfetch --config ~/.config/fastfetch/config.jsonc
  fi
  ```
- **Fish (`~/.config/fish/config.fish`):**
  ```fish
  if status --is-interactive && type -q fastfetch
      fastfetch --config ~/.config/fastfetch/config.jsonc
  end
  ```

