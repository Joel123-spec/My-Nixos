# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, lib, ... }:

  let
    flake = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/Joel123-spec/My-Nixos/refs/heads/main/flake.nix";
      hash = "sha256-K6yRKoMzJv21I0WvAxjwWxZQ1hoE5RL3GXhyeXxJCnk="; 
	};
      
    mutability = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/Joel123-spec/My-Nixos/refs/heads/main/mutability.nix";
      hash = "sha256-9oIVJVJOwM55CkOwGFbH0SKDIDz1BMLiiGa3S/dOAJ0="; 
    };

  in
  {
    imports = [
      ./hardware-configuration.nix
    ];
  
  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;

  # Chaotic CachyOS Kernel
  boot.kernelPackages = pkgs.linuxPackages_cachyos-lts;

  # Nvidia GSP
  boot.kernelParams = [ "nvidia.NVreg_EnableGpuFirmware=0" ];
  
  # Experimental
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # NIC
  boot.extraModulePackages = [ config.boot.kernelPackages.r8168 ];
  boot.blacklistedKernelModules = [ "r8169" ];

  networking.hostName = "hybrid"; # Define your hostname.

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  # Enable networking
  networking.networkmanager.enable = true;
  
  # Services
  services.xserver.videoDrivers = [ "amdgpu" "nvidia" ];
  services.thermald.enable = true;
  services.seatd.enable = true;
  

  # Sound via pipewire
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Nvida
  hardware.nvidia = {
    modesetting.enable = true;
    open = false;

    powerManagement = {
      enable = true;
      finegrained = true;
    };
    
    package = pkgs.nvidia_cachyos-lts;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };  
      amdgpuBusId = "PCI:5:0:0";
      nvidiaBusId = "PCI:1:0:0";
    };    
  };

  # Variables
  services.udev.extraRules = ''
    KERNEL=="card*", KERNELS=="0000:05:00.0", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/igpu"
  '';
  
  environment.sessionVariables = {
    WLR_DRM_DEVICES = "/dev/dri/igpu";
  };

  
  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Define a user account. Set a password with ‘passwd’.
  users.users."joel" = {
    isNormalUser = true;
    description = "joel";
    extraGroups = [ "networkmanager" "wheel" "video" "input" "seat" ];
    packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true; 

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    package = pkgs.mesa_git;
    extraPackages = [
    config.hardware.nvidia.package
    ];
  };
  
  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
    environment.systemPackages = with pkgs; [
      micro
      firefox
      fuzzel
      foot
      brightnessctl
      wl-clipboard
      wdisplays
      overskride
      myxer
      fastfetch
      lan-mouse_git
      pkgs.nvtopPackages.full
    ];
  
  # Login Manager
   services.displayManager.defaultSession = "river";
   services.displayManager.ly.enable = true; # Login Manager

   # River
   programs.river-classic = {
     enable = true;
   };

  # Configuration File(s)
  home-manager.users = lib.genAttrs
  (lib.attrNames (lib.filterAttrs (n: v: v.isNormalUser) config.users.users))
  (username: { config, ... }: {
  	home.stateVersion = "26.05";
  	imports = [ ./mutability.nix ];
  	home.file.".config/river/init" = {
  		executable = true;
  		mutable = true;
  		force = true;
  		source = pkgs.fetchurl {
  			url = "https://raw.githubusercontent.com/Joel123-spec/My-Nixos/refs/heads/main/init";
  			hash = "sha256-1mQwbmoiLyNG3RvQf7cBT0XZzNvzGPmObYsZjZRHxes=";
  		};
  	  };
	});


  # /etc/nixos Files
    system.activationScripts.EtcNixFlake = lib.stringAfter [ "etc" ] ''
      if [ ! -e /etc/nixos/flake.nix ]; then
      install -m 0644 -o root -g root ${flake} /etc/nixos/flake.nix
      fi
    '';

    system.activationScripts.EtcNixMutability = lib.stringAfter [ "etc" ] ''
      if [ ! -e /etc/nixos/mutability.nix ]; then
      install -m 0644 -o root -g root ${mutability} /etc/nixos/mutability.nix
      fi
    '';

	# Restart HomeManagerf service
  system.activationScripts.restartHomeManager = {
    deps = [ "users" "groups" ];
    text = ''
      ${pkgs.systemd}/bin/systemctl restart home-manager-*.service || true
    '';
  };

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
