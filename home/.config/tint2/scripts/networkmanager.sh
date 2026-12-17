#!/bin/sh
# Read local routes only. This also works on PCs without NetworkManager.
if ip route show default | grep -q '^default'; then printf ' '; else printf ' '; fi
