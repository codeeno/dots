# Titles panes after the program running in zsh, and the path when not in the project
# root, eg. "<nvim symbol> nvim modules/terminal". The bar shows the title of the
# focused pane for each tab, see plugins/zjstatus.nix
{ lib, ... }:
let
  # Programs that are not listed show up with their name
  symbols = {
    btop = "󰍛";
    claude = "";
    docker = "";
    git = "";
    go = "";
    htop = "󰍛";
    k9s = "󱃾";
    kubecolor = "󱃾"; # the k alias
    kubectl = "󱃾";
    lazydocker = "";
    lazygit = "";
    nix = "";
    node = "󰎙";
    nvim = "";
    opencode = "󰚩";
    psql = "";
    python = "";
    python3 = "";
    ssh = "󰣀";
    terragrunt = "󱁢";
    tofu = "󱁢";
    vim = "";
    yazi = "󰉋";
    zsh = "";
  };
in
{
  # Last, as it changes what the integrations of kitty and ghostty do
  programs.zsh.initContent = lib.mkAfter ''
    if [[ -n $ZELLIJ ]]; then
      typeset -gA _title_symbols=(
    ${lib.concatLines (lib.mapAttrsToList (program: symbol: "    ${program} ${symbol}") symbols)}  )
      source ${./pane-titles.zsh}
    fi
  '';
}
