#!/usr/bin/env bash
# Works without Arch, sudo, network access or a graphical session.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/test home" XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache"
unset XDG_CONFIG_HOME GIT_DIR GIT_WORK_TREE
mkdir -p "$HOME/.config" "$HOME/bin" "$tmp/source/home/.config"
cd "$tmp/source"
git init -q -b main
cp -R "$root"/{lib,install.sh,update.sh} .
cp "$root/home/.config/starship.toml" home/.config/
echo original > "$HOME/.config/starship.toml"
echo untouched > "$HOME/bin/personal"
echo initial > home/.zshrc
echo another > 'home/file with spaces'
git add .
commit() { git -c user.name=Test -c user.email=test@example.invalid commit -qm "$1"; }
commit first
git clone -q . "$tmp/pc"
cd "$tmp/pc"
report="$tmp/report"

./install.sh --preview > "$report"
grep -q 'BACKUP.*starship.toml' "$report"
[[ $(cat "$HOME/.config/starship.toml") == original && ! -e $XDG_STATE_HOME ]]
./install.sh --files-only <<< n > "$report"
[[ ! -e $HOME/.zshrc ]]
./install.sh --files-only <<< y > "$report"
cmp home/.config/starship.toml "$HOME/.config/starship.toml"
original=$(find "$XDG_STATE_HOME" -path '*/backups/*/.config/starship.toml' -print -quit)
[[ $(cat "$original") == original ]]
[[ ! -L "$HOME/.zshrc" && -e "$HOME/file with spaces" ]]
./install.sh --files-only <<< y > "$report"
grep -q '0 pending, 0 protected' "$report"
echo "PASS  preview, decline, backup, copies, repeat install"

echo local > "$HOME/.zshrc"
rm "$HOME/file with spaces"
echo my-file > "$HOME/existing"
ln -s "$HOME/bin" "$HOME/link"
(
    cd "$tmp/source"
    echo second > home/.config/starship.toml
    echo upstream > home/.zshrc
    echo upstream > 'home/file with spaces'
    echo upstream > home/existing
    mkdir home/link
    echo upstream > home/link/personal
    echo added > home/new
    git add .
    commit second
)
./update.sh <<< y > "$report"
grep -q '2 pending, 4 protected' "$report"
[[ $(cat "$HOME/.zshrc") == local && $(cat "$HOME/.config/starship.toml") == second ]]
[[ ! -e "$HOME/file with spaces" && $(cat "$HOME/bin/personal") == untouched ]]
[[ $(cat "$HOME/existing") == my-file && $(cat "$HOME/new") == added ]]
./update.sh --local > "$report"
grep -q '0 pending, 4 protected' "$report"
cp "$original" "$HOME/.config/starship.toml"
[[ $(cat "$HOME/.config/starship.toml") == original ]]
echo "PASS  pull, conflict, deletion, symlink, unrelated file, repeat update, restore"

# Exercise the interactive paths without invoking the host's package manager.
source lib/files.sh
source lib/setup.sh
scratch=$tmp/scratch
mkdir "$scratch"
sudo() { printf '%s\n' "$*" >> "$tmp/transactions"; return "${result:-0}"; }
upgrade <<< n > /dev/null
[[ ! -e $tmp/transactions ]]
upgrade <<< y
[[ $(cat "$tmp/transactions") == 'pacman -Syu' ]]
if (result=1; upgrade <<< y; touch "$tmp/continued") 2>/dev/null; then exit 1; fi
[[ ! -e $tmp/continued ]]
echo "PASS  upgrade declined, accepted and cancelled"

printf '[user]\n    name = Local\n' > "$HOME/.gitconfig"
printf 'export EXISTING=1' > "$HOME/.zprofile"
choices <<< $'tty1\n3\n2\n11' >/dev/null 2>&1
[[ $lock == 3 && $suspend == 11 ]]
plan_local > "$report"
apply_files > "$report"
[[ $(git config --global user.name) == Local ]]
[[ $(cat "$profile") == 'tty1 3 11' ]]
grep -qx 'export EXISTING=1' "$HOME/.zprofile"
grep -q 'source ~/.config/portable-dotfiles/login.zsh' "$HOME/.zprofile"
paths=(); sources=(); seen=()
choices <<< $'display\n\n' > /dev/null
plan_local > "$report"
apply_files > "$report"
[[ $(cat "$profile") == 'display 3 11' && $(cat "$HOME/.zprofile") == 'export EXISTING=1' ]]
[[ $(git config --global --get-all include.path | wc -l) == 1 ]]
echo "PASS  local preferences, input bounds, login switch, Git identity"


