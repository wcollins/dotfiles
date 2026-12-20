#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
config="$HOME/.config/rex/init.lua"
source_config="$PWD/rex/.config/rex/init.lua"
fail() {
  echo "Rex: $*" >&2; exit 1
}

if [[ -e "$config" || -L "$config" ]]; then
  [[ "$config" -ef "$source_config" ]] || fail "Move your existing $config aside before setup."
fi

verify_rex() {
  rex version --json | grep '"rex_version"' >/dev/null || fail "Expected Superlogical Rex. Check PATH for an unrelated rex."
}

case "$1" in
macos)
  if command -v rex >/dev/null; then verify_rex; fi
  if ! brew list --cask rex-app >/dev/null 2>&1; then
    brew install --cask rex-app
  fi
  ;;
server)
  [[ $EUID != 0 ]] || fail "Run setup as your development user."
  systemctl --user show-environment >/dev/null || fail "A systemd user session is required."
  package=$(dpkg-query -W -f='${db:Status-Status} ${Maintainer}' rex 2>/dev/null || true)
  if [[ "$package" == installed* && "$package" != *superlogical.com* ]]; then
    fail "Conflicting Debian rex package: $package"
  fi
  if command -v rex >/dev/null; then verify_rex; fi
  if [[ "$package" == installed* ]]; then
    if ! grep -Eq '^Suites:[[:space:]]+stable[[:space:]]*$' /etc/apt/sources.list.d/rex.sources 2>/dev/null; then
      echo "Rex: preserving existing package; apt channel is nonstable or unknown." >&2
    fi
  else
    installer=$(mktemp)
    trap 'rm -f "$installer"' EXIT
    curl -fsSL https://pkgs.superlogical.com/rex/install.sh -o "$installer"
    sh "$installer" --channel stable
  fi
  ;;
*) fail "Expected macos or server" ;;
esac

verify_rex
rex config check "$source_config" >/dev/null
stow --no-folding --target="$HOME" rex
if [[ "$1" == server ]]; then
  rex server install
  systemctl --user is-active --quiet rex.socket
  [[ $(loginctl show-user "$(id -un)" -p Linger --value) == yes ]] ||
    fail "Logout persistence requires loginctl enable-linger."
fi
rex config reload
