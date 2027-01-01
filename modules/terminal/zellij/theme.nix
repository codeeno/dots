# zellij's tokyo-night-storm with calmer borders and the terminal's background and selection
{ lib, pkgs, ... }:
let
  # Themes take colors as decimals, eg. "#222436" becomes "34 36 54"
  toRgb =
    hex:
    lib.concatMapStringsSep " " (start: toString (lib.fromHexString (lib.substring start 2 hex))) [
      1
      3
      5
    ];
  colors = lib.mapAttrs (_: toRgb) (import ./colors.nix);
  inherit (colors) background;
  border = colors.blue;
  borderInactive = colors.grey;
in
{
  xdg.configFile."zellij/themes/tokyo-night-custom.kdl".source =
    pkgs.runCommand "tokyo-night-custom.kdl" { }
      ''
        sed \
          -e 's/tokyo-night-storm {/tokyo-night-custom {/' \
          -e '/ text_unselected {/,/}/s/background .*/background ${background}/' \
          -e '/ text_selected {/,/}/s/background .*/background ${colors.textSelection}/' \
          -e '/ frame_selected {/,/}/s/base .*/base ${border}/' \
          -e '/ frame_selected {/i frame_unselected { base ${borderInactive}; background 0; emphasis_0 ${colors.orange}; emphasis_1 42 195 222; emphasis_2 ${colors.magenta}; emphasis_3 ${colors.magenta}; }' \
          ${pkgs.zellij-unwrapped.src}/zellij-utils/assets/themes/tokyo-night-storm.kdl > $out
        grep -q 'base ${border}' $out
        grep -q 'background ${background}' $out
        grep -q 'background ${colors.textSelection}' $out
      '';
}
