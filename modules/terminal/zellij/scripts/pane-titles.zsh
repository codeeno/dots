# Sets the title of the pane, see pane-titles.nix

zmodload zsh/zselect
autoload -Uz add-zsh-hook

# These would replace the title with their own, and only read this at the first prompt
KITTY_SHELL_INTEGRATION+=" no-title"
GHOSTTY_SHELL_FEATURES=${GHOSTTY_SHELL_FEATURES//title/}

_title_job=0
_title_ssh= # name of the pane while ssh is running

_title_set() {
  local root=$PWD dir=
  while [[ $root != / && ! -e $root/.git ]]; do root=${root:h}; done
  if [[ $root == / ]]; then
    dir=${(%):-%1~}
  elif [[ $PWD != $root ]]; then
    dir=${PWD#$root/}
  fi
  _title_text="${_title_symbols[$1]:+$_title_symbols[$1] }$1${dir:+ $dir}"
  print -rn -- $'\e]2;'$_title_text$'\a'
}

# Prints the title of this pane, or its name if it has one
_title_current() {
  zellij action list-panes --json |
    jq -r --argjson id $ZELLIJ_PANE_ID '.[] | select(.id == $id and (.is_plugin | not)).title'
}

# The host in the arguments of ssh
_title_ssh_host() {
  while (($#)); do
    case $1 in
      -*[BbcDEeFIiJLlmOopQRSWw]) shift ;; # options followed by a value
      -*) ;;
      *) print -r -- ${${1#ssh://}##*@}; return ;;
    esac
    shift
  done
}

_title_precmd() {
  if ((_title_job)); then
    kill $_title_job 2>/dev/null
    _title_job=0
  fi
  if [[ -n $_title_ssh ]]; then
    [[ $(_title_current) == $_title_ssh ]] && zellij action undo-rename-pane -p $ZELLIJ_PANE_ID
    _title_ssh=
  fi
  _title_set zsh
}

# $3 is the command with aliases expanded
_title_preexec() {
  local program host i
  local -a words=(${(z)3})
  if [[ $words[1] == fg ]]; then
    words=(${(z)jobtexts[${(k)jobstates[(r)*:+:*]}]})
  fi
  for ((i = 1; i <= $#words; i++)); do
    case $words[i] in
      *=* | -* | sudo | env | command | exec | noglob | time) ;;
      # Functions that start these
      lg) program=lazygit; break ;;
      y) program=yazi; break ;;
      [[:alnum:]_./~]*) program=${words[i]:t}; break ;;
    esac
  done
  [[ -n $program ]] || return
  # Remote shells set a title of their own, often with a long path. A name takes
  # precedence over that, unless there already is one set by hand
  if [[ $program == ssh && $(_title_current) == $_title_text ]]; then
    host=$(_title_ssh_host "${(@Q)words[i+1,-1]}")
    _title_ssh="$_title_symbols[ssh] ssh${host:+: $host}"
    zellij action rename-pane -p $ZELLIJ_PANE_ID -- $_title_ssh
    return
  fi
  # Wait 0.1 seconds, so that commands that end right away do not flicker
  { zselect -t 10; _title_set $program } &!
  _title_job=$!
}

add-zsh-hook precmd _title_precmd
add-zsh-hook preexec _title_preexec
