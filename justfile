hostname := if os() == "macos" { "macbook" } else { shell('hostname') }
user := shell('whoami')

switch-darwin:
    sudo darwin-rebuild switch --flake .#{{user}}@{{hostname}}
switch-darwin-dry-run:
    sudo darwin-rebuild switch --flake .#{{user}}@{{hostname}} --dry-run

switch-hm: switch-pacman
    home-manager switch --flake .#{{user}}@{{hostname}} --print-build-logs
switch-hm-dry-run:
    home-manager switch --flake .#{{user}}@{{hostname}} --dry-run

# Install missing packages from the host's pacman.txt, if it has one. Never removes any.
switch-pacman:
    #!/usr/bin/env bash
    set -euo pipefail
    list="hosts/{{hostname}}/pacman.txt"
    [[ -e $list ]] || exit 0
    mapfile -t packages < <(sed 's/#.*//' "$list" | xargs -n1)
    mapfile -t missing < <(pacman -T "${packages[@]}" || true)
    (( ${#missing[@]} > 0 )) || exit 0
    sudo pacman -S --needed "${missing[@]}"

update:
    nix flake update

# Remove unreachable paths, keep generations
gc:
    nix store gc --verbose

# Hard-link duplicate files to save space
optimise:
    nix store optimise --verbose
