#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" PATH="$tmp/bin:$PATH" LOG="$tmp/log"
mkdir -p "$HOME/.config" "$tmp/bin"
ln -s "$root" "$HOME/dotfiles"
unset TMUX REX_BLOCK PACKAGE SELECT_EXIT

cat >"$tmp/bin/mock" <<'SH'
#!/bin/sh
echo "${0##*/} $*" >>"$LOG"
case "${0##*/} $1" in
  "uname -s") echo "$OS_NAME" ;;
  "curl "*) exit 99 ;;
  "brew list") test -f "$HOME/cask" ;;
  "brew install") touch "$HOME/cask" ;;
  "rex version") echo '{"rex_version":"1"}' ;;
  "rex ls") echo "${LIST:?}" ;;
  "rex new") echo "session:new" ;;
  "rex do") exit "${SELECT_EXIT:-0}" ;;
  "dpkg-query -W") echo "${PACKAGE:-installed Superlogical <hello@superlogical.com>}" ;;
  "loginctl show-user") echo yes ;;
esac
SH
chmod +x "$tmp/bin/mock"
for tool in uname getent curl brew rex tmux dpkg-query loginctl systemctl; do
  ln -s mock "$tmp/bin/$tool"
done
export OS_NAME=Linux
for profile in desktop wsl server macos; do
  args=(--profile "$profile")
  if [[ $profile == macos ]]; then export OS_NAME=Darwin; fi
  output=$(bash setup.sh --dry-run "${args[@]}")
  case "$profile" in
  macos | server) [[ $output == *"stow: rex"* ]] ;;
  *) [[ $output != *"stow: rex"* ]] ;;
  esac
done
[[ ! -e $HOME/.config/rex ]]
mkdir "$HOME/.config/rex"
touch "$HOME/.config/rex/init.lua"
if bash scripts/setup-rex.sh macos 2>/dev/null; then exit 1; fi
rm "$HOME/.config/rex/init.lua"
bash scripts/setup-rex.sh macos
bash scripts/setup-rex.sh macos
[[ -L "$HOME/.config/rex/init.lua" ]]
[[ $(grep -c '^brew install' "$LOG") == 1 ]]
if ((EUID != 0)); then
  if PACKAGE='installed Debian Perl Group' bash scripts/setup-rex.sh server 2>/dev/null; then exit 1; fi
  bash scripts/setup-rex.sh server
  [[ $(grep -c '^rex server install' "$LOG") == 1 ]]
fi

export LIST='{"sessions":[{"label":"work","session_id":"session:abc"}]}'
zsh -f <<'ZSH'
set -e
source zsh/.config/zsh/aliases.zsh
ta plain
export REX_BLOCK=block:test
ts work
ts fresh
tk work
if tk missing; then exit 1; fi
if SELECT_EXIT=1 ta work; then exit 1; fi
TMUX=socket tk nested
ZSH
[[ $(grep -cx 'rex do session.select session_id=session:abc' "$LOG") == 2 ]]
grep -qx 'rex do session.select session_id=session:new' "$LOG"
grep -qx 'rex kill session:abc' "$LOG"
[[ $(grep -c '^rex kill' "$LOG") == 1 ]]
[[ $(grep '^tmux ' "$LOG") == $'tmux attach -t plain\ntmux kill-session -t nested' ]]
echo "Rex setup and session checks passed"
