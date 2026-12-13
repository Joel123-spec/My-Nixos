# flake.nix
{
  description = "My configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, chaotic, home-manager, ... }: {
    nixosConfigurations = {
      hybrid = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
		{
		nixpkgs.config.problems.handlers.cups.broken = "warn";
		}
          ./configuration.nix
          chaotic.nixosModules.default
          home-manager.nixosModules.home-manager
        ];
      };
    };
  };
}
