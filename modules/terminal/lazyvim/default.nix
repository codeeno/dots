{
  inputs,
  lib,
  pkgs,
  ...
}:

{
  imports = [ inputs.lazyvim.homeManagerModules.default ];

  programs.lazyvim = {
    enable = lib.mkDefault true;
    configFiles = ./lua;
    pluginSource = "nixpkgs";

    treesitterParsers = with pkgs.vimPlugins.nvim-treesitter-parsers; [
      kdl
      fish
    ];

    extras = {
      lang = {
        docker.enable = true;
        git.enable = true;
        go.enable = true;
        helm.enable = true;
        json.enable = true;
        markdown.enable = true;
        nix.enable = true;
        python.enable = true;
        rust.enable = true;
        scala.enable = true;
        tailwind.enable = true;
        terraform.enable = true;
        toml.enable = true;
        typescript.enable = true;
        yaml.enable = true;
      };

      coding = {
        yanky.enable = true;
        luasnip.enable = true;
      };

      formatting = {
        prettier.enable = true;
      };

      linting = {
        eslint.enable = true;
      };

      editor = {
        inc-rename.enable = true;
        mini-diff.enable = true;
      };

      ai = {
        copilot.enable = false;
        sidekick.enable = true;
      };

      test = {
        core.enable = true;
      };

      util = {
        dot.enable = true;
      };
    };

    extraPackages = with pkgs; [
      # Treesitter
      tree-sitter

      # Formatters
      gofumpt # Go
      kdlfmt # KDL
      nixfmt # Nix
      prettier
      prettierd # JS/TS/CSS/HTML/JSON/Markdown
      shfmt # Shell
      stylua # Lua

      # Linters
      markdownlint-cli2 # Markdown
      ruff # Python (linter + formatter)
      statix # Nix

      # Language servers
      bash-language-server
      docker-compose-language-service
      dockerfile-language-server
      gopls # Go
      helm-ls
      lua-language-server
      marksman # Markdown
      nil
      nixd
      pyright # Python
      tailwindcss-language-server
      taplo # TOML
      terraform-ls
      tofu-ls
      tflint
      vscode-langservers-extracted
      vtsls # TypeScript/JavaScript
      yaml-language-server

      # Build tools / misc
      fish # includes fish_indent formatter
      gotools # includes goimports
      lsof # Required by sidekick.nvim
      luarocks # Lua package manager
      packer # HashiCorp Packer (packer_fmt)
    ];
  };

  home.shellAliases = {
    vim = "nvim";
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    FCEDIT = "nvim";
    VISUAL = "nvim";
  };
}
