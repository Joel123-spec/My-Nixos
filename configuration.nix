# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, lib, ... }:

  let

  in
  {
    imports = [
      ./hardware-configuration.nix
    ];

  # Files (only downloads if missing file)
    system.activationScripts.EtcNixFlake = lib.stringAfter [ "etc" ] ''
      if [ ! -e /etc/nixos/flake.nix ]; then
        ${pkgs.curl}/bin/curl -fsSL \
          "https://raw.githubusercontent.com/Joel123-spec/My-Nixos/refs/heads/main/flake.nix" \
          -o /etc/nixos/flake.nix.tmp
        ${pkgs.coreutils}/bin/install -m 0644 -o root -g root \
          /etc/nixos/flake.nix.tmp /etc/nixos/flake.nix
        ${pkgs.coreutils}/bin/rm -f /etc/nixos/flake.nix.tmp
      fi
    '';

    system.activationScripts.HomeRiverInit = lib.stringAfter [ "etc" "users" ] ( 
        lib.concatMapStringsSep "\n" (user: ''
          target="${user.home}/.config/river/init"
          if [ ! -e "$target" ]; then
            ${pkgs.coreutils}/bin/mkdir -p "$(${pkgs.coreutils}/bin/dirname "$target")"
            ${pkgs.curl}/bin/curl -fsSL \
              "https://raw.githubusercontent.com/Joel123-spec/My-Nixos/refs/heads/main/init" \
              -o "$target.tmp"
            ${pkgs.coreutils}/bin/install -m 0755 -o ${lib.escapeShellArg user.name} -g ${lib.escapeShellArg user.group} \
              "$target.tmp" "$target"
            ${pkgs.coreutils}/bin/rm -f "$target.tmp"
          fi
        '') (lib.attrValues (lib.filterAttrs (_: v: v.isNormalUser) config.users.users))
      );

    system.activationScripts.HomeBarConfig = lib.stringAfter [ "etc" "users" ] ( 
            lib.concatMapStringsSep "\n" (user: ''
              target="${user.home}/.config/i3bar-river/config.toml"
              if [ ! -e "$target" ]; then
                ${pkgs.coreutils}/bin/mkdir -p "$(${pkgs.coreutils}/bin/dirname "$target")"
                ${pkgs.curl}/bin/curl -fsSL \
                  "https://raw.githubusercontent.com/Joel123-spec/My-Nixos/refs/heads/main/bar_config.toml" \
                  -o "$target.tmp"
                ${pkgs.coreutils}/bin/install -m 0755 -o ${lib.escapeShellArg user.name} -g ${lib.escapeShellArg user.group} \
                  "$target.tmp" "$target"
                ${pkgs.coreutils}/bin/rm -f "$target.tmp"
              fi
            '') (lib.attrValues (lib.filterAttrs (_: v: v.isNormalUser) config.users.users))
          );

    system.activationScripts.HomeBarStatusConfig = lib.stringAfter [ "etc" "users" ] ( 
                lib.concatMapStringsSep "\n" (user: ''
                  target="${user.home}/.config/i3status-rust/config.toml"
                  if [ ! -e "$target" ]; then
                    ${pkgs.coreutils}/bin/mkdir -p "$(${pkgs.coreutils}/bin/dirname "$target")"
                    ${pkgs.curl}/bin/curl -fsSL \
                      "https://raw.githubusercontent.com/Joel123-spec/My-Nixos/refs/heads/main/status_config.toml" \
                      -o "$target.tmp"
                    ${pkgs.coreutils}/bin/install -m 0755 -o ${lib.escapeShellArg user.name} -g ${lib.escapeShellArg user.group} \
                      "$target.tmp" "$target"
                    ${pkgs.coreutils}/bin/rm -f "$target.tmp"
                  fi
                '') (lib.attrValues (lib.filterAttrs (_: v: v.isNormalUser) config.users.users))
              );
      
  # Use the systemd-boot EFI boot loader.
  #boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;

  # lanzaboote
  boot.lanzaboote = {
      enable = false;
      pkiBundle = "/var/lib/sbctl";
    };

  # Chaotic CachyOS Kernel
  boot.kernelPackages = pkgs.linuxPackages_cachyos-eac-bin;
  
  # Experimental
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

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
    services.seatd.enable = true;
    services.power-profiles-daemon.enable = true;
    programs.gamemode.enable = true;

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

    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;

    powerManagement = {
      enable = true;
      finegrained = true;
    };

    dynamicBoost.enable = true;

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

  # Nvidia GSP
  boot.kernelParams = [ "nvidia.NVreg_EnableGpuFirmware=0" ];
  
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
  };
  
  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
    environment.systemPackages = with pkgs; [
      pkgs.sbctl
      micro
      pamixer
      firefox
      fuzzel
      foot
      i3bar-river
      i3status-rust
      brightnessctl
      wl-clipboard
      wdisplays
      overskride
      myxer
      fastfetch
      lan-mouse_git
      pkgs.nvtopPackages.full
    ];

   # Fonts and icons
   fonts.packages = with pkgs; [
     font-awesome # Icons
     nerd-fonts.jetbrains-mono # Font
   ];
  
   # Login Manager
   services.displayManager.defaultSession = "river";
   services.displayManager.ly.enable = true; # Login Manager

   # River
   programs.river-classic = {
     enable = true;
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
