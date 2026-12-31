# AGENTS.md

This file provides guidance for AI coding agents operating in this repository.

## Project Overview

Personal dotfiles repository using **Nix Flakes** and **Home Manager** to declaratively manage
the user environment across multiple hosts (Linux and macOS via nix-darwin). The primary language
is **Nix**, with **Lua** (Neovim/LazyVim), **Zsh** (shell functions), **KDL** (Zellij),
**YAML** (themes/skins), and **TOML** (stylua config).

There are no traditional build/test/lint pipelines or CI/CD. The "build" is `home-manager switch`.

## Commands

```bash
# Apply Home Manager configuration (primary build/validate command)
just switch-hm              # or: home-manager switch --flake .#<user>@<hostname> --print-build-logs
just switch-hm-dry-run      # dry run: validates Nix evaluation without applying

# Install missing packages from hosts/<hostname>/pacman.txt (also run by switch-hm)
just switch-pacman

# Apply nix-darwin system configuration (macOS only)
just switch-darwin

# Nix static analysis
statix check .

# Update flake inputs
nix flake update                           # all inputs
nix flake update <input-name>              # single input

# Nix store maintenance
just gc        # garbage collect unreachable paths
just optimise  # hard-link duplicate files
```

The `justfile` auto-detects hostname and user. There are **no tests** — validate with
`just switch-hm-dry-run` to check that Nix evaluation succeeds.

## Repository Structure

```
flake.nix                              # Entry point: inputs, outputs, homeConfigurations
justfile                               # Task runner (just)
hosts/
  chihiro/home.nix                     # Linux desktop (x86_64-linux)
  macbook/home.nix                     # macOS work laptop (aarch64-darwin)
  macbook/configuration.nix            # nix-darwin system config
  cachyos/home.nix                     # CachyOS desktop (x86_64-linux)
  cachyos/pacman.txt                   # Packages installed via pacman (Docker, GUI apps)
  <hostname>/scripts/                  # Scripts for one host only (chihiro, macbook)
  arch-wsl/home.nix                    # WSL (x86_64-linux, minimal)
modules/
  terminal/default.nix                 # Hub: packages, aliases, env vars, imports sub-modules
  terminal/<tool>.nix                  # Individual tool modules (git, fzf, tmux, starship, etc.)
  terminal/<tool>/default.nix          # Tool modules with extra files (eza, k9s, lazyvim, zsh, zellij)
  terminal/lazyvim/lua/                # Neovim config: config/ and plugins/ (Lua)
  terminal/zellij/                     # Zellij: config.kdl, colors, theme and layouts
  terminal/zellij/plugins/             # One file per plugin: its wasm file and settings
  terminal/zellij/scripts/             # Scripts run by keybinds and shell hooks
  terminal/zsh/functions/              # Shell functions: git.zsh, aws.zsh, fzf.zsh
  programs/                            # GUI programs (kitty, ghostty, opencode-desktop, zed)
  services/                            # Background services (colima.nix)
```

Not all modules are imported by `terminal/default.nix`. Some (claude-code, granted, llm,
zellij) and everything in `programs/` and `services/` are imported individually per host in
`hosts/<hostname>/home.nix`.

## Code Style Guidelines

### Nix Files

**Formatter:** `nixfmt`. 2-space indentation.

**Module pattern:** Every module uses `lib.mkDefault true` for its enable option, making it
active when imported but overridable per-host without `mkForce`. Avoid custom options,
`mkEnableOption` and `mkIf` blocks, only `granted.nix`, `opencode-desktop.nix` and `zellij` need them:

```nix
{ lib, ... }:
{
  programs.fzf = {
    enable = lib.mkDefault true;
    # configuration...
  };
}
```

**Function arguments:** Destructured attrset on its own line(s), colon after closing brace.
Use `...` to accept extra args. Alphabetize when there are several args.
For modules needing only `lib`, use single-line: `{ lib, ... }:`

```nix
{
  config,
  lib,
  pkgs,
  ...
}:
```

**Imports:** Use relative paths — `./foo.nix` for files, `./foo` for directories (resolves to
`./foo/default.nix`). All sub-module imports are listed explicitly in the parent `default.nix`.
There is no auto-discovery.

**Package lists:** Use `with pkgs; [ ... ]`, entries alphabetically sorted, one per line:

```nix
home.packages = with pkgs; [
  bat
  fd
  jq
  ripgrep
];
```

**`lib.mkDefault`:** Use for values hosts may override (e.g., git `user.name`, `user.email`).
Omit for universal values.