# Only the install path can offer a migration, and neither prompt alone authorizes it.
(
    export HOME="$tmp/legacy" XDG_STATE_HOME="$tmp/legacy-state"
    rel=.config/eww/scripts
    target=../eww-1920/scripts
    mkdir -p "$HOME/.config/eww" "home/$rel"
    cp "$root/home/$rel/quotes" "home/$rel/"
    git add "home/$rel/quotes"
    ln -s "$target" "$HOME/$rel"
    ./install.sh --preview </dev/null > "$report"
    grep -Fq "$target" "$report"
    [[ -L $HOME/$rel && ! -e $XDG_STATE_HOME ]]
    ./install.sh --files-only <<< $'y\nn' > "$report"
    [[ -L $HOME/$rel && ! -e $XDG_STATE_HOME ]]
    ./install.sh --files-only <<< $'n\ny' > "$report"
    [[ -L $HOME/$rel ]]
    ./update.sh --local <<< y > "$report"
    [[ -L $HOME/$rel ]]
    ./install.sh --files-only <<< $'y\ny' > "$report"
    [[ ! -L $HOME/$rel && -x $HOME/$rel/quotes ]]
    saved=$(find "$XDG_STATE_HOME" -type l -path "*/backups/*/$rel" -print -quit)
    [[ $(readlink "$saved") == "$target" ]]
    ./update.sh --local </dev/null > "$report"
    grep -q '0 pending' "$report"
    mv "$HOME/$rel" "$HOME/custom"
    cp -P "$saved" "$HOME/$rel"
    mkdir -p "$HOME/.config/eww-1920/scripts"
    ./install.sh --files-only <<< y > "$report"
    [[ -L $HOME/$rel && ! -e $HOME/$rel/quotes ]]
    ! grep -q 'Broken link:' "$report"
    unlink "$HOME/$rel"
    ln -s ../unrelated "$HOME/$rel"
    ./install.sh --files-only <<< y > "$report"
    [[ $(readlink "$HOME/$rel") == ../unrelated ]]
    ! grep -q 'Broken link:' "$report"
)
echo "PASS  Eww migration, decline, backup, restore, update and unrelated links"


# Exercise the actual launcher while keeping Eww and X11 inside the fixture.
(
    export HOME="$tmp/display" PATH="$tmp/display/bin:$PATH" GDK_SCALE=1
    mkdir -p "$HOME/bin" "$HOME/.config/eww/scripts" "$HOME/.cache/portable-desktop/weather"
    sed 's|^eww=/usr/bin/eww$|eww="$HOME/bin/mock-eww"|' "$root/home/bin/dashboard" > "$HOME/bin/dashboard"
    grep -qxF 'eww="$HOME/bin/mock-eww"' "$HOME/bin/dashboard"
    printf '#!/bin/sh\ncat "$HOME/layout"\n' > "$HOME/bin/xrandr"
    printf '#!/bin/sh\necho "$*" >> "$HOME/commands"\n' > "$HOME/bin/mock-eww"
    printf '#!/bin/sh\nexit 0\n' > "$HOME/.config/eww/scripts/getvpnstat"
    echo offline > "$HOME/.cache/portable-desktop/weather/weather-stat"
    chmod +x "$HOME"/bin/* "$HOME/.config/eww/scripts/getvpnstat"
    printf '%s\n' 'HDMI-0 connected 1920x1080+0+360' 'DP-0 connected primary 2560x1440+1920+0' > "$HOME/layout"
    dashboard open 1920 0 2560 1440
    dashboard open 0 360 1920 1080
    grep -qxF 'open dashboard --screen DP-0 --arg s=1.33333' "$HOME/commands"
    grep -qxF 'open dashboard --screen HDMI-0 --arg s=1.00000' "$HOME/commands"
    echo 'DP-2 connected primary 1920x1080+0+0' > "$HOME/layout"
    if dashboard open 0 360 1920 1080 2>/dev/null; then exit 1; fi
    dashboard open 0 0 1920 1080
    grep -qxF 'open dashboard --screen DP-2 --arg s=1.00000' "$HOME/commands"
)
echo "PASS  focused monitor, scaling and changed connectors"
