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
      ]
      # Keys that zellij uses with Cmd, see custom.zellij.modifier
      ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin (
        map (key: "super+${key}=unbind") (
          [
            "["
            "]"
            "arrow_down"
            "arrow_left"
            "arrow_right"
            "arrow_up"
            "d"
            "f"
            "shift+d"
            "t"
            "w"
          ]
          ++ lib.concatMap (n: [
            (toString n)
            "digit_${toString n}"
          ]) (lib.range 1 9)
        )
      );
      theme = "TokyoNight Moon";
    };
  };
}
