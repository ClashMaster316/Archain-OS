<div align="center">

# ⛓️🐧✨ Archain ✨🐧⛓️

### 🔥 A customized Arch Linux with Hyprland and a hand-built Quickshell desktop, tailored for Chains 🔥

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=for-the-badge&logo=hyprland&logoColor=black)
![Kitty](https://img.shields.io/badge/Kitty-000000?style=for-the-badge&logo=kitty&logoColor=white)
![Fish](https://img.shields.io/badge/Fish_Shell-4AAE46?style=for-the-badge)
![Starship](https://img.shields.io/badge/Starship-DD0B78?style=for-the-badge&logo=starship&logoColor=white)

<img width="960" alt="Archain desktop" src="https://github.com/user-attachments/assets/f091a76c-d5e0-4a65-be74-654bfd87e49a" />

</div>

---

## 📑 Contents

- [✨ Features](#-features)
- [⚡ Quick install](#-quick-install)
- [🔧 Manual installation](#-manual-installation)
- [💿 Installing from the ISO](#-installing-from-the-iso)
- [⌨ Keybinds](#-keybinds)
- [🎨 Extras](#-extras)
- [🔒 Lock screen safety](#-lock-screen-safety)
- [📁 Project structure](#-project-structure)
- [🩺 Troubleshooting](#-troubleshooting)

---

## ✨ Features

https://github.com/user-attachments/assets/d8e371c4-f3cb-4931-a181-fe70d71d74d4

| | Feature | What it does |
|---|---|---|
| 🏝️ | **Dynamic island** | Shows music, screen recordings and charging |
| 🧭 | **Workspace overview** | Live previews, drag windows between workspaces |
| 🪟 | **Alt + Tab switcher** | Live previews, most recent first |
| 🌆 | **Wallpaper carousel** | Browse along the bottom and pick a theme color |
| 🚀 | **App launcher** | Apps, emoji, clipboard history and open windows |
| 🔔 | **Notifications** | Slide-in toasts, history and Do Not Disturb |
| 📅 | **Calendar** | Month view with weather and a to-do list |
| 🎛️ | **Control panel** | Wi-Fi, Bluetooth, volume, brightness and media |
| ⏻ | **Power menu** | Animated buttons on the left edge |
| 🔒 | **Lock screen** | Big clock, music controls and notification count |
| 🔋 | **Battery and idle** | Low battery warnings, auto lock and screen off |
| 📸 | **Tools** | Screenshots, screen recording and color picker |
| ❓ | **Cheat sheet** | Every shortcut on one screen |
| 🎮 | **Gaming mode** | One key turns effects off and starts GameMode |
| 🖥️ | **Login screen** | SDDM theme matching the lock screen |

**Base system:** 🐱 Kitty · 🐟 Fish · 🚀 Starship · 🌀 Zen Browser · 📊 Fastfetch · 💡 Luciole

---

## ⚡ Quick install

On Arch Linux, as your normal user:

```bash
curl -fsSL https://raw.githubusercontent.com/ClashMaster316/Archain-OS/main/install.sh | bash
```

🧐 Prefer to read it first? (Recommended.)

```bash
git clone https://github.com/ClashMaster316/Archain-OS.git ~/Archain-OS
less ~/Archain-OS/install.sh
~/Archain-OS/install.sh
```

The installer:

1. 📦 Installs all packages, including the AUR ones.
2. 💾 Renames your existing configs to `name.bak-date`.
3. 📋 Copies the configs and wallpapers.
4. 🔌 Enables services and makes Fish your shell.
5. 🖥️ Asks whether to set up the login screen (default: no).
6. 🧹 Deletes the downloaded repo, unless a step failed or it has unpushed changes.

> [!IMPORTANT]
> Needs Hyprland 0.55 or newer. Blur needs Hyprland 0.56+ and Quickshell 0.3+.

---

## 🔧 Manual installation

The same steps as the installer, one at a time.

### 1️⃣ Install packages

```bash
sudo pacman -Syu --needed \
  hyprland quickshell hypridle hyprpolkitagent \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  qt6-declarative qt6-wayland qt6-svg qt6-imageformats \
  pipewire pipewire-pulse wireplumber upower playerctl \
  networkmanager bluez bluez-utils brightnessctl power-profiles-daemon \
  wl-clipboard cliphist xdg-utils libnotify jq curl \
  grim slurp wf-recorder satty hyprpicker awww gammastep \
  kitty fish starship fastfetch luciole \
  git github-cli base-devel imagemagick \
  ttf-jetbrains-mono ttf-jetbrains-mono-nerd gnu-free-fonts \
  noto-fonts noto-fonts-cjk noto-fonts-emoji unicode-emoji \
  kdeconnect neovim mpv gamemode
```

### 2️⃣ AUR packages

```bash
git clone https://aur.archlinux.org/yay-bin.git ~/yay-bin &&
cd ~/yay-bin && makepkg -si && cd ~
yay -S --needed vscodium-bin bibata-cursor-theme-bin zen-browser-bin
```

### 3️⃣ Enable services

```bash
sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon upower
systemctl --user enable --now pipewire pipewire-pulse wireplumber
```

### 4️⃣ Clone the repository

```bash
git clone https://github.com/ClashMaster316/Archain-OS.git ~/Archain-OS
```

### 5️⃣ Copy the configs

Existing folders are renamed as backups first.

```bash
mkdir -p ~/.config
for name in hypr quickshell kitty fish fastfetch luciole; do
  if [ -e ~/.config/$name ] || [ -L ~/.config/$name ]; then
    mv ~/.config/$name ~/.config/$name.bak-$(date +%s)
  fi
  cp -r ~/Archain-OS/$name ~/.config/
done
```

Run this block in `bash`. If you're already using Fish, type `bash` first.

### 6️⃣ Wallpapers

```bash
mkdir -p ~/Pictures/Wallpapers
cp -r ~/Archain-OS/Wallpapers/. ~/Pictures/Wallpapers/
```

### 7️⃣ Set Fish as your shell

```bash
chsh -s /usr/bin/fish
```

Log out and back in for it to take effect.

### 8️⃣ GameMode group

```bash
sudo usermod -aG gamemode $USER
```

### 9️⃣ Login screen (optional)

Run these from a freshly cloned repo, using any wallpaper as the background.

```bash
sudo pacman -S --needed sddm
sudo cp -r ~/Archain-OS/sddm/archain /usr/share/sddm/themes/
sudo cp ~/Pictures/Wallpapers/"your-image.jpg" /usr/share/sddm/themes/archain/background.jpg
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=archain\n\n[General]\nInputMethod=\n' | sudo tee /etc/sddm.conf.d/zz-archain.conf
sudo systemctl enable sddm
```

Preview it with `sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/archain`.

---

## 💿 Installing from the ISO

**1️⃣ Recombine the ISO.** Download all three parts into `~/Downloads`:

```bash
cd ~/Downloads
cat Archains.part.0 Archains.part.1 Archains.part.2 > Archains.iso
```

**2️⃣ Flash and boot** with [balenaEtcher](https://etcher.balena.io/), [Ventoy](https://www.ventoy.net/) or `dd`.

> [!WARNING]
> Flashing erases everything on the USB drive.

**3️⃣ Install** from the live session:

```bash
sudo eggs sysinstall krill
```

Then run the [quick install](#-quick-install) to get the latest configs.

---

## ⌨ Keybinds

Press `Super + /` to see these on screen.

| Keys | Action |
|---|---|
| `Super + Space` | 🚀 App launcher |
| `Super + Tab` | 🧭 Workspace overview |
| `Alt + Tab` | 🪟 Switch window |
| `Super + A` | 🔎 Search open windows |
| `Super + .` | 😀 Emoji search |
| `Super + V` | 📋 Clipboard history |
| `Super + B` | 🌆 Wallpaper carousel |
| `Super + X` | ⏻ Power menu |
| `Super + L` | 🔒 Lock screen |
| `Super + T` / `E` / `W` / `C` | 💻 Terminal, files, browser, editor |
| `Super + Q` | ❌ Close window |
| `Super + F` | 🖥️ Fullscreen |
| `Super + Shift + F` | 🔲 Maximize |
| `Super + G` | 🎮 Gaming mode |
| `Super + 1-0` | 🔢 Go to workspace |
| `Super + Shift + 1-0` | 📤 Send window to workspace |
| `Super + S` | 🗂️ Scratchpad |
| `Ctrl + Shift + S` | 📸 Screenshot a region |

In the launcher, start with `:` for emoji, `;` for clipboard or `/` for windows.

---

## 🎨 Extras

### 🌄 Wallpapers

<p align="center">
  <img width="600" alt="Archain screenshot" src="https://github.com/user-attachments/assets/51233150-a683-4cb7-961c-a55cd62661b7" />
</p>

Put images in `~/Pictures/Wallpapers`, then press `Super + B`.

### 🪟 Hyprland

<p align="center">
  <img width="500" alt="Archain screenshot" src="https://github.com/user-attachments/assets/3133171f-c909-407a-9840-db8d413305b0" />
</p>

### 🐱 Kitty

<p align="center">
  <img width="600" alt="Archain screenshot" src="https://github.com/user-attachments/assets/74adb008-bc87-4008-a213-d79bd8cff76b" />
</p>

### 💡 Luciole

<p align="center">
  <img width="600" alt="Archain screenshot" src="https://github.com/user-attachments/assets/98f44310-bc95-4026-9cf2-fadbc6692f0e" />
</p>

<details>
<summary>💤 LazyVim</summary>

```bash
git clone https://github.com/LazyVim/starter ~/.config/nvim
rm -rf ~/.config/nvim/.git
```

</details>

<details>
<summary>🧹 Removing unwanted packages</summary>

Check the list pacman shows before you confirm.

```bash
sudo pacman -Rns dolphin vim htop dunst
```

</details>

---

## 🔒 Lock screen safety

> [!CAUTION]
> Test the lock screen before relying on it. Set `testUnlockSeconds = 20` in `lockscreen/Lockscreen.qml`, lock, check your password works, then set it back to `0`.

If you get stuck, switch to a TTY (`Ctrl + Alt + F3`), log in and run `qs ipc call lock unlock`.

---

## 📁 Project structure

```
Archain-OS/
├── install.sh        # one-command installer
├── hypr/             # Hyprland, hypridle and gaming mode
├── quickshell/       # the desktop shell
├── sddm/             # login screen theme
├── kitty/  fish/  fastfetch/  luciole/
└── Wallpapers/
```

---

## 🩺 Troubleshooting

| Problem | Fix |
|---|---|
| 🔲 Icons show as boxes | Install `ttf-jetbrains-mono-nerd` and restart the shell |
| 🖤 Shell doesn't appear | Run `qs` in a terminal and read the errors |
| 🔑 No password prompt | Run `systemctl --user start hyprpolkitagent` |
| 🖥️ Old login theme still shows | Set `Current=archain` in `/etc/sddm.conf` too, as it overrides `sddm.conf.d` |
| ⌨ Virtual keyboard on login | Set `InputMethod=` (empty) under `[General]` |
| ⚠ Qt version warning | Update or rebuild the `quickshell` package |

---

<div align="center">

⛓️💖 Made with ⛓️ for Chains 💖⛓️

</div>
