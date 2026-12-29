# Alt o: go to the session's agent tab from anywhere, and back to where you were
{
  config,
  pkgs,
  ...
}:
let
  agent = "opencode";

  zellij-agent = pkgs.writeShellApplication {
    name = "zellij-agent";
    runtimeInputs = [
      config.programs.zellij.package
      pkgs.coreutils
      pkgs.jq
    ];
    text = ''
      # Remembers the tab to go back to
      origin="''${XDG_RUNTIME_DIR:-/tmp}/zellij-agent-$ZELLIJ_SESSION_NAME"

      tabs=$(zellij action list-tabs --json)
      # Not the active tab from the list, every attached terminal has its own
      current=$(zellij action current-tab-info --json | jq '.tab_id')
      # Looked up by command, as the tab has no name of its own
      agent=$(zellij action list-panes --json | jq 'first(.[] | select(.terminal_command // "" | test("(^|/)${agent}( |$)"))).tab_id')

      if [[ $current == "$agent" ]]; then
        previous=$(cat "$origin" 2>/dev/null || true)
        # It may be closed by now, which go-to-tab-by-id does not report as an error
        if jq --exit-status --arg id "$previous" 'any(.[]; "\(.tab_id)" == $id)' <<<"$tabs" >/dev/null; then
          zellij action go-to-tab-by-id "$previous"
        else
          zellij action go-to-previous-tab
        fi
        exit
      fi

      echo "$current" >"$origin"
      if [[ -n $agent ]]; then
        zellij action go-to-tab-by-id "$agent"
      else
        zellij action new-tab --close-on-exit --cwd "$PWD" -- ${agent}
      fi
    '';
  };
in
{
  home.packages = [ zellij-agent ];
}
