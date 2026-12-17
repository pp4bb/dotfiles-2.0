if [[ -z $DISPLAY && -z $WAYLAND_DISPLAY && $XDG_VTNR == 1 && -t 0 ]]; then
  exec startx "$HOME/.config/portable-dotfiles/xinitrc"
fi
