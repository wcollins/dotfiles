# Navigation
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."

# ls replacements (eza)
if command -v eza &>/dev/null; then
  alias ll="eza -la --git"
  alias lt="eza -la --tree --level=2"
else
  alias ll="ls -la"
fi

# cat replacement (bat)
if command -v bat &>/dev/null; then
  alias cat="bat --paging=never --plain"
fi

# Git
alias g="git"
alias gs="git status"
alias ga="git add"
alias gc="git commit -v"
alias gd="git diff"
alias gdc="git diff --cached"
alias gl="git log --oneline -20"
alias gp="git push"
alias gpl="git pull"
alias gco="git checkout"
alias gb="git branch"
alias gf="git fetch"

# Editor
alias v="nvim"
alias vi="nvim"
alias vim="nvim"

# Session shortcuts. A nested tmux client owns its own sessions.
unalias ta tn tl tk 2>/dev/null || true
_native_rex() {
  [[ -z ${TMUX:-} && -n ${REX_BLOCK:-} ]]
}

_rex_session() {
  local op=$1 name=${2:-} sessions id
  if [[ $# != 2 || -z $name || $name == -* ]]; then
    print -u2 "Expected one Rex session label"
    return 2
  fi
  sessions=$(command rex ls --json) || return
  id=$(jq -er --arg name "$name" '
    [.sessions[] | select(.label == $name)] |
    if length > 1 then error("Ambiguous Rex label")
    elif length == 1 then .[0].session_id
    else "" end' <<< "$sessions") || return

  if [[ -z $id ]]; then
    if [[ $op != tn && $op != ts ]]; then
      print -u2 "No Rex session named $name"
      return 1
    fi
    id=$(command rex new "$name") || return
  elif [[ $op == tn ]]; then
    print -u2 "Rex session already exists: $name"
    return 1
  elif [[ $op == tk ]]; then
    command rex kill "$id"
    return
  fi
  command rex do session.select "session_id=$id" || {
    print -u2 "Session $name exists. Select it with Ctrl+a Ctrl+j in Rex."
    return 1
  }
}

ta() {
  if _native_rex; then _rex_session ta "$@"; else tmux attach -t "$@"; fi
}
tn() {
  if _native_rex; then _rex_session tn "$@"; else tmux new -s "$@"; fi
}
tl() {
  if _native_rex; then command rex ls "$@"; else tmux list-sessions "$@"; fi
}
tk() {
  if _native_rex; then _rex_session tk "$@"; else tmux kill-session -t "$@"; fi
}
ts() {
  if _native_rex; then
    if (( $# )); then _rex_session ts "$@"; else tl; fi
    return
  fi
  if [ -z "$1" ]; then
    tmux list-sessions 2>/dev/null || echo "No sessions"
    return
  fi
  if [ -n "$TMUX" ]; then
    tmux switch-client -t "$1" 2>/dev/null || \
      { tmux new-session -d -s "$1" && tmux switch-client -t "$1"; }
  else
    tmux attach -t "$1" 2>/dev/null || \
      tmux new-session -s "$1"
  fi
}

# Misc
alias reload="source ~/.zshrc"
alias path='echo $PATH | tr ":" "\n"'
alias weather="curl wttr.in"

# Claude
alias crun="claude --dangerously-skip-permissions"

# OpenCode
alias oc="opencode --auto"
