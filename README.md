# Portable XMonad dotfiles

Reproduce my Arch desktop on another PC, then update only the files that have not changed locally. This fork of [Axarva/dotfiles-2.0](https://github.com/Axarva/dotfiles-2.0) uses **regular file copies**, keeps login and idle preferences on each PC and makes backups before replacing files.

![XMonad with the sidebar open on a clean Arch VM](screenshots/sidebar.png)

## First installation

Use an x86-64 Arch Linux or Arch-based system with working graphics drivers, Internet access, Git and sudo. Run the installer as your normal user. Start from a Git clone so the installer can identify the tracked files.

```sh
git clone https://github.com/pp4bb/dotfiles-2.0.git
cd dotfiles-2.0
./install.sh --preview
./install.sh
```

The preview lists the shared files. The interactive install also shows the local changes and the newly built panel before copying. **Packages are installed before the copy prompt.** Declining that prompt leaves package changes in place.

1. Choose `display` to select XMonad from an existing X11 login manager, or `tty1` to run `startx` on the first console after a Zsh login. The installer offers to change your login shell. It leaves other consoles and your existing `.xinitrc` alone.
2. Choose the number of idle minutes before locking, then the additional minutes before suspend. Defaults are 5 and 10, with a warning 30 seconds before locking. [xautolock](https://www.mankier.com/1/xautolock.1x) requires at least 10 minutes for the second timer.
3. Decide whether to upgrade the system. Accept to review `pacman -Syu` interactively. Decline to keep the existing package lists. If an upgrade fails or is cancelled after refreshing them, finish a full upgrade before retrying. [Arch does not support partial upgrades](https://wiki.archlinux.org/title/System_maintenance#Partial_upgrades_are_unsupported).
4. Review [official packages](lib/packages) and [AUR packages](lib/aur). The installer prefers an existing Yay or Paru. If neither is installed, it offers the `yay-bin` recipe for review. Read AUR build instructions before approving them. Building Eww and the other packages can take time and require compilers.
5. Review the paths, approve the copies and allow plugin setup to finish. Log out and use your chosen login method. Run `./install.sh` again to change these choices or retry a failed package or plugin install.

The installer builds [Axarva’s Tint2](https://github.com/Axarva/tint2-1) from a fixed, checksum-verified source archive. It uses the distribution’s Picom and selects XRender in VMs. Set `XMONAD_XRENDER=1` in the session environment to use that fallback on physical hardware.

## Update a PC

```sh
cd dotfiles-2.0
./update.sh
```

This runs a fast-forward Git pull, previews the changes and asks before copying. Use `./update.sh --local` for the current checkout without pulling, or `./update.sh --preview` to inspect it without writing. The update script never installs packages, runs a system upgrade or changes your login and timer choices.

| Preview | What happens after approval |
| --- | --- |
| CREATE | A new file is copied into your home directory. |
| BACKUP | A first-install conflict is backed up before replacement. |
| TRACK | An identical copy is recorded without replacing it. |
| UPDATE | The installed copy still matches the last installation, so the new one can replace it. |
| KEEP | A local edit, deletion, symlink or unmanaged path stays untouched. |
| LOCAL | The installer saves a per-PC preference or adds an include after backing up the original. |

Review a conflict with `diff -u ~/.zshrc home/.zshrc`. To adopt the repository version, save your edits elsewhere, copy the selected file and run `./update.sh --local` to record the match. To share your own edit instead, copy it into the checkout, review `git diff` for private data and commit it deliberately. Removing a file from Git never deletes it automatically on a PC.

Restart the affected apps after updating. For XMonad, press **Super+Q** to recompile and restart. Log out and back in for session startup changes. Run the installer to apply changes to dependencies or plugin versions.

### Recover an earlier version

The installer prints the backup directory. Each backup mirrors paths relative to your home directory. Inspect the saved version before restoring it.

```sh
state="${XDG_STATE_HOME:-$HOME/.local/state}/portable-dotfiles"
ls -lt "$state/backups"
# Replace RUN with the directory name printed during installation.
diff -u "$HOME/.zshrc" "$state/backups/RUN/.zshrc"
cp -ip "$state/backups/RUN/.zshrc" "$HOME/.zshrc"
```

A restored file that differs from the last installed copy is protected on future updates. Backups cover files, not system packages. They can contain personal data. Keep them outside this public repository.

## Terminal and editor

![Yazi previewing the wallpaper next to the NvChad dashboard in WezTerm](screenshots/terminal.png)

- WezTerm opens Zsh with Starship, autosuggestions, history substring search and syntax highlighting. Use Up/Down to search history and `ls` for directories first. Put private shell settings in `~/.zshrc.local`.
- Run `y` to follow [Yazi’s](https://yazi-rs.github.io/docs/installation/) final directory when you quit. The installer uses the pinned [Monokai flavor](https://github.com/malick-tammal/monokai.yazi), X11 clipboard support and the documented preview packages.
- tmux uses **Ctrl+Space**, TPM and Catppuccin Mocha. Navigate tmux and Neovim panes with **Ctrl+h/j/k/l**. Use **Space g g** in Neovim for LazyGit. Git and LazyGit share the Delta pager. The installer includes the shared Git settings without replacing your Git identity.
- NvChad v2.5 uses Gatekeeper and the plugin revisions in [lazy-lock.json](home/.config/nvim/lazy-lock.json). Language servers, formatters, linters and development runtimes are yours to install separately. No automatic Mason tool install runs. The minimap needs `code-minimap`. If you later install npm, run `:Lazy build markdown-preview.nvim` to enable Markdown preview.
- Python settings support Pyright, Ruff, Black and mypy. Julia expects LanguageServer in the `@nvim-lspconfig` environment and the `juliafmt` helper. The Lua and web settings remain available.

## Win+P dashboard

![Adaptive Eww dashboard on a 2560×1440 test display](screenshots/dashboard.png)

Press **Super+P** to open the dashboard on the screen with XMonad keyboard focus. **Super+Shift+P** closes just the dashboard. The sidebar has its own shortcuts. The cards and backdrop share a single Eww window. They scale from a 1920×1080 layout and keep visible edges when Picom is unavailable. Very long labels end with an ellipsis.

The [launcher](home/bin/dashboard) matches XMonad’s screen rectangle to the current XRandR output each time you open the dashboard. After a display change, reopen it once XMonad sees the new arrangement. It uses the package at `/usr/bin/eww` for both startup and shortcuts. A local build at `~/.local/lib/portable-dotfiles/eww` is the fallback. A legacy `~/bin/eww` cannot override either one. Use the same executable to inspect active windows.

### Upgrading an older setup

Run `./install.sh --preview` first. If `~/.config/eww/scripts` is a broken link to `../eww-1920/scripts`, the installer shows the target and offers to repair it. Accept both the repair prompt and the file copy prompt to save the original link in the backup and install the helper files. If you decline, the link stays in place and widgets that depend on those scripts may fail. Working links and unrelated links remain untouched. Previews and `./update.sh` never perform this repair.

Review any `KEEP` entries for XMonad, Eww and `~/bin/dashboard` together. A local XMonad configuration needs the new shortcut bindings to open the new window. Log out and back in after upgrading to start the matching Eww daemon and Picom. The forecast needs the optional weather settings below. The other cards work offline.

## Desktop shortcuts

| Keys | Action |
| --- | --- |
| Super+Shift+Enter | Open WezTerm |
| Super+O | Launch an app through Rofi |
| Super+P / Super+Shift+P | Show / close the Eww dashboard |
| Super+S / Super+Shift+S | Show / close the sidebar |
| Super+B | Toggle the five Tint2 panels |
| Super+F1 | Lock now |
| Super+Z / Super+Shift+Z | Pause / resume idle timers |
| Super+D | Toggle notifications |
| Super+Shift+Q | Open the power menu |

The desktop uses [this wallpaper](home/wallpapers/xmonad.png), Deepin Dark, Numix, Cantarell and the original panel fonts. Per-PC choices live in `~/.config/portable-dotfiles/pc`. Keep monitor layouts, SSH settings, personal Git identities and credentials local. Optional weather data uses `OPENWEATHER_API_KEY` and `OPENWEATHER_CITY_ID` from the session environment. Without those settings the widget stays offline.

## Verification

Run `bash tests/integration.sh` in the checkout. It creates temporary Git repositories and a temporary home directory, simulates package transactions, and checks preview, backups, conflict detection, repeat runs, login preferences, link repair, monitor changes and restoration. It does not change your desktop or install packages.

The reference environment is Arch Linux x86-64. Arch derivatives may have different repository versions or AUR compatibility. Hardware-specific suspend, audio, brightness and GPU behavior should be checked on each PC.

This fork retains the [upstream license](LICENSE) and author credits. The original project’s start page and legacy screenshots are reference material. The Arch installer only copies tracked files in `home/`, the bundled fonts, and the locally built panel.
