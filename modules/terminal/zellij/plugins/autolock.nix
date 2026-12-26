# Locks zellij while neovim is focused, unlocks it everywhere else
{ pkgs, ... }:
{
  src = pkgs.zellijPlugins.autolock;
  settings.lock_regex = "^(nvim|vim|vi)$|^git (commit|merge|rebase)";
}
