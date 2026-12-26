# Ctrl e: open a terminal to the right of neovim, then hide and show it
{
  config,
  pkgs,
  ...
}:
let
  columns = "90";

  zellij-side-terminal = pkgs.writeShellApplication {
    name = "zellij-side-terminal";
    runtimeInputs = [
      config.programs.zellij.package
      pkgs.jq
    ];
    text = ''
      tab=$(zellij action current-tab-info --json | jq '.tab_id')
      # The tab's panes from left to right
      panes=$(zellij action list-panes --json | jq --argjson tab "$tab" '
        map(select(.tab_id == $tab and (.is_plugin or .is_floating or .is_suppressed | not)))
        | sort_by(.pane_x, .pane_y)')

      if jq --exit-status 'length == 1' <<<"$panes" >/dev/null; then
        cwd=$(jq --raw-output '.[0].pane_cwd // empty' <<<"$panes")
        pane=$(zellij action new-pane --direction right --cwd "''${cwd:-$PWD}")
        # It gets half of the width, each resize takes 5% of the tab
        steps=$(jq '.[0].pane_columns | (. / 2 - ${columns}) / (. * 0.05) | round' <<<"$panes")
        for ((i = 0; i < steps; i++)); do
          zellij action resize --pane-id "$pane" decrease left
        done
      elif jq --exit-status 'any(.is_fullscreen)' <<<"$panes" >/dev/null; then
        # Focusing another pane ends the fullscreen
        zellij action focus-pane-id "$(jq 'map(select(.is_fullscreen | not)) | last.id' <<<"$panes")"
      else
        zellij action toggle-fullscreen --pane-id "$(jq 'first.id' <<<"$panes")"
      fi
    '';
  };
in
{
  home.packages = [ zellij-side-terminal ];
}
