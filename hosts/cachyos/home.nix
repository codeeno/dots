{
  inputs,
  pkgs,
  user,
  ...
}:
{
  imports = [
    inputs.nix-flatpak.homeManagerModules.nix-flatpak
    ../../modules/programs/ghostty.nix
    ../../modules/programs/kitty.nix
    ../../modules/terminal
    ../../modules/terminal/claude-code.nix
    ../../modules/terminal/llm.nix
    ../../modules/terminal/zellij
  ];

  fonts.fontconfig.enable = true;

  home = {
    username = user;
    homeDirectory = "/home/${user}";
    stateVersion = "26.05";

    packages = with pkgs; [
      nerd-fonts.caskaydia-cove
      nmap
      talosctl
      traceroute
      wl-clipboard
      zstd
    ];
  };

  # Makes Nix-installed apps and man pages visible to the CachyOS desktop session.
  targets.genericLinux.enable = true;

  # GPU drivers are left to the distro. GUI apps come from pacman too (see pacman.txt), as
  # Nix-built ones can't find those drivers.
  targets.genericLinux.gpu.enable = false;

  programs = {
    # Let Home Manager install and manage itself.
    home-manager.enable = true;

    # Installed via pacman, only configured here
    ghostty = {
      package = null;
      systemd.enable = false; # needs a package, pacman's ghostty ships its own unit
    };
    kitty.package = null;
    opencode.package = null;

    zsh.shellAliases = {
      pbcopy = "wl-copy";
      pbpaste = "wl-paste";
    };
  };

  services = {
    # Flatpak itself is installed via pacman, apps are user installs from Flathub
    flatpak = {
      enable = true;
      packages = [
        "com.bambulab.BambuStudio"
        "com.orcaslicer.OrcaSlicer"
      ];
      update.auto.enable = true; # weekly
    };

    ssh-agent.enable = true;
  };
}
