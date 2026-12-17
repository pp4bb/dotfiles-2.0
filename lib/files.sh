# Shared copy engine. The index is the allowlist, never glob a user's home.
state=${XDG_STATE_HOME:-$HOME/.local/state}/portable-dotfiles
profile="$HOME/.config/portable-dotfiles/pc"
panel="${XDG_CACHE_HOME:-$HOME/.cache}/portable-dotfiles/tint2-2933dc05a90a286094d91b97c4cb9cb65c6974a2/tint2"
declare -a paths=() sources=() seen=()
conflicts=0
backup=''
eww_scripts=.config/eww/scripts
eww_target=../eww-1920/scripts
repair_eww=no

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
confirm() {
    local answer
    read -r -p "$1 [y/N] " answer || return 1
    [[ ${answer,,} == y || ${answer,,} == yes ]]
}

# Include executability, since a non-executable shortcut is a local change too.
fingerprint() {
    local hash flag=-
    hash=$(sha256sum < "$1") || return 1
    if [[ -x $1 ]]; then flag=x; fi
    printf '%s%s' "$flag" "${hash%% *}"
}

current() {
    local path="$HOME/$1" part="$HOME/$1"
    while [[ $part != "$HOME" ]]; do
        if [[ -L $part ]]; then echo linked; return; fi
        part=${part%/*}
    done
    if [[ ! -e $path ]]; then echo absent
    elif [[ ! -f $path ]]; then echo blocked
    else fingerprint "$path"
    fi
}

conflict() {
    printf 'KEEP     %s (%s)\n' "$1" "$2"
    ((++conflicts))
}

# Only recognize the legacy link when both parent directories are real.
broken_eww_link() {
    local path="$HOME/$eww_scripts"
    [[ ! -L $HOME/.config && ! -L $HOME/.config/eww &&
       -L $path && ! -e $path && $(readlink -- "$path") == "$eww_target" &&
       ! -L $HOME/.config/eww-1920 ]]
}

offer_eww_repair() {
    broken_eww_link || return 0
    printf 'Broken link: %s/%s -> %s\n' "$HOME" "$eww_scripts" "$eww_target"
    if [[ ${1:-} != preview ]] && confirm 'Back up this broken link and restore the Eww scripts after copy approval?'; then
        repair_eww=yes
    else
        echo 'Keeping the link. Dashboard and sidebar helpers may be unavailable. Run the installer to repair it.'
    fi
}

plan_file() {
    local rel=$1 src=$2 old new last='' action
    [[ $rel != /* && /$rel/ != */../* ]] || die "Invalid destination: $rel"
    [[ -f $src && ! -L $src ]] || die "Missing regular source $src"
    old=$(current "$rel")
    if [[ $repair_eww == yes && $rel == "$eww_scripts/"* ]]; then
        # These files will be absent once the approved dangling link is backed up.
        old=absent
    elif [[ -f $state/installed/$rel ]]; then
        last=$(<"$state/installed/$rel")
    fi
    case "$old" in linked|blocked) conflict "$rel" "$old"; return;; esac
    new=$(fingerprint "$src")
    if [[ $old == "$new" ]]; then
        if [[ $last == "$new" ]]; then return; fi
        action=TRACK
    elif [[ -n $last && $old != "$last" ]]; then
        conflict "$rel" "locally modified or deleted"
        return
    elif [[ $old == absent ]]; then action=CREATE
    elif [[ -n $last ]]; then action=UPDATE
    elif [[ $mode == install && ! -f $state/initialized ]]; then action=BACKUP
    else
        conflict "$rel" "unmanaged file"
        return
    fi
    printf '%-8s %s\n' "$action" "$rel"
    paths+=("$rel")
    sources+=("$src")
    seen+=("$old")
}

preview() {
    local item
    git -C "$root" ls-files -z -- home fonts > "$scratch/manifest"
    [[ -s $scratch/manifest ]] || die "Use a Git clone of this repository."
    while IFS= read -r -d '' item; do
        case "$item" in
            home/*) plan_file "${item#home/}" "$root/$item";;
            fonts/*.otf|fonts/*.ttf|fonts/*.TTF)
                plan_file ".local/share/fonts/portable-dotfiles/${item#fonts/}" "$root/$item";;
        esac
    done < "$scratch/manifest"
    if [[ -f $panel ]]; then
        plan_file ".local/lib/portable-dotfiles/tint2" "$panel"
    fi
    printf '%d pending, %d protected.\n' "${#paths[@]}" "$conflicts"
}

prepare_backup() {
    local rel=$1
    if [[ -z $backup ]]; then
        mkdir -p "$state/backups"
        backup=$(mktemp -d "$state/backups/$(date +%Y%m%d-%H%M%S).XXXXXX")
        printf 'Backups: %s\n' "$backup"
    fi
    mkdir -p "$backup/$(dirname "$rel")"
}

save_original() {
    local rel=$1
    if [[ ! -f $HOME/$rel ]]; then return; fi
    prepare_backup "$rel"
    cp -p -- "$HOME/$rel" "$backup/$rel"
}

apply_files() {
    local i rel src dest tmp record old new
    if [[ $repair_eww == yes ]]; then
        broken_eww_link || die 'Eww link changed during preview. Run the installer again.'
        prepare_backup "$eww_scripts"
        cp -P -- "$HOME/$eww_scripts" "$backup/$eww_scripts" ||
            die 'Could not back up the link. Dashboard and sidebar helpers may be unavailable.'
        [[ $(readlink -- "$backup/$eww_scripts") == "$eww_target" ]] && broken_eww_link ||
            die 'Eww link changed during backup. Run the installer again.'
        unlink "$HOME/$eww_scripts"
    fi
    mkdir -p "$state/installed"
    for i in "${!paths[@]}"; do
        rel=${paths[i]}
        src=${sources[i]}
        dest="$HOME/$rel"
        old=$(current "$rel")
        if [[ $old != "${seen[i]}" ]]; then
            conflict "$rel" "changed during preview"
            continue
        fi
        new=$(fingerprint "$src")
        if [[ $old != "$new" ]]; then
            save_original "$rel"
            mkdir -p "${dest%/*}"
            tmp=$(mktemp "${dest%/*}/.portable.XXXXXXXX")
            cp -- "$src" "$tmp"
            if [[ -x $src ]]; then chmod 700 "$tmp"; fi
            mv -fT -- "$tmp" "$dest"
        fi
        record="$state/installed/$rel"
        mkdir -p "${record%/*}"
        printf '%s\n' "$new" > "$record.tmp"
        mv -fT -- "$record.tmp" "$record"
    done
    touch "$state/initialized"
    if command -v fc-cache >/dev/null && [[ -d $HOME/.local/share/fonts/portable-dotfiles ]]; then
        fc-cache "$HOME/.local/share/fonts/portable-dotfiles"
    fi
    if (( conflicts )); then
        echo 'Review KEEP entries manually. Your installed versions have been left alone.'
    fi
}
