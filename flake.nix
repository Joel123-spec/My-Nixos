{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    epic-eac = {
      url = "github:rorupuntou/nixos-epic-eac";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, lanzaboote, epic-eac, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        lanzaboote.nixosModules.lanzaboote
        epic-eac.nixosModules.default

        ({ lib, ... }: {
          # Daily NixOS signed with Lanzaboote
          boot.loader.systemd-boot.enable = lib.mkForce true; # set false
          boot.lanzaboote = {
            enable = false; # set true 
            pkiBundle = "/var/lib/sbctl";
          };

          # Epic Games Launcher + isolated EAC specialisation
          services.epicGamesEac = {
            enable = true;
            # Options: "amd" | "intel" | "nvidia-open" | "nvidia-proprietary"
            #        | "nvidia-hybrid-open" | "nvidia-hybrid-proprietary"
            gpu = "nvidia-hybrid-open";
            enableHyprlandPolkit = true; # set true on Hyprland / Sway
            enableDualSenseSdlFix = true;
          };
        })
      ];
    };
  };
}
