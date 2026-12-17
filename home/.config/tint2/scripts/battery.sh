#!/bin/sh
for battery in /sys/class/power_supply/BAT*; do
    [ -r "$battery/capacity" ] || continue
    charge=$(cat "$battery/capacity")
    if [ "$(cat "$battery/status")" = Charging ]; then printf ''
    elif [ "$charge" -gt 75 ]; then printf ''
    elif [ "$charge" -gt 50 ]; then printf ''
    elif [ "$charge" -gt 25 ]; then printf ''
    elif [ "$charge" -gt 10 ]; then printf ''
    else printf ''; fi
    break
done
