{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.zsh = {
    enable = lib.mkDefault true;
    dotDir = "${config.xdg.configHome}/zsh";

    enableCompletion = true;
    # -C skips checking all completion files on every start. Instead, rebuild the cache
    # when a completion directory changed, eg. by pacman. Changes in the Nix store have
    # no usable timestamps, see zcompdump below for these
    completionInit = ''
      autoload -U compinit
      () {
        local dump="$ZDOTDIR/.zcompdump" dir
        for dir in $fpath; do
          if [[ $dir -nt $dump ]]; then
            rm -f "$dump"
            break
          fi
        done
        compinit -C -d "$dump"
      }
    '';
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 50000;
      save = 50000;
      path = "${config.xdg.dataHome}/zsh/history";
      extended = true;
      ignoreDups = true;
      ignoreAllDups = false;
      share = false;
      append = true;
    };

    plugins = [
      {
        name = "vi-mode";
        src = pkgs.zsh-vi-mode;
        file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
      }
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }

    ];

    initContent = ''
      # Required for so that the fzf CTRL+R keybind still works despite zvm-vi-mode having overridden it
      # See: https://github.com/jeffreytse/zsh-vi-mode/issues/242
      function zvm_after_init() {
        zvm_bindkey viins '^R' fzf-history-widget
        zvm_bindkey vicmd '^R' fzf-history-widget
      }

      # AWS CLI autocomplete
      autoload bashcompinit && bashcompinit
      complete -C 'aws_completer' aws

      # Source custom functions
      source ${./functions/git.zsh}
      source ${./functions/aws.zsh}
      source ${./functions/fzf.zsh}
    '';

    shellAliases = {
      zs = "source $ZDOTDIR/.zshrc && echo 'Sourced!'";
    };
  };

  # Rebuild the completion cache after a switch, as compinit -C never does
  home.activation.zcompdump = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run rm -f "${config.programs.zsh.dotDir}/.zcompdump"
  '';

  programs.zoxide.enable = true;
}
