#!/bin/sh
maim -us | xclip -selection clipboard -t image/png && notify-send Screenshot 'Selection copied'
