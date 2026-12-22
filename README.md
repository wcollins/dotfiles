```
  __| | ___ | |_ / _(_) | ___  ___
 / _` |/ _ \| __| |_| | |/ _ \/ __|
| (_| | (_) | |_|  _| | |  __/\__ \
 \__,_|\___/ \__|_| |_|_|\___||___/

```

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Debian-blue)](https://github.com/wcollins/dotfiles)
[![Shell: Zsh](https://img.shields.io/badge/shell-zsh-green)](https://github.com/wcollins/dotfiles)
[![Editor: Neovim](https://img.shields.io/badge/editor-neovim-57A143)](https://neovim.io)

> macOS and Debian dotfiles managed with GNU Stow. Everforest theme everywhere.

Rex on macOS and headless Debian, with Neovim, Zsh, and Starship. Ghostty and tmux remain available.

## Quick Start

[GNU Stow](https://www.gnu.org/software/stow/) is required on both platforms. `setup.sh` auto-detects the OS.

### macOS

Requires [Homebrew](https://brew.sh) (`brew install stow`).

```bash
git clone https://github.com/wcollins/dotfiles.git ~/dotfiles
cd ~/dotfiles

./setup.sh                            # install Rex and symlink packages into ~
./setup.sh --dry-run                  # preview first

brew bundle install --file=brew/Brewfile  # install CLI tools, fonts, Ghostty
```

### Debian

Requires `sudo` access. `setup.sh` runs `scripts/install-packages.sh` automatically — installs CLI tools via apt plus alternative installers for Starship, mise, lazygit, Neovim 0.11+ (AppImage when apt's version is older), etc.

```bash
git clone https://github.com/wcollins/dotfiles.git ~/dotfiles
cd ~/dotfiles
sudo apt install -y stow

./setup.sh --profile desktop          # daily-driver: GUI, Ghostty, Nerd Fonts
./setup.sh --profile server           # headless with personal Rex server (Linux default)
./setup.sh --profile wsl              # Windows Subsystem for Linux
./setup.sh --profile desktop --dry-run  # preview first
```

> [!NOTE]
> Install [Zap](https://www.zapzsh.com) for zsh plugin management. Tmux plugins install with `<prefix> + I` after first launch.

> [!TIP]
> On Linux, setup offers to make zsh your default login shell (`Make zsh your default shell? [Y/n]`, default Yes). Installing the `zsh` package doesn't change your login shell on its own, so accept this to have the config load on a fresh box — then log out and back in. It's idempotent and skipped under `--dry-run` or non-interactive runs.

## Rex

On macOS 15 or later, setup installs the stable `rex-app` Homebrew cask.
After installing the Brewfile, open Rex and press `Ctrl+a`, then `a` in a local
session to apply the font, cursor, copy-on-selection, and Ghostty Everforest
Dark Hard palette. The action expects Ghostty in `/Applications`. Setup
leaves macOS file associations and Rex Remote Control permissions alone.

On headless Debian, run setup as your development user in a systemd login
session. Setup uses [Superlogical's stable apt repository](https://www.superlogical.com/rex/docs/linux/installation)
for new installs and refuses Debian's unrelated Perl `rex` package. Existing
Superlogical installs retain their channel; setup warns if it cannot confirm
stable. `rex server install`
enables the personal socket and account lingering, so user services can run
after logout. No TCP listener is added. Desktop and WSL skip Rex.

Both profiles link `~/.config/rex/init.lua`. Move an existing unmanaged file
aside first. Check changes with `rex config check` and `rex config reload`.
On the Mac, test `rex -S ssh://user@host ls`, then add `ssh://user@host`
in Rex. Disconnect and reconnect to verify persistence. Try copying a line
from a remote pane and pasting locally.

| After `Ctrl+a` | Action |
|---|---|
| `Ctrl+j` | Session picker |
| `v` / `s` | Split right / down |
| `h/j/k/l` or shifted variants | Focus or resize a pane |
| `c`, `n`, `p` | New, next, or previous tab |
| `z`, `[` | Zoom or enter copy mode (`v` to select, `y` to copy) |
| `Ctrl+a` | Forward the prefix to nested tmux |

In a new Zsh shell, `tl` lists sessions, `tn name` creates, `ta name`
selects, `ts name` selects or creates, and `tk name` kills. Native Rex panes
use exact Rex labels. Nested tmux and other terminals use tmux. Rex app
selection requires a connected client accepting actions. In the Rex app,
open Settings (`Cmd+,`) > General > Client Info > Remote Control.
With that permission off, use the session picker. A newly
created session remains available even when selection fails.

`Ctrl+Shift+n` opens the session picker without a prefix. The `Ctrl+a Ctrl+j`
shortcut still works. `Ctrl+Shift+h/l` focuses the left or right Rex pane.
Rex handles these keys before Neovim or nested tmux. In Neovim,
`Ctrl+Shift+j/k` moves between windows first, then Rex panes at the edge.

To revert, use Ghostty and tmux. After saving work, run `rex server uninstall`
on Debian and `stow -D --no-folding rex` in `~/dotfiles` on each host.
Review account lingering separately before disabling it, since other services
may depend on it. Rerunning setup reinstates Rex.

## Markdown in Neovim

Markdown opens as plain source. In normal mode, press `Space m p` to toggle
a live preview on the right. The preview follows your cursor and updates
as you type, before you save. Use `Space m r` to toggle inline rendering
or `Space m b` to open the browser preview for images and Mermaid diagrams.

## What's Inside

Each directory is a [GNU Stow](https://www.gnu.org/software/stow/) package — files mirror their target location under `$HOME`.

| Package | What it configures |
|---------|--------------------|
| `brew` | Brewfile — fzf, ripgrep, eza, lazygit, bat, zoxide, and more (macOS only) |
| `ghostty` | Ghostty terminal — Everforest Dark Hard, JetBrains Mono Nerd Font, cursor smear shader |
| `git` | Git config with SSH commit signing, diff-so-fancy, aliases |
| `nvim` | Neovim with lazy.nvim |
| `rex` | Shared Rex shortcuts and Mac appearance action |
| `secrets` | 1Password CLI secrets loader (configurable vault/item) |
| `starship` | Starship prompt with Everforest palette |
| `tmux` | Tmux (prefix `C-a`), vim-tmux-navigator, tmux-yank, TPM |
| `zsh` | Zsh with Zap, fzf + zoxide integration, aliases, functions |

## Local Overrides

Machine-specific config goes in these files (gitignored via `*.local`):

| File | Purpose |
|------|---------|
| `~/.zshrc.local` | Shell customizations |
| `~/.gitconfig.local` | Git settings (SSH signing key goes here) |

## Post-Install

### Hugo LAN preview

Run `hugo-lan` from a Hugo site directory. It prompts for this machine's LAN
IPv4 address, then starts `hugo server -D` on that address at port 1313. Enter
an address assigned to the hosting machine, not the device viewing the site.
Open the printed URL from another device on your LAN. Drafts are included.
Press Ctrl-C to stop; blank input or Ctrl-D cancels the prompt.

Zsh loads the function automatically. To use it immediately in either Bash or
Zsh, source the shared helpers:

```bash
source ~/dotfiles/shared/functions.sh
cd ~/code/blog
hugo-lan
```

To load it in every Bash session, add `source "$HOME/dotfiles/shared/functions.sh"`
to your local `~/.bashrc`. No machine-specific IP is stored in the repository.

Run the helper checks with `bash scripts/test-hugo-lan.sh`.

### Hugo Tailscale preview

Run `hugo-ts` from a Hugo site directory with Hugo, the Tailscale CLI, and `jq`
on your PATH. Zsh loads the helper automatically. In Bash, first run
`source ~/dotfiles/shared/functions.sh`.

The preview binds only to this machine's Tailscale IPv4 address. Open the
printed `http://<MagicDNS-name>:1313/` URL on a device with tailnet access.
If Tailscale reports no DNS name, the helper uses the IPv4 address instead.
Drafts and future posts are visible. Press Ctrl-C to stop.

Run `bash scripts/test-hugo-ts.sh` to check the helper.

### Initial configuration

- Set your SSH signing key in `~/.gitconfig.local`
- Create `~/.zshrc.local` for machine-specific shell config
- Install tmux plugins: open tmux, press `C-a` then `I`
- For 1Password secrets: create `~/.secrets` with `OP_SERVICE_ACCOUNT_TOKEN`, then run `secrets --load`
- On Linux, if you accepted the default-shell prompt, log out and back in (or open a new terminal) so zsh becomes active

## License
MIT - Do whatever you want with it

## Acknowledgments
Standing on the shoulders of giants and inspired by countless dotfile repos across GitHub. Evolved from my original [archive-dotfiles](https://github.com/wcollins/archive-dotfiles) project that went through many years of iteration and taught many lessons in the _pre-AI_ world. Shoutout to [Alex Perkins](https://github.com/bumpsinthewire) for convincing me to try [Ghostty](https://ghostty.org/).

---

## 💡 Remember
```
"Perfection is achieved not when there is nothing more to add,
but when there is nothing left to take away."

                                 - Antoine de Saint-Exupéry
```
