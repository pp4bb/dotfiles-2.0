#!/usr/bin/env bash
set -euo pipefail
umask 077
root=$(cd -- "$(dirname -- "$0")" && pwd -P)
source "$root/lib/files.sh"
source "$root/lib/setup.sh"
mode=install
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
case ${1:-} in
    --preview) offer_eww_repair preview; preview; exit 0 ;;
    --files-only) ;;
    "")
        (( EUID != 0 )) || die 'Run as your regular user. The installer uses sudo only for packages.'
        command -v pacman >/dev/null || die 'This installer targets Arch and its derivatives.'
        choices
        upgrade
        packages
        ;;
    *) die 'Usage: ./install.sh [--preview | --files-only]' ;;
esac
offer_eww_repair
preview
if [[ $# == 0 ]]; then plan_local; fi
confirm 'Back up and apply the listed files?' || exit 0
apply_files
if [[ $# == 0 ]]; then
    plugins
    xmonad --recompile
    if [[ $(getent passwd "$(id -un)" | cut -d: -f7) != */zsh ]]; then
        if confirm 'Use Zsh as your login shell? Required for automatic startup on TTY1.'; then
            chsh -s "$(command -v zsh)"
        else
            echo 'WezTerm uses Zsh. Automatic console startup requires a Zsh login.'
        fi
    fi
    echo 'Log out and select XMonad or log in on TTY1 as configured.'
fi
