#!/bin/sh
sudo nixos-rebuild build --file . -A flake.nixosConfigurations.dingopaw
