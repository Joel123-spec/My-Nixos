# flake.nix
{
  description = "My configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    lanzaboote = {
          url = "github:nix-community/lanzaboote/v1.2.0";
          inputs.nixpkgs.follows = "nixpkgs";
        };
  };

  outputs = { nixpkgs, chaotic, lanzaboote, ... }: {
    nixosConfigurations = {
      hybrid = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./configuration.nix
          chaotic.nixosModules.default
          lanzaboote.nixosModules.lanzaboote
        ];
      };
    };
  };
}
