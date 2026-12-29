{ lib, ... }:
{
  programs.claude-code = {
    enable = lib.mkDefault true;
    # Claude Desktop and /config write to settings.json, so it cannot be a store symlink
    mutableSettings = lib.mkDefault true;
    settings = {
      theme = "dark";

      permissions = {
        allow = [
          # Web
          "WebFetch"
          "WebSearch"

          # Read
          "Read"
        ];
      };
    };
  };

  programs.zsh.shellAliases = {
    cc = "claude";
  };
}
