#!/usr/bin/env bash
set -euo pipefail
umask 077
root=$(cd -- "$(dirname -- "$0")" && pwd -P)
source "$root/lib/files.sh"
mode=update
[[ -f $state/initialized ]] || die "Run ./install.sh first."
case ${1:-} in
    --preview|--local) ;;
    "") git -C "$root" pull --ff-only
        # Use the updater from the new revision.
        exec "$root/update.sh" --local ;;
    *) die "Usage: ./update.sh [--local | --preview]" ;;
esac
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
preview
if [[ ${1:-} == --preview ]] || (( ! ${#paths[@]} )); then exit 0; fi
confirm 'Apply the previewed file changes?' || exit 0
apply_files
echo 'Done. Restart the affected apps to pick up changes.'
