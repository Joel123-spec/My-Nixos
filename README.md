When I have time, I'm going to correctly organize my GitHub projected between the channels and no releases 

UPDATING DO NOT USE,
USE STABLE CHANNEL FOR NOW!!!!!!!!!!!!!!!!

WARNING WARNING WARNING
THIS MAY BREAK YOUR SYSTEM BE RESPONSIBLE, AND SAFE.

THIS IS NOT TO BE USED AS A TEMPLATE, IF YOU DO(and can) MAKE SURE YOU GO THROUGH IT AND CHANGE BASED ON **YOUR** SYSTEM

AT THIS POINT I AM NOT RESPONSIBLE FOR ANY DAMAGES YOU DO!

This will be a continuation of the stable channel

```
sudo curl -L -o ~/FreshInstall https://raw.githubusercontent.com/Joel123-spec/My-Nixos/main/FreshInstall && sudo chmod 777 FreshInstall && ./FreshInstall
```

```
I got my ISO from
https://releases.nixos.org/?prefix=nixos/26.05/nixos-26.05.10057.cf9d2fb3e50f/
I downloaded nixos-graphical-26.05-x86_64-linux.iso version
used the top option (GNOME lts)
installed with no desktop environment
```

Improvements 
* Less GPU vram idle usage
* security 

Features
* EAC && EACv2

EAC SETUP:::
```
Sources:
https://github.com/jaxxen-dev/nixos-eac
https://github.com/rorupuntou/nixos-epic-eac

#BIOS enter SETUP-MODE

sudo nixos-rebuild switch --flake /etc/nixos#hybrid

sudo sbctl create-keys
sudo sbctl enroll-keys --microsoft

#BIOS enable SECURE-BOOT

sudo eacnix-enroll-mok
sudo eac-reboot

sudo sbctl verify
sudo eacnix-check
uname -r

https://launcher.epicgames.com/ <-- Epic Games Launcher Download
epic-games-launcher --install ~/Downloads/EpicGamesLauncher*
```
