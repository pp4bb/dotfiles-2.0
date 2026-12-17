#!/usr/bin/env bash
set -eu
lock=5
delay=10
if [[ -f "$HOME/.config/portable-dotfiles/pc" ]]; then
    read -r _ lock delay < "$HOME/.config/portable-dotfiles/pc"
fi
[[ $lock =~ ^[1-9][0-9]*$ && $delay =~ ^[1-9][0-9]*$ ]] && (( delay >= 10 )) || exit 1
rm -f "${XDG_RUNTIME_DIR:?}/portable-idle-paused"
exec xautolock -time "$lock" -locker 'betterlockscreen -l' -notify 30 \
    -notifier 'notify-send Locker "Locking screen in 30 seconds"' \
    -killtime "$delay" -killer 'systemctl suspend'
