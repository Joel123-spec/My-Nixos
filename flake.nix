# flake.nix
{
  description = "My configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
  };

  outputs = { nixpkgs, chaotic, ... }: {
    nixosConfigurations = {
      hybrid = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
		{
		#nixpkgs.config.problems.handlers.cups.broken = "warn";
		}
          ./configuration.nix
          /etc/nixos/hardware-configuration.nix
          chaotic.nixosModules.default
        ];
      };
    };
  };
}
