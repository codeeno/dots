{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.sofka.homeManagerModules.default ];

  programs.sofka = {
    enable = lib.mkDefault true;
    # Prebuilt, unlike the package from the flake input
    package = pkgs.sofka;
    settings = {
      # Updates are managed through nixpkgs
      update_check = false;
    };
    skin.name = "tokyo-night";
  };
}
