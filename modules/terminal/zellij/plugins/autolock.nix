# Locks zellij while neovim or the session switcher is focused, unlocks it everywhere else
{ pkgs, ... }:
{
  src = pkgs.zellijPlugins.autolock;
  settings.lock_regex = "^(nvim|vim|vi)$|^git (commit|merge|rebase)|zellij-quickswitch _p";
}
