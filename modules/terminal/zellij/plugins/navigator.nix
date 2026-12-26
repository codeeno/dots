# Forwards Ctrl hjkl to vim when focused, otherwise moves between zellij panes
{ pkgs, ... }:
{
  src = pkgs.zellijPlugins.vim-zellij-navigator;
  settings.move_mod = "ctrl";
}
