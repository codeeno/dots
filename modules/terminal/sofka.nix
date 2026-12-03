{ inputs, lib, ... }:
{
  imports = [ inputs.sofka.homeManagerModules.default ];

  programs.sofka = {
    enable = lib.mkDefault true;
    settings = {
      # Updates are managed through the flake input
      update_check = false;
    };
    skin.name = "tokyo-night";
  };
}
