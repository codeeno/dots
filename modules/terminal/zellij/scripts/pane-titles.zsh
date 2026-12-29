# Sets the title of the pane, see pane-titles.nix

zmodload zsh/zselect
autoload -Uz add-zsh-hook

# These would replace the title with their own, and only read this at the first prompt
KITTY_SHELL_INTEGRATION+=" no-title"
GHOSTTY_SHELL_FEATURES=${GHOSTTY_SHELL_FEATURES//title/}

_title_job=0

_title_set() {
  local root=$PWD dir=
  while [[ $root != / && ! -e $root/.git ]]; do root=${root:h}; done
  if [[ $root == / ]]; then
    dir=${(%):-%1~}
  elif [[ $PWD != $root ]]; then
    dir=${PWD#$root/}
  fi
  print -rn -- $'\e]2;'"${_title_symbols[$1]:+$_title_symbols[$1] }$1${dir:+ $dir}"$'\a'
}

_title_precmd() {
  if ((_title_job)); then
    kill $_title_job 2>/dev/null
    _title_job=0
  fi
  _title_set zsh
}

# $3 is the command with aliases expanded
_title_preexec() {
  local word program
  for word in ${(z)3}; do
    case $word in
      *=* | -* | sudo | env | command | exec | noglob | time) ;;
      fg) program=${${(z)jobtexts[${(k)jobstates[(r)*:+:*]}]}[1]:t}; break ;;
      # Functions that start these
      lg) program=lazygit; break ;;
      y) program=yazi; break ;;
      [[:alnum:]_./~]*) program=${word:t}; break ;;
    esac
  done
  [[ -n $program ]] || return
  # Wait 0.1 seconds, so that commands that end right away do not flicker
  { zselect -t 10; _title_set $program } &!
  _title_job=$!
}

add-zsh-hook precmd _title_precmd
add-zsh-hook preexec _title_preexec
