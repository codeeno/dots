# Names tabs after their programs, and the path when not in the project root,
# eg. "<nvim symbol> nvim modules/terminal"
{ lib, pkgs, ... }:
let
  # Programs that are not listed show up with their name
  symbols = {
    btop = "󰍛";
    claude = "";
    docker = "";
    git = "";
    go = "";
    htop = "󰍛";
    k9s = "󱃾";
    kubectl = "󱃾";
    lazydocker = "";
    lazygit = "";
    nix = "";
    node = "󰎙";
    nvim = "";
    opencode = "󰚩";
    psql = "";
    python = "";
    python3 = "";
    ssh = "󰣀";
    terragrunt = "󱁢";
    tofu = "󱁢";
    vim = "";
    yazi = "󰉋";
    zsh = "";
  };
  label = program: "${symbols.${program}} ${program}";
in
{
  # For the layouts, so that their tabs start with their final name
  inherit label;
  # Not packaged in nixpkgs
  src = pkgs.fetchurl {
    url = "https://github.com/YesYouKenSpace/zellij-smart-tabs/releases/download/v0.2.4/zellij-smart-tabs.wasm";
    hash = "sha256-CUSSxJWAZLejW4uGwoVpudHCRD1gqHLanyamHmjF3y0=";
  };
  settings = {
    format = lib.concatStrings [
      # Each program once, and shells only when nothing else is running, so that
      # a side terminal does not rename the tab
      "{% set all = pane | map(attribute='program') | select | unique | list %}"
      "{% set programs = all | reject('equalto', '${label "zsh"}') | list or all %}"
      # The git root is not known yet when a tab opens, and for all tabs when switching
      # to a session. An empty name keeps the current one, so wait for it in projects
      "{% set in_repo = git_root and cwd is startingwith(git_root) %}"
      "{% if in_repo or not cwd is startingwith('~/Projects/') %}"
      "{{ programs | join(' ') }}"
      # The path within the project, or the directory when outside of one
      "{% if not in_repo %} {{ short_dir }}"
      "{% elif cwd != git_root %} {{ cwd | replace(git_root ~ '/', '') }}{% endif %}"
      "{% endif %}"
    ];
    sub.program = lib.mapAttrs (program: _: label program) symbols;
    debounce = "0.02"; # seconds, the default of 0.2 visibly renames new tabs
  };
}
