# Ctrl Tab: switch between sessions like Alt Tab, the last used one first. Also
# creates, resurrects and removes them, and opens the folders known to zoxide
{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.zellij-quickswitch.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
