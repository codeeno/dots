{ pkgs, lib, ... }:

{
  programs.ghostty = {
    enable = lib.mkDefault true;
    package = lib.mkDefault pkgs.ghostty-bin;

    settings = {
      copy-on-select = "clipboard";
      font-family = "CaskaydiaCove Nerd Font Mono";
      # Free these up for the session switcher in zellij
      keybind = [
        "ctrl+tab=unbind"
        "ctrl+shift+tab=unbind"
      ];
      theme = "TokyoNight Moon";
    };
  };
}
