{ user, ... }:
{
  system.primaryUser = user;

  # Written to /etc/nix/nix.custom.conf
  determinateNix.customSettings = {
    extra-substituters = [ "https://nkl-sofka.cachix.org" ];
    extra-trusted-public-keys = [
      "nkl-sofka.cachix.org-1:hLg9frFNJynrxe7SSBb/p6pbawlpZmG10bw+wLsTufw="
    ];
  };

  nix-homebrew = {
    enable = true;
    enableRosetta = false;
    user = user;
    autoMigrate = true;
  };

  # Enable touch ID for sudo
  security.pam.services.sudo_local.reattach = true;
  security.pam.services.sudo_local.touchIdAuth = true;

  # home-manager's zshrc runs compinit/bashcompinit; running them here too
  # (with a different fpath) invalidates .zcompdump on every shell start
  programs.zsh = {
    enableGlobalCompInit = false;
    enableBashCompletion = false;
    promptInit = ""; # `prompt suse` is overridden by starship anyway
  };

  environment.etc."resolver/home".text = ''
    nameserver 10.0.1.50
  '';

  environment.etc."resolver/kleboth.de".text = ''
    nameserver 10.0.1.50
  '';

  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "uninstall"; # Uninstall packages not listed below
    };

    taps = [
      "aws/tap"
    ];

    brews = [
      "chdig"
      "duckdb"
      "llmfit"
      "openssl"
    ];

    casks = [
      {
        name = "firefox";
        args.appdir = "~/Applications";
      }
      "aws/tap/ec2-spot-interrupter"
      "bitwarden"
      "claude"
      "cursor"
      "datagrip"
      "drawio"
      "firefox@developer-edition"
      "notunes"
      "obsidian"
      "rectangle"
      "windows-app"
    ];
  };

  system = {
    stateVersion = 6; # Required for nix-darwin

    defaults = {
      NSGlobalDomain = {
        AppleInterfaceStyle = "Dark";
        AppleShowAllExtensions = true;
        InitialKeyRepeat = 10;
        KeyRepeat = 1;
        "com.apple.swipescrolldirection" = false;
        "com.apple.mouse.tapBehavior" = 1;
      };

      # Turn off pointer acceleration when using a mouse
      ".GlobalPreferences"."com.apple.mouse.scaling" = 0.6875;
      CustomUserPreferences.NSGlobalDomain."com.apple.mouse.linear" = true;

      dock.persistent-apps = [
        { app = "/Users/${user}/Applications/Home Manager Apps/kitty.app"; }
        { app = "/Users/${user}/Applications/Firefox.app"; }
        { app = "/Applications/Firefox Developer Edition.app"; }
        { app = "/Applications/Obsidian.app"; }
        { app = "/Applications/Microsoft Teams.app"; }
        { app = "/Applications/Microsoft Outlook.app"; }
        { app = "/Applications/Claude.app"; }
      ];

      trackpad = {
        Clicking = true;
        TrackpadRightClick = true;
      };
    };
  };
}
