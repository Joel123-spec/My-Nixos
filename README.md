TESTING!!! TESTING!!! at this time this may not work
!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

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

# My-Nixos
My Nixos Setup

This is my Nix configuration setup

I am new-ish to the Nixos community

THIS IS THE MAIN BRANCH 
