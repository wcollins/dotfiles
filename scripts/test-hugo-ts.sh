#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
ln -s "$(command -v jq)" "$TEST_DIR/jq"
cat >"$TEST_DIR/tailscale" <<'SH'
#!/bin/sh
[ "$*" = "status --json" ] || exit 2
printf '%s\n' "$TS_INFO"
SH
cat >"$TEST_DIR/hugo" <<'SH'
#!/bin/sh
printf '%s\n' "$@" > "$HUGO_ARGS"
exit 23
SH
chmod +x "$TEST_DIR"/{tailscale,hugo}

check_case() {
  local actual=0
  rm -f "$TEST_DIR/args"
  # shellcheck disable=SC2016
  env -i HOME="$TEST_DIR" PATH="$TEST_DIR" TS_INFO="$1" HUGO_ARGS="$TEST_DIR/args" \
    "$shell_path" -f -c 'source "$1"; hugo-ts' shell "$ROOT/shared/functions.sh" \
    >"$TEST_DIR/output" 2>&1 || actual=$?
  if [[ "$actual" != "$2" ]]; then
    cat "$TEST_DIR/output" >&2
    return 1
  fi
  if [[ "$actual" == 23 ]]; then
    printf '%s\n' server -D -F --bind 100.64.1.2 --baseURL "http://$3:1313/" --port 1313 >"$TEST_DIR/expected"
    diff -u "$TEST_DIR/expected" "$TEST_DIR/args"
    grep -Fq "http://$3:1313/" "$TEST_DIR/output"
  else
    [[ ! -e "$TEST_DIR/args" ]]
  fi
}

for shell_name in bash zsh; do
  shell_path=$(command -v "$shell_name") || continue
  check_case '{"BackendState":"Running","Self":{"TailscaleIPs":["fd00::1","100.64.1.2"],"DNSName":"node.example.ts.net."}}' 23 node.example.ts.net
  check_case '{"BackendState":"Running","Self":{"TailscaleIPs":["100.64.1.2"]}}' 23 100.64.1.2
  check_case '{"BackendState":"Stopped","Self":{"TailscaleIPs":["100.64.1.2"]}}' 1
  check_case '{"BackendState":"Running","Self":{"TailscaleIPs":["fd00::1"]}}' 1
  check_case '{"BackendState":"Running","Self":{"TailscaleIPs":["0.0.0.0"]}}' 1
  printf 'Tailscale preview checks passed: %s\n' "$shell_path"
done
