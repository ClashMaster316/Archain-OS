#!/bin/sh
# Used by the update button in the pill.
#   update.sh         update everything, in a terminal
#   update.sh count   print how many updates are waiting

if [ "${1:-}" = count ]; then
    # checkupdates (pacman-contrib) looks without touching the real package database
    {
        command -v checkupdates >/dev/null && checkupdates 2>/dev/null
        command -v yay >/dev/null && yay -Qua 2>/dev/null
    } | wc -l
    exit 0
fi

status=0
if command -v yay >/dev/null; then
    yay -Syu || status=1        # official and AUR packages
else
    sudo pacman -Syu || status=1
fi
if command -v flatpak >/dev/null; then
    flatpak update || status=1
fi

echo
if [ "$status" -eq 0 ]; then
    echo "Finished."
else
    echo "Something did not finish. Read the messages above."
fi
# the running kernel's modules disappear when the kernel is updated
[ -d "/usr/lib/modules/$(uname -r)" ] || echo "The kernel was updated: reboot when you can."
printf 'Press Enter to close. '
read -r _
