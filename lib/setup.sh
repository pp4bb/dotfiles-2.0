# Only the installer handles system dependencies and machine-specific choices.
ask_number() {
    local value
    while true; do
        read -r -p "$1 [$2] " value || exit 1
        value=${value:-$2}
        if [[ $value =~ ^[1-9][0-9]{0,3}$ ]] && (( value >= $3 )); then
            printf '%s' "$value"
            return
        fi
        printf 'Enter a whole number of minutes, at least %s.\n' "$3" >&2
    done
}

choices() {
    local answer
    login=display
    lock=5
    suspend=10
    if [[ -f $profile ]]; then
        read -r login lock suspend < "$profile"
    fi
    while true; do
        read -r -p "Start XMonad via display manager or console login (display/tty1) [$login] " answer || exit 1
        answer=${answer:-$login}
        case "$answer" in display|tty1) login=$answer; break;; esac
    done
    lock=$(ask_number 'Idle minutes before locking' "$lock" 1)
    suspend=$(ask_number 'Additional idle minutes before suspend (minimum 10)' "$suspend" 10)
    printf 'Login: %s. Lock at %d minutes, suspend at %d total. Warning 30 seconds before lock.\n' \
        "$login" "$lock" "$((lock+suspend))"
}

upgrade() {
    if confirm 'Perform a full system upgrade? You can review the transaction in pacman.'; then
        sudo pacman -Syu || die 'Upgrade incomplete. Complete sudo pacman -Syu before retrying installation.'
    else
        echo 'Keeping existing package lists. No full upgrade requested.'
    fi
}

packages() {
    local helper name
    local -a official aur=()
    mapfile -t official < <(sed '/^#/d' "$root/lib/packages" | tr -s ' ' '\n' | sed '/^$/d')
    sudo pacman -S --needed "${official[@]}" || die 'Check your mirrors and perform a full system upgrade before retrying.'
    while read -r name; do
        if ! pacman -T "$name" >/dev/null; then aur+=("$name"); fi
    done < "$root/lib/aur"
    if (( ${#aur[@]} )); then
        printf 'AUR packages to review: %s\n' "${aur[*]}"
        if command -v yay >/dev/null; then helper=yay
        elif command -v paru >/dev/null; then helper=paru
        else
            confirm 'No yay or paru found. Download the yay-bin AUR recipe for review?' || die 'Install an AUR helper and retry.'
            git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$scratch/yay-bin"
            cat "$scratch/yay-bin/PKGBUILD"
            confirm 'Build and install this yay-bin package?' || die 'AUR setup cancelled.'
            (cd "$scratch/yay-bin" && makepkg -si)
            helper=yay
        fi
        "$helper" -S --needed "${aur[@]}"
        pacman -T "${aur[@]}" || die 'Missing AUR dependencies.'
    fi
    "$root/lib/build-panel"
}

# Append narrowly scoped includes, never replace Git identity or unrelated login logic.
plan_local() {
    local target src
    target=.config/portable-dotfiles/pc
    printf '%s %s %s\n' "$login" "$lock" "$suspend" > "$scratch/pc"
    plan_setting "$target" "$scratch/pc"

    if ! git config --global --get-all include.path 2>/dev/null | grep -Fxq '~/.config/git/portable.inc'; then
        src="$scratch/gitconfig"
        if [[ -f $HOME/.gitconfig ]]; then cp "$HOME/.gitconfig" "$src"; fi
        git config --file "$src" --add include.path '~/.config/git/portable.inc'
        plan_setting .gitconfig "$src"
    fi
    src="$scratch/zprofile"
    # Only remove the line that this installer owns.
    if [[ -f $HOME/.zprofile ]]; then
        sed '\|^source ~/.config/portable-dotfiles/login.zsh # portable-dotfiles$|d' "$HOME/.zprofile" > "$src"
    else
        : > "$src"
    fi
    if [[ $login == tty1 ]]; then
        if grep -Eq '^[^#]*\bstartx\b' "$src"; then
            die 'Existing .zprofile starts X. Reconcile it before enabling TTY1 startup.'
        fi
        if [[ -s $src && -n $(tail -c 1 "$src") ]]; then printf '\n' >> "$src"; fi
        printf '%s\n' 'source ~/.config/portable-dotfiles/login.zsh # portable-dotfiles' >> "$src"
    fi
    if [[ $login == tty1 ]] || { [[ -f $HOME/.zprofile ]] && ! cmp -s "$src" "$HOME/.zprofile"; }; then
        plan_setting .zprofile "$src"
    fi
}

plan_setting() {
    local old
    old=$(current "$1")
    case "$old" in linked|blocked) die "Cannot safely edit $1 ($old).";; esac
    if [[ $old == "$(fingerprint "$2")" ]]; then return; fi
    printf 'LOCAL    %s (back up before changing)\n' "$1"
    paths+=("$1")
    sources+=("$2")
    seen+=("$old")
}

plugins() {
    local tpm="$HOME/.config/tmux/plugins/tpm" socket="$scratch/tmux"
    if cmp -s "$root/home/.config/yazi/package.toml" "$HOME/.config/yazi/package.toml" &&
        [[ ! -e $HOME/.config/yazi/flavors/monokai.yazi ]]; then
        ya pkg install
    fi
    if cmp -s "$root/home/.config/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"; then
        if [[ ! -d $tpm ]]; then
            git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm"
        fi
        # Keep TPM isolated from any existing tmux server.
        tmux -S "$socket" -f /dev/null new-session -d -s setup 'sleep 900'
        tmux -S "$socket" set-environment -g TMUX_PLUGIN_MANAGER_PATH "$HOME/.config/tmux/plugins/"
        local result=0
        TMUX="$socket,0,0" "$tpm/bin/install_plugins" || result=$?
        tmux -S "$socket" kill-server
        (( result == 0 )) || die 'TPM could not install all plugins. Check the log and rerun.'
    fi
    if cmp -s "$root/home/.config/nvim/init.lua" "$HOME/.config/nvim/init.lua" &&
        cmp -s "$root/home/.config/nvim/lazy-lock.json" "$HOME/.config/nvim/lazy-lock.json"; then
        # Initial plugin discovery can rewrite lazy's lockfile. Use only a scratch
        # copy for that pass, then restore the versions from the shipped lock.
        local lockfile="$root/home/.config/nvim/lazy-lock.json"
        if [[ ! -d ${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy/NvChad ]]; then
            cp "$lockfile" "$scratch/bootstrap.json"
            PORTABLE_NVIM_LOCK="$scratch/bootstrap.json" nvim --headless '+qa!'
        fi
        cp "$lockfile" "$scratch/restore.json"
        PORTABLE_NVIM_LOCK="$scratch/restore.json" nvim --headless '+Lazy! restore' '+qa!'
    else
        echo 'Local Neovim changes detected. Skipping unattended plugin restore.'
    fi
}
