{ lib, ... }:
{
  programs.worktrunk = {
    enable = lib.mkDefault true;
    claudeCodeIntegration.enable = true;
  };
}
