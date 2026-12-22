<div align="center">

# ⛓️ Archains

### A customized Arch Linux ISO with the Hyprland compositor, tailored for Chains

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=for-the-badge&logo=hyprland&logoColor=black)
![Kitty](https://img.shields.io/badge/Kitty-000000?style=for-the-badge&logo=kitty&logoColor=white)
![Fish](https://img.shields.io/badge/Fish_Shell-4AAE46?style=for-the-badge)
![Starship](https://img.shields.io/badge/Starship-DD0B78?style=for-the-badge&logo=starship&logoColor=white)


https://github.com/user-attachments/assets/d5d18d40-f109-4ff6-b991-87b0a52fd468


</div>

---

## 📑 Contents

- [✨ What's Inside](#-whats-inside)
- [💿 Installation](#-installation)
  - [📦 1. Recombine the ISO](#-1-recombine-the-iso)
  - [🔌 2. Flash and Boot](#-2-flash-and-boot)
  - [🧰 3. Install](#-3-install)
- [🎨 Post-Install Setup](#-post-install-setup)
  - [🐱 Kitty](#-kitty)
  - [🐟 Fish Shell](#-fish-shell)
  - [🚀 Starship Prompt](#-starship-prompt)
  - [📊 Fastfetch Config](#-fastfetch-config)
  - [🌀 Zen Browser Permissions](#-zen-browser-permissions)

---

## ✨ What's Inside

| | Component | Purpose |
|---|---|---|
| 🐧 | **Arch Linux** | The base system |
| 🪟 | **Hyprland** | Dynamic tiling Wayland compositor |
| 🐱 | **Kitty** | GPU-accelerated terminal |
| 🐟 | **Fish** | Friendly interactive shell |
| 🚀 | **Starship** | Fast, minimal prompt |
| 🌀 | **Zen Browser** | Privacy-focused browser (Flatpak) |
| 📊 | **Fastfetch** | System info with a custom logo |
| 🥚 | **eggs + krill** | Live ISO and system installer |

---

## 💿 Installation

### 📦 1. Recombine the ISO

The ISO is distributed in **three parts**. Download all of them into `~/Downloads`, then join them back together:

```bash
cd ~/Downloads
cat Archains.part.0 Archains.part.1 Archains.part.2 > Archains.iso
```

> [!IMPORTANT]
> Make sure all three parts are fully downloaded and kept in the same folder, or the recombined ISO won't boot.

### 🔌 2. Flash and Boot

Flash `Archains.iso` to a USB drive with your preferred tool, then boot from the drive:

- 🔥 [balenaEtcher](https://etcher.balena.io/)
- 🧷 [Ventoy](https://www.ventoy.net/)
- 💾 `dd`

> [!WARNING]
> Flashing erases everything on the USB drive. Back up anything you need first.

### 🧰 3. Install

From the live session, start the installer:

```bash
sudo eggs sysinstall krill
```

---

## 🎨 Post-Install Setup

### Cloning Repository 

Run:

```bash
git clone https://github.com/ClashMaster316/Archain-OS.git
```

Username:
```
ClashMaster316
```

Password:

```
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
```

### Hyprland

Run:
```bash
[ -e ~/.config/hypr ] && mv ~/.config/hypr ~/.config/hypr.bak-$(date +%s)
  cp -r ~/Archain-OS/hypr ~/.config/
```

### Quickshell

Run:
```bash
[ -e ~/.config/quickshell ] && mv ~/.config/quickshell ~/.config/quickshell.bak-$(date +%s)
  cp -r ~/Archain-OS/quickshell ~/.config/
```

### Wallpaper

<img width="1920" height="1920" alt="collage-maker" src="https://github.com/user-attachments/assets/d56a3c62-75cd-4264-a749-976beceb9c2c" />


Run:
```bash
cp -r ~/Archain-OS/Wallpapers/ ~/Pictures/
```

### 🐱 Kitty

Run:

```bash
[ -e ~/.config/kitty ] && mv ~/.config/kitty ~/.config/kitty.bak-$(date +%s) \
  cp -r ~/Archain-OS/kitty ~/.config
```

### 🐟 Fish Shell

Set Fish as your default shell:

```bash
sudo chsh -s /usr/bin/fish
```


> [!TIP]
> Log out and back in for the new default shell to take effect.

Run:
```fish
[ -e ~/.config/fish ] && mv ~/.config/fish ~/.config/fish.bak-$(date +%s) \
  cp -r ~/Archain-OS/fish ~/.config
```

### 🚀 Starship Prompt

Install [Starship](https://starship.rs):

```fish
curl -sS https://starship.rs/install.sh | sh
```

Then enable it in Fish by adding this line to `~/.config/fish/config.fish`:

```fish
starship init fish | source
```

### 📊 Fastfetch Config

Run:
```fish
[ -e ~/.config/fastfetch ] && mv ~/.config/fastfetch ~/.config/fastfetch.bak-$(date +%s)
  cp -r ~/Archain-OS/fastfetch ~/.config/
```

> [!NOTE]
> The icons in the config use [Nerd Font](https://www.nerdfonts.com/) glyphs, so make sure your terminal font is a Nerd Font or they'll show as empty boxes.

Run `fastfetch` to see the result. 🎉

### Luciole
Run:
```fish
[ -e ~/.config/luciole ] && mv ~/.config/luciole ~/.config/luciole.bak-$(date +%s)
  cp -r ~/Archain-OS/luciole ~/.config/
```

### 🌀 Zen Browser Permissions

If Zen Browser says files are downloaded but they don't appear in your Downloads folder, it may be a **Flatpak filesystem permission** issue.

#### 🩹 Solution

Run this command in your terminal:

```fish
flatpak override --user --filesystem=xdg-download:rw app.zen_browser.zen

flatpak override --user \
        --filesystem=xdg-download \
        --filesystem=~/Downloads \
        app.zen_browser.zen
```

This grants Zen Browser read and write access to your **Downloads folder only**.

#### 📝 Notes

- ✅ Only grants access to your Downloads folder
- ❌ Does **not** grant access to your entire home directory
- ❌ Does **not** grant access to all files and folders
- 🔄 Restart Zen Browser after running the command

That's it! Your downloads should now appear in your normal Downloads folder. 🎉

---

<div align="center">

Made with ⛓️ for Chains

</div>

