{
  description = "Home Manager configuration of eeno";

  inputs = {
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    determinate = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    };
    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
    };
    nix-flatpak = {
      url = "github:gmodena/nix-flatpak/?ref=v0.8.0";
    };
    lazyvim = {
      url = "github:pfassina/lazyvim-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sofka = {
      url = "github:nklmilojevic/sofka";
    };
    zellij-quickswitch = {
      url = "github:codeeno/zellij-quickswitch/v0.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      darwin,
      ...
    }@inputs:
    {
      darwinConfigurations = {
        "d434547@macbook" = darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = {
            user = "d434547";
          };
          modules = [
            ./hosts/macbook/configuration.nix
            inputs.determinate.darwinModules.default
            inputs.nix-homebrew.darwinModules.nix-homebrew
            {
              nixpkgs.config.allowUnfree = true;
              determinateNix.enable = true; # Let determinate handle Nix instead of nix-darwin
            }
          ];
        };
      };

      homeConfigurations = {
        "d434547@macbook" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.aarch64-darwin;
          extraSpecialArgs = {
            inherit inputs;
            user = "d434547";
          };
          modules = [
            {
              nixpkgs.config.allowUnfree = true;
            }
            ./hosts/macbook/home.nix
          ];
        };

        "eeno@chihiro" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = {
            inherit inputs;
            user = "eeno";
          };
          modules = [
            {
              nixpkgs.config.allowUnfree = true;
              nixpkgs.config.nvidia.acceptLicense = true;
            }
            ./hosts/chihiro/home.nix
          ];
        };
        "eeno@arch-wsl" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = {
            inherit inputs;
            user = "eeno";
          };
          modules = [
            {
              nixpkgs.config.allowUnfree = true;
              nixpkgs.config.nvidia.acceptLicense = true;
            }
            ./hosts/arch-wsl/home.nix
          ];
        };

        "sebastian@cachyos" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = {
            inherit inputs;
            user = "sebastian";
          };
          modules = [
            {
              nixpkgs.config.allowUnfree = true;
            }
            ./hosts/cachyos/home.nix
          ];
        };

      };
    };
}
