#!/bin/sh
device=$(ip route show default | awk '/^default/ { for (i=1;i<NF;i++) if ($i=="dev") {print $(i+1); exit} }')
if [ -n "$device" ]; then notify-send "Connected via $device"; else notify-send 'Not connected'; fi
