INSTALL: !!! WILL TAKE A WHILE !!!
```
sudo curl -L -o ~/FreshInstall https://raw.githubusercontent.com/Joel123-spec/My-Nixos/main/FreshInstall && sudo chmod 777 FreshInstall && ./FreshInstall
```
or manually do it just more typing

ISO:
```
I got my ISO from
https://releases.nixos.org/?prefix=nixos/26.05/nixos-26.05.10057.cf9d2fb3e50f/
I downloaded nixos-graphical-26.05-x86_64-linux.iso version
used the top option (GNOME lts I believe)
installed with no desktop environment
```

Improvements 
* Less memory
* More configurable outside of config but still no outside interaction needed
* slightly more organized
* No home manager setup included and forced

Features
* Works on fresh install with just one command
* Bar, mouse-pad, and other basic applications already configured
* Can easily add secure boot

How to enable secure boot:
guide --> https://github.com/nix-community/lanzaboote/blob/master/docs/getting-started/prepare-your-system.md
short simplified guide:
```
systemctl reboot --firmware-setup :: this command will send you to bios, under security click "Reset to Setup Mode"
in config: change false to true under boot.lanzaboote = enable = false --> true
in config: remove boot.loader.systemd-boot.enable = true; and uncomment boot.loader.systemd-boot.enable = lib.mkForce false;
sudo sbctl create-keys
sudo sbctl enroll-keys --microsoft
sudo nixos-rebuild switch
systemctl reboot --firmware-setup :: enable secure boot
```

Epic Games Launcher guide
```
* Fallow the secure boot guide above

in configuration add::
boot.kernel.sysctl."kernel.kexec_load_disabled" = 1;
  programs.appimage = {
      enable = true;
      binfmt = true;
    };
::

make sure tpm is turned on:: systemctl reboot --firmware-setup 
Download the app image from their official site: https://launcher.epicgames.com/
appimage-run Downloads/EpicGamesLauncher-x86_64-*.AppImage & disown && exit

SNIPPET:::

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.kernel.sysctl."kernel.kexec_load_disabled" = 1;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;

  # lanzaboote
  boot.lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };

  # For .Appimage
  programs.appimage = {
      enable = true;
      binfmt = true;
    };

      
  # Chaotic CachyOS Kernel
  boot.kernelPackages = pkgs.linuxPackages_cachyos-eac-bin;
```

# My-Nixos
My Nixos Setup

This is my Nix configuration setup

I am new-ish to the Nixos community

THIS IS THE MAIN BRANCH 