**String interpolation:** Use `${...}` in `"..."` or `''...''` strings. Reference Nix store
paths for binaries: `"${pkgs.zsh}/bin/zsh"`.

**Comments:** `#` comments sparingly, for non-obvious decisions, workarounds, or TODOs.

### Lua Files (Neovim/LazyVim)

**Formatter:** stylua (2-space indent, 120 column width — see `modules/terminal/lazyvim/lua/stylua.toml`).

Follow LazyVim plugin spec conventions. Return a table from each plugin file. Use `opts` for
plugin configuration, `keys` for keymaps. One plugin (or tightly related group) per file.

### Zsh Functions

Located in `modules/terminal/zsh/functions/`, grouped by domain (git, aws, fzf). Sourced
via Nix store paths in `zsh/default.nix`. Functions use lowercase names, `local` for variables.

### YAML / KDL / TOML

2-space indentation consistently across all config formats.

## Design Patterns

- **Theme:** Tokyo Night across all tools. Catppuccin Macchiato for k9s.
- **Font:** CaskaydiaCove Nerd Font Mono throughout.
- **Keyboard-centric:** Alt-based tmux/zellij bindings, Ctrl-h/j/k/l pane navigation, vi-mode in zsh.
- **XDG compliance:** Configs in `~/.config/` where applicable.
- **Host composition:** Host files import modules they need and add host-specific overrides.

## Zellij

- **Session switcher:** `Ctrl+Tab` opens
  [zellij-quickswitch](https://github.com/codeeno/zellij-quickswitch), which has its own repository
  and is a flake input pinned to a release tag. Change it there, tag and push a release, then bump
  the tag in `flake.nix` and run `nix flake update zellij-quickswitch` here.
  To try a local copy, add
  `--override-input zellij-quickswitch path:<folder> --no-write-lock-file` to `home-manager switch`.
- **Locked mode:** autolock locks zellij while neovim or the session switcher is focused. Binds in
  the `shared` block of `config.kdl` also work while locked.
- **Modifier:** binds in `config.kdl` use `@modifier@` instead of `Alt`. It is `Alt` by default and
  `Super` (Cmd) on the macbook, set with `custom.zellij.modifier`.
- **Freed keys:** kitty and ghostty have to leave the keys to zellij that it binds, such as
  `Ctrl+Tab`. This is set in their modules.
- **New sessions** started by the switcher use the `project` layout, generated in `default.nix`.
- Running sessions may keep some old settings after a switch, so test in a new one.

## Host Details

| Host | System | Imports | Notes |
|------|--------|---------|-------|
| `chihiro` | x86_64-linux | terminal, kitty, zellij, claude-code, opencode-desktop, llm, colima | NVIDIA GPU, nerd-fonts, xsel |
| `macbook` | aarch64-darwin | terminal, kitty, ghostty, zed, zellij, claude-code, opencode-desktop, granted, llm, colima | nix-darwin, work git email |
| `cachyos` | x86_64-linux | terminal, kitty, ghostty, zellij, claude-code, llm | CachyOS (KDE Wayland), Docker and GUI apps via pacman, Flatpaks via nix-flatpak, mac-style Option key, nerd-fonts, wl-clipboard, ssh-agent |
| `arch-wsl` | x86_64-linux | terminal, zellij, claude-code, llm | Minimal, ssh-agent |

## Git Conventions

- **Commit style:** Lowercase, imperative mood, concise. No period at the end.
- Examples: `add opencode home-manager config`, `remove common subdirectory in modules`, `flake update`
- **Branch:** `main` is the default branch.
- **Remote:** `git@github.com:codeeno/dots.git`

## Key Aliases

| Alias | Expands to | Defined in |
|-------|------------|------------|
| `k` | `kubecolor` | terminal/default.nix |
| `kc` | `kubectx` | terminal/default.nix |
| `tf` | `tofu` | terminal/default.nix |
| `tg` | `terragrunt` | terminal/default.nix |
| `ll` | `eza --long --header --git --all` | eza module |
| `tree` | `eza --tree --icons` | eza module |
| `gp` | `git pull` | git module |
| `groot` | `cd $(git rev-parse --show-toplevel)` | git module |
| `ldo` | `lazydocker` | terminal/default.nix |
| `zj` | `zellij` | zellij module |
| `zs` | reload `.zshrc` | zsh module |

## MCP Servers

When you need to search library or API documentation, use `context7` tools.
