# Ctrl Tab: switch between running sessions like Alt Tab, the last used one first
{
  config,
  pkgs,
  ...
}:
let
  zellij-sessions = pkgs.writeShellApplication {
    name = "zellij-sessions";
    runtimeInputs = [
      config.programs.zellij.package
      config.programs.fzf.package
      pkgs.coreutils
      pkgs.jq
    ];
    text = ''
      # The name and the last lines of each tab. Asks for the panes one by one, as
      # a session has no active tab while no terminal is attached to it
      if [[ ''${1:-} == --preview ]]; then
        shopt -s extglob
        zj() { timeout 2 zellij --session "$1" action "''${@:2}" </dev/null 2>/dev/null; }
        panes=$(
          zj "$2" list-panes --json | jq -r '
            map(select(.is_focused and (.is_plugin or .is_floating | not)))
            | unique_by(.tab_position)[] | "\(.id) \(.tab_name)"
          '
        )
        mapfile -t panes <<<"$panes"
        height=$((FZF_PREVIEW_LINES / ''${#panes[@]} - 2))
        for pane in "''${panes[@]}"; do
          printf '\e[1;34m%s\e[m\n' "''${pane#* }"
          mapfile -t lines < <(zj "$2" dump-screen --ansi --pane-id "''${pane%% *}")
          end=''${#lines[@]}
          # Skip the empty rows below the output
          while ((end > 0)) && [[ ! ''${lines[end - 1]//$'\e['*([0-9;:])m/} =~ [^[:space:]] ]]; do
            end=$((end - 1))
          done
          start=$((end > height ? end - height : 0))
          printf '%s\e[m\n' "''${lines[@]:start:end-start}" ""
        done
        exit
      fi

      # Session names, the last used one first
      history="''${XDG_STATE_HOME:-$HOME/.local/state}/zellij-sessions"
      # Process and pane of the open picker
      state="''${XDG_RUNTIME_DIR:-/tmp}/zellij-sessions-$ZELLIJ_SESSION_NAME"

      # Run by the keybinds in the background: opens the picker, or moves its
      # selection when it is open already
      if [[ ''${1:-} == --next || ''${1:-} == --previous ]]; then
        # Creating the file fails if it exists, so that only one picker opens
        if ! (set -o noclobber && echo >"$state") 2>/dev/null; then
          pid="" pane=""
          for _ in {1..25}; do
            read -r pid pane 2>/dev/null <"$state" || true
            if [[ -n $pane ]]; then break; fi
            sleep 0.02 # still starting
          done
          if [[ -n $pane ]] && kill -0 "$pid" 2>/dev/null; then
            if [[ $1 == --next ]]; then keys=(9); else keys=(27 91 90); fi # Tab, Shift Tab
            zellij action write --pane-id "$pane" "''${keys[@]}"
            # In case it was left open in another tab
            zellij action focus-pane-id "$pane"
            exit
          fi
          echo >"$state"
        fi
        zellij action new-pane --floating --close-on-exit --name sessions \
          --x 15% --y 20% --width 70% --height 60% -- "$0" "--pick''${1#-}" >/dev/null
        exit
      fi

      if [[ ''${1:-} == --pick* ]]; then
        echo "$$ $ZELLIJ_PANE_ID" >"$state"
        trap 'rm -f "$state"' EXIT
        trap 'exit 0' TERM HUP
      fi

      current=$ZELLIJ_SESSION_NAME
      running=()
      while IFS= read -r line; do
        name=''${line%% \[Created *}
        if [[ $line == *"(EXITED"* ]]; then continue; fi
        if [[ $line == *"(current)"* ]]; then current=$name; else running+=("$name"); fi
      done < <(zellij list-sessions --no-formatting)

      contains() {
        local name wanted=$1
        shift
        for name in "$@"; do
          if [[ $name == "$wanted" ]]; then return 0; fi
        done
        return 1
      }

      sessions=("$current")
      if [[ -f $history ]]; then
        while IFS= read -r name; do
          if contains "$name" "''${running[@]}" && ! contains "$name" "''${sessions[@]}"; then
            sessions+=("$name")
          fi
        done <"$history"
      fi
      for name in "''${running[@]}"; do
        if ! contains "$name" "''${sessions[@]}"; then sessions+=("$name"); fi
      done

      # Every switch goes through here or --remember, so the order stays right
      mkdir -p "''${history%/*}"
      printf '%s\n' "''${sessions[@]}" >"$history.$$"
      mv "$history.$$" "$history"
      if [[ ''${1:-} == --remember ]]; then exit; fi

      # The session used before this one, or the last one when going backwards
      if [[ ''${1:-} == --pick-previous ]]; then start=last; else start='pos(2)'; fi

      # An Enter pressed before fzf is ready arrives as ctrl-j
      choice=$(
        printf '%s\n' "''${sessions[@]}" | fzf \
          --sync --no-sort --cycle --layout=reverse --info=hidden \
          --prompt=' ' --pointer='▌' \
          --preview="$0 --preview {}" \
          --preview-window='right,70%,border-left,nowrap' \
          --bind="start:$start" \
          --bind='tab:down,btab:up,ctrl-j:accept'
      ) || exit 0

      if [[ $choice != "$current" ]]; then zellij action switch-session -- "$choice"; fi
    '';
  };
in
{
  home.packages = [ zellij-sessions ];
}
