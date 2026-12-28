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

  # macOS-style Option key on right Alt, e.g. Alt+U then u for ü. Win stays Meta, except that
  # Win+U and Win+S also type the Option characters (¨ and ß).
  xdg.configFile = {
    # Forced, as Home Manager won't replace a file written by the KDE settings
    "kxkbrc" = {
      force = true;
      text = ''
        [Layout]
        LayoutList=us
        Options=custom:win_option
        ResetOldOptions=true
        Use=true
        VariantList=mac
      '';
    };
    "xkb/rules/evdev".text = ''
      ! option = symbols
        custom:win_option = +custom(win_option)

      ! option = types
        custom:win_option = +custom(win_option)

      ! include %S/evdev
    '';
    "xkb/symbols/custom".text = ''
      partial alphanumeric_keys
      xkb_symbols "win_option" {
        key <AD07> { type[Group1] = "WIN_OPTION" };
        key <AC02> { type[Group1] = "WIN_OPTION" };
      };
    '';
    "xkb/types/custom".text = ''
      partial xkb_types "win_option" {
        virtual_modifiers LevelThree, Super;

        type "WIN_OPTION" {
          modifiers = Shift+LevelThree+Super;
          map[Shift] = 2;
          map[LevelThree] = 3;
          map[Shift+LevelThree] = 4;
          map[Super] = 3;
          map[Shift+Super] = 2;
          preserve[Shift+Super] = Shift+Super;
          level_name[1] = "Base";
          level_name[2] = "Shift";
          level_name[3] = "Option";
          level_name[4] = "Shift Option";
        };
      };
    '';
  };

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
