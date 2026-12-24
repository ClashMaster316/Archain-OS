<div align="center">

# ⛓️🐧✨ Archain ✨🐧⛓️

### 🔥 A customized Arch Linux ISO with the Hyprland compositor, tailored for Chains 🔥

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=for-the-badge&logo=hyprland&logoColor=black)
![Kitty](https://img.shields.io/badge/Kitty-000000?style=for-the-badge&logo=kitty&logoColor=white)
![Fish](https://img.shields.io/badge/Fish_Shell-4AAE46?style=for-the-badge)
![Starship](https://img.shields.io/badge/Starship-DD0B78?style=for-the-badge&logo=starship&logoColor=white)

<img width="960" alt="Screenshot_2026-12-22_22-22-32" src="https://github.com/user-attachments/assets/f091a76c-d5e0-4a65-be74-654bfd87e49a" />

🌌 ⚡ 🪐 💫 🚀 💫 🪐 ⚡ 🌌

</div>

---

## 📑 Contents 🗺️

- [✨ What's Inside 🎁](#-whats-inside-)
- [💿 Installation 🛠️](#-installation-️)
  - [📦 1. Recombine the ISO 🧩](#-1-recombine-the-iso-)
  - [🔌 2. Flash and Boot ⚡](#-2-flash-and-boot-)
  - [🧰 3. Install 🏗️](#-3-install-️)
- [🎨 Post-Install Setup 🪄](#-post-install-setup-)
  - [📥 1. Clone the Repository 🐙](#-1-clone-the-repository-)
  - [🪟 2. Hyprland 💠](#-2-hyprland-)
  - [🧩 3. Quickshell ⚡](#-3-quickshell-)
  - [🌄 4. Wallpapers 🖼️](#-4-wallpapers-️)
  - [🐱 5. Kitty 🐾](#-5-kitty-)
  - [🐟 6. Fish Shell 🌊](#-6-fish-shell-)
  - [🚀 7. Starship Prompt 🌠](#-7-starship-prompt-)
  - [📊 8. Fastfetch 🏎️](#-8-fastfetch-️)
  - [💡 9. Luciole 🔆](#-9-luciole-)
  - [🌀 10. Zen Browser Permissions 🔐](#-10-zen-browser-permissions-)
  - [💤 11. LazyVim 📝](#-11-lazyvim-)
  - [🖥️ 12. SDDM 🌃](#️-12-sddm-)
  - [🧹 Removing Unwanted 🗑️](#-removing-unwanted-️)

---

## ✨ What's Inside 🎁

| | 🧱 Component | 🎯 Purpose |
|---|---|---|
| 🐧 | **Arch Linux** | 🏔️ The base system |
| 🪟 | **Hyprland** | 💠 Dynamic tiling Wayland compositor |
| 🐱 | **Kitty** | ⚡ GPU-accelerated terminal |
| 🐟 | **Fish** | 🤝 Friendly interactive shell |
| 🚀 | **Starship** | 💨 Fast, minimal prompt |
| 🌀 | **Zen Browser** | 🕵️ Privacy-focused browser (Flatpak) |
| 📊 | **Fastfetch** | 🖼️ System info with a custom logo |
| 🥚 | **eggs + krill** | 💿 Live ISO and system installer |

---

## 💿 Installation 🛠️

### 📦 1. Recombine the ISO 🧩

The ISO is distributed in **three parts** 3️⃣. Download all of them into `~/Downloads` 📂, then join them 🔗:

```bash
cd ~/Downloads
cat Archains.part.0 Archains.part.1 Archains.part.2 > Archains.iso
```

> [!IMPORTANT]
> ❗ Make sure all three parts are fully downloaded and in the same folder, or the ISO won't boot. 🚫

### 🔌 2. Flash and Boot ⚡

Flash `Archains.iso` to a USB drive 💾 with your preferred tool, then boot from it 🥾:

- 🔥 [balenaEtcher](https://etcher.balena.io/)
- 🧷 [Ventoy](https://www.ventoy.net/)
- 💾 `dd`

> [!WARNING]
> ⚠️ Flashing erases everything on the USB drive. Back up anything you need first. 🛟

### 🧰 3. Install 🏗️

From the live session 🟢, start the installer:

```bash
sudo eggs sysinstall krill
```

---

## 🎨 Post-Install Setup 🪄

👣 Follow these steps in order. 🕒 Any existing config is backed up with a timestamp before the new one is copied.

**📦 INSTALLING PACKAGES 📦**

🔄 Update the system:

```bash
sudo pacman -Syu
```

🧱 Required Packages:

```bash
sudo pacman -Syu --needed \
  hyprland quickshell hypridle hyprpolkitagent \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  qt6-declarative qt6-wayland qt6-svg qt6-imageformats \
  pipewire pipewire-pulse wireplumber upower playerctl \
  networkmanager bluez bluez-utils brightnessctl power-profiles-daemon \
  wl-clipboard cliphist xdg-utils libnotify jq \
  grim slurp wf-recorder satty hyprpicker awww gammastep \
  kitty fish starship fastfetch luciole flatpak \
  git github-cli base-devel imagemagick \
  ttf-jetbrains-mono ttf-jetbrains-mono-nerd gnu-free-fonts \
  noto-fonts noto-fonts-cjk noto-fonts-emoji unicode-emoji kdeconnect \
  neovim mpv
```

🌟 AUR Packages:

```bash
git clone https://aur.archlinux.org/yay-bin.git ~/yay-bin &&
cd ~/yay-bin && makepkg -si && cd ~
yay -S --needed vscodium-bin bibata-cursor-theme-bin
```

🌀 Zen-Browser:

```bash
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install flathub app.zen_browser.zen
```

🔌 Enable Services:

```bash
sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon upower
systemctl --user enable --now pipewire pipewire-pulse wireplumber
```

---

### 📥 1. Clone the Repository 🐙

▶️ Run:

```bash
git clone https://github.com/ClashMaster316/Archain-OS.git
```

👤 Username:

```
ClashMaster316
```

🔑 Password:

```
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
```

### 🪟 2. Hyprland 💠

<p align="center">
<img width="500"  alt="Screenshot_2026-12-22_21-52-27" src="https://github.com/user-attachments/assets/3133171f-c909-407a-9840-db8d413305b0" />
</p>

📋 Copy the Hyprland config:

```bash
[ -e ~/.config/hypr ] && mv ~/.config/hypr ~/.config/hypr.bak-$(date +%s)
  cp -r ~/Archain-OS/hypr ~/.config/
```

### 🧩 3. Quickshell ⚡

https://github.com/user-attachments/assets/d8e371c4-f3cb-4931-a181-fe70d71d74d4

📋 Copy the Quickshell config:

```bash
[ -e ~/.config/quickshell ] && mv ~/.config/quickshell ~/.config/quickshell.bak-$(date +%s)
  cp -r ~/Archain-OS/quickshell ~/.config/
```

### 🌄 4. Wallpapers 🖼️

<p align="center">
  <img width="600" alt="collage-maker" src="https://github.com/user-attachments/assets/51233150-a683-4cb7-961c-a55cd62661b7" />
</p>

🎑 Copy the wallpapers to your Pictures folder:

```bash
mkdir -p ~/Pictures
cp -r ~/Archain-OS/Wallpapers/ ~/Pictures/Wallpapers/
```

### 🐱 5. Kitty 🐾

<p align="center">
  <img width="600" alt="Screenshot_2026-12-22_21-56-36" src="https://github.com/user-attachments/assets/74adb008-bc87-4008-a213-d79bd8cff76b" />
</p>

📋 Copy the Kitty config:

```bash
[ -e ~/.config/kitty ] && mv ~/.config/kitty ~/.config/kitty.bak-$(date +%s)
cp -r ~/Archain-OS/kitty ~/.config/
```

### 🐟 6. Fish Shell 🌊

🐠 Set Fish as your default shell:

```bash
chsh -s /usr/bin/fish
```

> [!TIP]
> 🔁 Log out and back in for the new default shell to take effect.

📋 Copy the Fish config:

```fish
[ -e ~/.config/fish ] && mv ~/.config/fish ~/.config/fish.bak-$(date +%s)
cp -r ~/Archain-OS/fish ~/.config/
```

### 🚀 7. Starship Prompt 🌠

🛸 Install [Starship](https://starship.rs):

```fish
curl -sS https://starship.rs/install.sh | sh
```

### 📊 8. Fastfetch 🏎️

📋 Copy the Fastfetch config:

```fish
[ -e ~/.config/fastfetch ] && mv ~/.config/fastfetch ~/.config/fastfetch.bak-$(date +%s)
  cp -r ~/Archain-OS/fastfetch ~/.config/
```

> [!NOTE]
> 🔤 The icons use [Nerd Font](https://www.nerdfonts.com/) glyphs. Set your terminal font to a Nerd Font, or they'll show as empty boxes. 🔲

👀 Run `fastfetch` to see the result. 🎉

### 💡 9. Luciole 🔆

<p align="center">
  <img width="600" alt="Screenshot_2026-12-22_21-59-16" src="https://github.com/user-attachments/assets/98f44310-bc95-4026-9cf2-fadbc6692f0e" />
</p>

📋 Copy the Luciole config:

```fish
[ -e ~/.config/luciole ] && mv ~/.config/luciole ~/.config/luciole.bak-$(date +%s)
  cp -r ~/Archain-OS/luciole ~/.config/
```

### 🌀 10. Zen Browser Permissions 🔐

🤔 If Zen Browser says files were downloaded but they aren't in your Downloads folder, run:

```fish
flatpak override --user --filesystem=xdg-download:rw app.zen_browser.zen

flatpak override --user \
        --filesystem=xdg-download \
        --filesystem=~/Downloads \
        app.zen_browser.zen
```

🔄 Restart Zen Browser afterwards.

> [!NOTE]
> 🛡️ This grants read and write access to your Downloads folder only, not the rest of your home directory. 🏠

---

### 💤 11. LazyVim 📝

```fish
git clone https://github.com/LazyVim/starter ~/.config/nvim
```

```fish
rm -rf ~/.config/nvim/.git
```

---

### 🖥️ 12. SDDM 🌃

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/keyitdev/sddm-astronaut-theme/master/setup.sh)"
```

---

### 🧹 Removing Unwanted 🗑️

```fish
sudo pacman -Rns dolphin vim htop dunst
```

<div align="center">

⛓️💖 Made with ⛓️ for Chains 💖⛓️

🎉 🐧 🪟 🐱 🐟 🚀 🌀 🎉

</div>
