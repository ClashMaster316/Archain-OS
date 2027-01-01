#!/bin/sh
# Used by the update button and its popup.
#   count      how many updates are waiting
#   list       which ones ("repo ..." or "aur ..." at the start of each line)
#   start      update the official packages in the background
#   status     idle | running | ok | fail, followed by the latest output
#   terminal   update everything in a terminal (needed for AUR packages)

dir=${XDG_RUNTIME_DIR:-/tmp}
log=$dir/archain-update.log
pidfile=$dir/archain-update.pid

running() {
    [ -f "$pidfile" ] && kill -0 "$(cat "$pidfile")" 2>/dev/null
}

list() {
    # checkupdates (pacman-contrib) looks without touching the real package database
    command -v checkupdates >/dev/null && checkupdates --nocolor 2>/dev/null | sed 's/^/repo /'
    command -v yay >/dev/null && yay -Qua --color never 2>/dev/null | sed 's/^/aur /'
}

case "${1:-terminal}" in
count)
    list | wc -l
    ;;
list)
    list
    ;;
start)
    running && exit 0
    : >"$log"
    # its own session, so it carries on even if the shell restarts
    setsid -f sh "$0" run >>"$log" 2>&1
    ;;
run)
    echo $$ >"$pidfile"
    echo "Waiting for your password..."
    # pkexec asks for the password with your polkit agent
    if pkexec pacman -Syu --noconfirm --color never; then
        [ -d "/usr/lib/modules/$(uname -r)" ] || echo "The kernel was updated: reboot when you can."
        echo "__OK__"
    else
        echo "__FAIL__"
    fi
    rm -f "$pidfile"
    ;;
status)
    if grep -qx '__OK__' "$log" 2>/dev/null; then
        echo ok
    elif grep -qx '__FAIL__' "$log" 2>/dev/null; then
        echo fail
    elif running; then
        echo running
    else
        echo idle
    fi
    [ -f "$log" ] && grep -v '^__' "$log" | tail -n 200
    ;;
terminal)
    if command -v yay >/dev/null; then
        yay -Syu
    else
        sudo pacman -Syu
    fi
    printf '\nPress Enter to close. '
    read -r _
    ;;
esac
exit 0
