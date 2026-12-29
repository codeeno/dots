{
  pkgs,
  lib,
  ...
}:
let
  commonSettings = {
    cpu = 4;
    disk = 80;
    memory = 12;
    forwardAgent = true;
    runtime = "docker";
    dnsHosts = {
      "host.docker.internal" = "host.lima.internal";
    };
    vmType = if pkgs.stdenv.hostPlatform.isDarwin then "vz" else "qemu";
    rosetta = if pkgs.stdenv.hostPlatform.isDarwin then true else false;
  };
in
{
  services.colima = {
    enable = lib.mkDefault true;
    # krunkit pulls in gfxstream, which fails to build on darwin. Only needed for vmType "krunkit".
    # TODO: Remove once https://github.com/NixOS/nixpkgs/pull/607718 is in nixos-unstable
    package = lib.mkDefault (pkgs.colima.override { krunkit = null; });
    profiles = {
      docker = {
        isActive = true;
        settings = commonSettings;
      };
      k8s = {
        settings = commonSettings // {
          cpu = 8;
          runtime = "containerd";
          kubernetes = {
            enabled = true;
            version = "v1.33.3+k3s1";
            k3sArgs = [ "--disable=traefik" ];
          };
        };
      };
    };
  };

  programs.zsh.sessionVariables = {
    /*
      Colima likes to overwrite the config file when activating a profile using 'colima start <profile>'.
      This interferes with the symlinked files from Nix, therefore we disable the overwrite using this environment variable.
    */
    COLIMA_SAVE_CONFIG = 0;
  };

  home.packages = with pkgs; [
    docker
  ];
}
