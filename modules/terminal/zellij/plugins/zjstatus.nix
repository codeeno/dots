# Status bar, placed by layouts/default.kdl. Style taken from
# https://github.com/dj95/zjstatus/discussions/44#discussioncomment-16464273
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (import ../colors.nix)
    background
    dark
    selection
    grey
    text
    blue
    cyan
    green
    magenta
    orange
    red
    yellow
    ;

  colored = color: content: "#[bg=${background},fg=${color}]${content}";
  filled = color: content: "#[bg=${color},fg=${dark},bold]${content}";
  separator = colored grey " │ ";
  # Number on a colored block, followed by the name
  tab =
    {
      number,
      block,
      name,
      body,
    }:
    content: "#[bg=${block},fg=${number},bold] {index} #[bg=${body},fg=${name}] ${content} ";
  inactive = tab {
    number = text;
    block = selection;
    name = text;
    body = background;
  };
  active = tab {
    number = dark;
    block = orange;
    name = "#ffffff,bold";
    body = grey;
  };

  modes = {
    normal = green;
    locked = red;
    pane = blue;
    tab = blue;
    scroll = magenta;
    enter_search = magenta;
    search = magenta;
    tmux = magenta;
    resize = yellow;
    move = yellow;
    rename_tab = yellow;
    rename_pane = yellow;
    session = cyan;
    prompt = cyan;
  };
  modeName = mode: lib.toUpper (lib.replaceStrings [ "_" ] [ " " ] mode);

  # Titles are set by scripts/pane-titles.nix. Not in the docs of zjstatus
  tabContent = "{focused_pane_title}{floating_indicator}{fullscreen_indicator}{sync_indicator}";

  # What needs attention in all sessions and how many are running, eg.
  # "● 2 need you · 4 running". Built into zellij's own bars, but not available
  # in zjstatus.
  # zjstatus can start this on every redraw, and asking the sessions causes redraws.
  # To not end up in a loop, only one bar at a time asks, the others use its result
  attention = pkgs.writeShellApplication {
    name = "zellij-attention";
    runtimeInputs = [
      config.programs.zellij.package
      pkgs.coreutils
      pkgs.gnused
      pkgs.jq
      pkgs.util-linux
    ];
    text = ''
      cache="''${XDG_RUNTIME_DIR:-/tmp}/zellij-attention-$UID"

      ask_sessions() {
        zellij list-sessions --no-formatting 2>/dev/null |
          sed -n '/(EXITED/d; s/ \[Created .*//p' |
          while IFS= read -r session; do
            timeout 2 zellij --session "$session" action list-tabs --json </dev/null 2>/dev/null || true
          done |
          jq --slurp --raw-output '
            length as $sessions | (add // []) | map(.attention.counts) |
          def show($key; $color; $label):
            (map(.[$key]) | add // 0) | select(. > 0) | "#[bg=${background},fg=\($color)]\(. as $n | $label | sub("N"; "\($n)"))";
          # Only the most important state, followed by the number of sessions
          first(
            show("needs_you"; "${orange}"; "● N need you"),
            show("failed"; "${red}"; "✗ N failed"),
            show("done"; "${green}"; "✓ N done"),
            show("working"; "${blue}"; "◐ N working"),
            ""
          ) |
          (if . == "" then . else . + "${colored grey " · "}" end) + "${colored text ""}\($sessions) running${separator}"
        '
      }

      exec 9>"$cache.lock"
      modified=$(stat --format %Y "$cache" 2>/dev/null || echo 0)
      if (($(date +%s) - modified >= 10)) && flock --nonblock 9; then
        ask_sessions >"$cache.new" 9>&- || true
        mv "$cache.new" "$cache"
      fi
      cat "$cache" 2>/dev/null || true
    '';
  };

  settings = {
    format_left = "${colored text " "}{mode}${separator}${colored red " {session}"}";
    format_center = "{tabs}";
    format_right = "{command_attention}${colored magenta " {command_host}"}${separator}${colored blue "{datetime}"}${colored text " "}";
    format_space = colored text "";
    # Tabs stay visible when there is not enough space
    format_hide_on_overlength = "true";
    format_precedence = "clr";

    # Line below the bar, needs a pane size of 2
    border_enabled = "true";
    border_char = "─";
    border_format = "#[fg=${grey}]{char}";
    border_position = "bottom";

    tab_normal = inactive tabContent;
    tab_active = active tabContent;
    tab_rename = filled yellow " {index} {name} ";
    tab_separator = colored text " ";
    tab_floating_indicator = " 󰹙";
    tab_fullscreen_indicator = " 󰊓";
    tab_sync_indicator = " ";

    # Commands by name, as sessions save these settings and store paths get garbage collected
    command_attention_command = "zellij-attention";
    command_attention_format = "{stdout}";
    command_attention_interval = "5";
    command_attention_rendermode = "dynamic";
    command_attention_hideonemptystdout = "true";
    # Open the inbox, the way zellij's own bars do
    command_attention_clickaction = "zellij action launch-or-focus-plugin --floating --move-to-focused-tab --configuration role=manager_focused session-manager";

    command_host_command = "uname -n";
    command_host_format = "{stdout}";
    command_host_interval = "0"; # only run once
    command_host_rendermode = "static";

    datetime = "{format}";
    datetime_format = "󰃭 %d.%m 󰅐 %H:%M";
    datetime_timezone = "Europe/Berlin";
  }
  // lib.mapAttrs' (
    mode: color: lib.nameValuePair "mode_${mode}" (colored color (modeName mode))
  ) modes;
in
{
  # Every tab runs its own bar, which without this patch handles updates of all sessions.
  # Remove once released: https://github.com/dj95/zjstatus/pull/322
  src = pkgs.zellijPlugins.zjstatus.overrideAttrs (wrapped: {
    src = wrapped.src.overrideAttrs (previous: {
      patches = (previous.patches or [ ]) ++ [
        (pkgs.fetchpatch {
          url = "https://github.com/dj95/zjstatus/commit/4830b36fbcb0384a3f733bbba00fa1895bc4b37f.patch";
          hash = "sha256-k7zac621jb9CoOA1BWbGbYeN+Xiv1TnjgzlIasKRQNI=";
        })
      ];
    });
  });
  inherit settings;
  packages = [ attention ];
}
