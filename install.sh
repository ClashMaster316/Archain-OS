#!/usr/bin/env bash
# Archain installer: packages, configs (old ones are backed up), wallpapers and services.
# Usage:  ./install.sh        ask before starting
#         ./install.sh -y     don't ask
set -euo pipefail

REPO_URL="https://github.com/ClashMaster316/Archain-OS.git"
STAMP=$(date +%Y%m%d-%H%M%S)

say()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33mWARNING: %s\033[0m\n' "$*"; FAILED+=("$*"); }
die()  { printf '\033[1;31mERROR: %s\033[0m\n' "$*" >&2; exit 1; }
FAILED=()

PACKAGES=(
    hyprland quickshell hypridle hyprpolkitagent
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    qt6-declarative qt6-wayland qt6-svg qt6-imageformats
    pipewire pipewire-pulse wireplumber upower playerctl
    networkmanager bluez bluez-utils brightnessctl power-profiles-daemon
    wl-clipboard cliphist xdg-utils libnotify jq curl
    grim slurp wf-recorder satty hyprpicker awww gammastep
    kitty fish starship fastfetch luciole
    git github-cli base-devel imagemagick
    ttf-jetbrains-mono ttf-jetbrains-mono-nerd gnu-free-fonts
    noto-fonts noto-fonts-cjk noto-fonts-emoji unicode-emoji
    kdeconnect neovim mpv gamemode pacman-contrib
)
AUR_PACKAGES=(vscodium-bin bibata-cursor-theme-bin zen-browser-bin)
CONFIGS=(hypr quickshell kitty fish fastfetch luciole)

# use the folder this script is in, or clone the repo if it was piped from the web
find_repo() {
    local here
    here=$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" 2>/dev/null && pwd || true)
    if [[ -n $here && -f $here/quickshell/shell.qml ]]; then
        REPO=$here
        return
    fi
    REPO="$HOME/Archain-OS"
    if [[ -d $REPO/.git ]]; then
        git -C "$REPO" pull --ff-only || warn "Could not update $REPO, using it as it is"
    else
        command -v git >/dev/null || sudo pacman -S --needed --noconfirm git
        git clone "$REPO_URL" "$REPO"
    fi
    [[ -f $REPO/quickshell/shell.qml ]] || die "No quickshell/shell.qml in $REPO"
}

install_aur() {
    if ! command -v yay >/dev/null; then
        local tmp
        tmp=$(mktemp -d)
        git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin" &&
            (cd "$tmp/yay-bin" && makepkg -si --noconfirm) || { warn "yay could not be installed"; return 0; }
        rm -rf "$tmp"
    fi
    yay -S --needed "${AUR_PACKAGES[@]}" || warn "Some AUR packages failed: ${AUR_PACKAGES[*]}"
}

copy_configs() {
    mkdir -p "$HOME/.config"
    local name target
    for name in "${CONFIGS[@]}"; do
        [[ -d $REPO/$name ]] || continue
        target="$HOME/.config/$name"
        # -L also catches links, including broken ones
        if [[ -e $target || -L $target ]]; then
            mv "$target" "$target.bak-$STAMP"
            echo "Backed up $name to $target.bak-$STAMP"
        fi
        cp -r "$REPO/$name" "$target"
    done
    if [[ -d $REPO/Wallpapers ]]; then
        mkdir -p "$HOME/Pictures/Wallpapers"
        cp --update=none "$REPO/Wallpapers/." -r "$HOME/Pictures/Wallpapers/" || warn "Wallpapers were not copied"
    fi
}

enable_services() {
    sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon upower ||
        warn "Some system services could not be enabled"
    systemctl --user enable --now pipewire pipewire-pulse wireplumber ||
        warn "Audio services could not be enabled"
}

# optional: the Archain login screen. Skipped unless you answer yes.
setup_sddm() {
    [[ -d $REPO/sddm/archain && ${ASK:-1} == 1 ]] || return 0
    local answer theme=/usr/share/sddm/themes/archain
    read -rp "Set up the Archain login screen (SDDM)? [y/N] " answer
    [[ $answer == [yY]* ]] || return 0

sudo pacman -S --needed sddm qt6-declarative qt6-multimedia qt6-multimedia-ffmpeg || { warn "SDDM was not installed"; return 0; }
    sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
    sudo cp -r "$REPO/sddm/archain" /usr/share/sddm/themes/

    local wall
    wall=$(find "$REPO/Wallpapers" -type f \( -iname '*.jpg' -o -iname '*.png' \) -print -quit 2>/dev/null || true)
    [[ -z $wall ]] || sudo cp "$wall" "$theme/background.jpg"

    printf '[Theme]\nCurrent=archain\n\n[General]\nInputMethod=\n' |
        sudo tee /etc/sddm.conf.d/zz-archain.conf >/dev/null
    # /etc/sddm.conf wins over the folder above, so update it too (lines may be indented)
    if [[ -f /etc/sddm.conf ]]; then
        sudo sed -i 's/^\([[:space:]]*Current=\).*/\1archain/; s/^\([[:space:]]*InputMethod=\).*/\1/' /etc/sddm.conf
    fi
    # fails if another login manager is already enabled
    sudo systemctl enable sddm || warn "SDDM was not enabled (is another login manager active?)"
}

# delete the downloaded repo, but only if nothing in it would be lost
cleanup() {
    [[ -d $REPO/.git && $REPO != "$HOME" ]] || return 0
    if (( ${#FAILED[@]} )); then
        echo "Keeping $REPO because some steps failed."
        return 0
    fi
    if [[ -n $(git -C "$REPO" status --porcelain) ||
          -n $(git -C "$REPO" log --branches --not --remotes --oneline) ]]; then
        echo "Keeping $REPO because it has changes that aren't on GitHub."
        return 0
    fi
    cd "$HOME"
    rm -rf -- "$REPO"
    echo "Removed $REPO"
}

main() {
    [[ $EUID -ne 0 ]] || die "Run this as your normal user, not with sudo"
    command -v pacman >/dev/null || die "This installer is for Arch Linux"

    echo "This installs packages and replaces these folders in ~/.config: ${CONFIGS[*]}"
    echo "Existing folders are renamed to <name>.bak-$STAMP, not deleted."
    ASK=1
    [[ ${1:-} != -y ]] || ASK=0
    if (( ASK )); then
        read -rp "Continue? [y/N] " answer
        [[ $answer == [yY]* ]] || die "Cancelled"
    fi

    say "Installing packages"
    sudo pacman -Syu --needed "${PACKAGES[@]}"
    say "Getting the config files"
    find_repo
    say "Installing AUR packages"
    install_aur
    say "Copying configs"
    copy_configs
    say "Enabling services"
    enable_services
    sudo usermod -aG gamemode "$USER" || warn "You were not added to the gamemode group"
    say "Making Fish your shell"
    sudo chsh -s /usr/bin/fish "$USER" || warn "Default shell was not changed"

    setup_sddm

    say "Done"
    if (( ${#FAILED[@]} )); then
        echo "These need your attention:"
        printf '  - %s\n' "${FAILED[@]}"
    fi
    cleanup
    echo "Reboot, then log in to Hyprland. Press Super + / to see the shortcuts."
}

# Everything is inside functions so a half-downloaded script does nothing.
# When piped from curl, questions are read from the terminal rather than the script.
if [[ -t 0 ]]; then
    main "$@"
else
    main "$@" </dev/tty
fi
