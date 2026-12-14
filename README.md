New Setup: Using river-classic and files pulled in from GitHub are able to be modified without getting overwritten by nixos-rebuild switch while getting automatically pulled if a file(s) aren't found

MODIFYING CURRENTLY: WILL NOT WORK AT THIS TIME!

First Time commands:
```
sudo mv /etc/nixos/configuration.nix /etc/nixos/configuration.nix.ORIGINAL.BACKUP

sudo curl -L -o /etc/nixos/configuration.nix https://raw.githubusercontent.com/Joel123-spec/My-Nixos/main/configuration.nix

sudo curl -L -o /etc/nixos/flake.nix https://raw.githubusercontent.com/Joel123-spec/My-Nixos/main/flake.nix

sudo nixos-rebuild switch --flake /etc/nixos/#hybrid #(change hybrid to host name)
```

Improvements 
* Less memory
* More configurable outside of config but still no outside interaction needed
* slightly more organized and better with showing my sources of code
* speed
* No home manager setup included and forced
* works on fresh install (only tested nixos 26.05)

# My-Nixos
My Nixos Setup

This is my Nix configuration setup

I am new-ish to the Nixos community

THIS IS THE MAIN BRANCH
